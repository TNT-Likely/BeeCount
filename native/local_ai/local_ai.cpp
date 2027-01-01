#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <memory>
#include <mutex>
#include <new>
#include <string>
#include <vector>

#include "llama.h"
#include "mtmd.h"
#include "mtmd-helper.h"

namespace {

using Clock = std::chrono::steady_clock;

enum Status {
    success = 0,
    cancelled = 1,
    model_unavailable = 2,
    context_too_long = 3,
    generation_failed = 4,
    timed_out = 5,
    invalid_image = 6,
};

struct Job {
    std::atomic<bool> stopped{false};
    Clock::time_point deadline = Clock::time_point::max();

    bool expired() const { return Clock::now() >= deadline; }
    bool interrupted() const { return stopped.load() || expired(); }
    Status status(Status fallback) const {
        if (stopped.load()) return cancelled;
        return expired() ? timed_out : fallback;
    }
};

struct VisionInput {
    const char * projector;
    const uint8_t * rgba;
    int width;
    int height;
};

std::mutex model_mutex;
using Model = std::unique_ptr<llama_model, decltype(&llama_model_free)>;
using Projector = std::unique_ptr<mtmd_context, decltype(&mtmd_free)>;
Model model(nullptr, llama_model_free);
Projector projector(nullptr, mtmd_free);
std::string loaded_path;
std::string loaded_projector_path;
int loaded_projector_threads = 0;
std::once_flag initialized;

void initialize() {
    std::call_once(initialized, [] {
        auto quiet = [](ggml_log_level, const char *, void *) {};
        llama_log_set(quiet, nullptr);
        mtmd_log_set(quiet, nullptr);
        llama_backend_init();
    });
}

bool abort_decode(void * data) {
    return static_cast<Job *>(data)->interrupted();
}

bool continue_loading(float, void * data) {
    return !abort_decode(data);
}

constexpr int prompt_batch_size = 256;

Status eval_image_prompt(Job & job, llama_context * context, const VisionInput & image,
                         const char * prompt, int context_length, int max_tokens,
                         int threads) {
    if (!image.rgba || image.width < 1 || image.height < 1 ||
        image.width > 1920 || image.height > 1920) {
        return invalid_image;
    }
    if (!projector || loaded_projector_path != image.projector ||
        loaded_projector_threads != threads) {
        projector.reset();
        loaded_projector_path.clear();
        loaded_projector_threads = 0;
        auto params = mtmd_context_params_default();
        params.use_gpu = false;
        params.warmup = false;
        params.print_timings = false;
        params.n_threads = threads;
        params.image_max_tokens = 256;
        params.progress_callback = continue_loading;
        params.progress_callback_user_data = &job;
        projector.reset(mtmd_init_from_file(image.projector, model.get(), params));
        if (!projector || !mtmd_support_vision(projector.get())) {
            projector.reset();
            return job.status(model_unavailable);
        }
        loaded_projector_path = image.projector;
        loaded_projector_threads = threads;
    }

    const auto pixels = static_cast<size_t>(image.width) * image.height;
    std::vector<uint8_t> rgb(pixels * 3);
    for (size_t i = 0; i < pixels; ++i) {
        // Flutter sends premultiplied RGBA. Composite transparency onto white.
        const auto white = 255 - image.rgba[i * 4 + 3];
        for (size_t channel = 0; channel < 3; ++channel) {
            rgb[i * 3 + channel] = image.rgba[i * 4 + channel] + white;
        }
    }
    std::unique_ptr<mtmd_bitmap, decltype(&mtmd_bitmap_free)> bitmap(
        mtmd_bitmap_init(image.width, image.height, rgb.data()), mtmd_bitmap_free);
    if (!bitmap) return job.status(generation_failed);
    std::unique_ptr<mtmd_input_chunks, decltype(&mtmd_input_chunks_free)> chunks(
        mtmd_input_chunks_init(), mtmd_input_chunks_free);
    const mtmd_bitmap * images[] = {bitmap.get()};
    const mtmd_input_text input{prompt, std::strlen(prompt), true, true};
    if (job.interrupted() ||
        mtmd_tokenize(projector.get(), chunks.get(), &input, images, 1) != 0) {
        return job.status(generation_failed);
    }
    if (mtmd_helper_get_n_tokens(chunks.get()) + max_tokens >
        static_cast<size_t>(context_length)) {
        return context_too_long;
    }
    llama_pos position = 0;
    if (mtmd_helper_eval_chunks(projector.get(), context, chunks.get(), 0, 0,
                                prompt_batch_size, true, &position) != 0 ||
        job.interrupted()) {
        return job.status(generation_failed);
    }
    return success;
}

Status generate(Job & job, const char * path, const char * prompt,
                const char * grammar, int context_length, int max_tokens,
                int threads, char ** output, const VisionInput * image = nullptr) {
    std::lock_guard<std::mutex> lock(model_mutex);
    if (job.interrupted()) return job.status(cancelled);
    initialize();

    if (!model || loaded_path != path) {
        projector.reset();
        loaded_projector_path.clear();
        loaded_projector_threads = 0;
        model.reset();
        loaded_path.clear();
        auto params = llama_model_default_params();
        params.n_gpu_layers = 0;
        params.progress_callback = continue_loading;
        params.progress_callback_user_data = &job;
        model.reset(llama_model_load_from_file(path, params));
        if (!model) return job.status(model_unavailable);
        loaded_path = path;
    }

    const auto * vocab = llama_model_get_vocab(model.get());
    std::vector<llama_token> tokens;
    if (!image) {
        tokens.resize(context_length);
        const int count = llama_tokenize(vocab, prompt, std::strlen(prompt), tokens.data(),
                                         static_cast<int>(tokens.size()), true, true);
        if (count <= 0 || count + max_tokens > context_length) return context_too_long;
        tokens.resize(count);
    }
    auto params = llama_context_default_params();
    params.n_ctx = context_length;
    params.n_batch = prompt_batch_size;
    params.n_ubatch = prompt_batch_size;
    params.n_threads = threads;
    params.n_threads_batch = threads;
    params.abort_callback = abort_decode;
    params.abort_callback_data = &job;
    std::unique_ptr<llama_context, decltype(&llama_free)> context(
        llama_init_from_model(model.get(), params), llama_free);
    if (!context) return job.status(model_unavailable);

    if (image) {
        const auto status = eval_image_prompt(job, context.get(), *image, prompt,
                                              context_length, max_tokens, threads);
        if (status != success) return status;
    }
    const int count = static_cast<int>(tokens.size());
    for (int offset = 0; offset < count; offset += prompt_batch_size) {
        const int size = std::min(prompt_batch_size, count - offset);
        if (job.interrupted() ||
            llama_decode(context.get(), llama_batch_get_one(tokens.data() + offset, size)) != 0) {
            return job.status(generation_failed);
        }
    }

    std::unique_ptr<llama_sampler, decltype(&llama_sampler_free)> sampler(
        llama_sampler_chain_init(llama_sampler_chain_default_params()), llama_sampler_free);
    if (!sampler) return generation_failed;
    if (grammar && grammar[0] != '\0') {
        auto * constraint = llama_sampler_init_grammar(vocab, grammar, "root");
        if (!constraint) return generation_failed;
        llama_sampler_chain_add(sampler.get(), constraint);
    }
    llama_sampler_chain_add(sampler.get(), llama_sampler_init_greedy());

    std::string text;
    for (int index = 0; index < max_tokens; ++index) {
        if (job.interrupted()) return job.status(cancelled);
        auto token = llama_sampler_sample(sampler.get(), context.get(), -1);
        if (llama_vocab_is_eog(vocab, token)) break;
        if (token == LLAMA_TOKEN_NULL) return generation_failed;
        char piece[256];
        const int length = llama_token_to_piece(vocab, token, piece, sizeof(piece), 0, false);
        if (length < 0) return generation_failed;
        text.append(piece, length);
        if (index + 1 < max_tokens &&
            llama_decode(context.get(), llama_batch_get_one(&token, 1)) != 0) {
            return job.status(generation_failed);
        }
    }
    if (job.interrupted()) return job.status(cancelled);
    if (text.empty()) return generation_failed;
    *output = static_cast<char *>(std::malloc(text.size() + 1));
    if (!*output) return generation_failed;
    std::memcpy(*output, text.c_str(), text.size() + 1);
    return success;
}

}  // namespace

#define BC_EXPORT extern "C" __attribute__((visibility("default")))

BC_EXPORT Job * bc_llm_job_create() { return new (std::nothrow) Job(); }

BC_EXPORT void bc_llm_job_cancel(Job * job) { job->stopped.store(true); }

BC_EXPORT void bc_llm_job_free(Job * job) { delete job; }

BC_EXPORT void bc_llm_output_free(char * output) { std::free(output); }

BC_EXPORT int bc_llm_generate(Job * job, const char * path, const char * prompt,
                              const char * grammar, int context_length,
                              int max_tokens, int threads, int timeout_ms,
                              char ** output) {
    *output = nullptr;
    job->deadline = Clock::now() + std::chrono::milliseconds(timeout_ms);
    try {
        return generate(*job, path, prompt, grammar, context_length, max_tokens, threads, output);
    } catch (...) {
        return job->status(generation_failed);
    }
}

BC_EXPORT int bc_llm_generate_vision(
    Job * job, const char * path, const char * projector, const uint8_t * rgba,
    int width, int height, const char * prompt, const char * grammar,
    int context_length, int max_tokens, int threads, int timeout_ms, char ** output) {
    *output = nullptr;
    job->deadline = Clock::now() + std::chrono::milliseconds(timeout_ms);
    const VisionInput image{projector, rgba, width, height};
    try {
        return generate(*job, path, prompt, grammar, context_length, max_tokens,
                        threads, output, &image);
    } catch (...) {
        return job->status(generation_failed);
    }
}

BC_EXPORT void bc_llm_unload() {
    std::lock_guard<std::mutex> lock(model_mutex);
    projector.reset();
    loaded_projector_path.clear();
    loaded_projector_threads = 0;
    model.reset();
    loaded_path.clear();
}
