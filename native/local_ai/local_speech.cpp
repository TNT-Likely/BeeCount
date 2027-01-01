#include <cstdint>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <memory>
#include <vector>

#include "sherpa-onnx/c-api/c-api.h"

namespace {

constexpr int max_seconds = 65;
constexpr int max_wave_bytes = 25 * 1024 * 1024;

enum Status {
    success = 0,
    model_unavailable = 2,
    recognition_failed = 4,
    invalid_audio = 6,
};

uint16_t le16(const uint8_t * data) {
    return static_cast<uint16_t>(data[0] | (data[1] << 8));
}

uint32_t le32(const uint8_t * data) {
    return le16(data) | (static_cast<uint32_t>(le16(data + 2)) << 16);
}

struct Wave {
    int sample_rate = 0;
    std::vector<float> samples;
    double mean_square = 0.0;
};

// The App recorder produces PCM16 WAV. Read bounded chunks before handing
// samples to Sherpa so a malformed file cannot dictate an allocation.
bool read_wave(const char * path, Wave & wave) {
    std::ifstream file(path, std::ios::binary | std::ios::ate);
    const auto length = file.tellg();
    if (length < 44 || length > max_wave_bytes) return false;
    std::vector<uint8_t> bytes(static_cast<size_t>(length));
    file.seekg(0);
    file.read(reinterpret_cast<char *>(bytes.data()), length);
    if (!file || std::memcmp(bytes.data(), "RIFF", 4) != 0 ||
        std::memcmp(bytes.data() + 8, "WAVE", 4) != 0) {
        return false;
    }

    const uint8_t * format = nullptr;
    const uint8_t * pcm = nullptr;
    size_t pcm_size = 0;
    for (size_t offset = 12; offset + 8 <= bytes.size();) {
        const auto * chunk = bytes.data() + offset;
        const size_t size = le32(chunk + 4);
        if (size > bytes.size() - offset - 8) return false;
        if (std::memcmp(chunk, "fmt ", 4) == 0 && size >= 16) format = chunk + 8;
        if (std::memcmp(chunk, "data", 4) == 0) {
            pcm = chunk + 8;
            pcm_size = size;
        }
        if (format && pcm) break;
        offset += 8 + size + (size % 2);
    }
    if (!format || !pcm || le16(format) != 1 || le16(format + 14) != 16) {
        return false;
    }

    const int channels = le16(format + 2);
    const auto rate = le32(format + 4);
    if (channels < 1 || channels > 2 || rate < 8000 || rate > 96000 ||
        le16(format + 12) != channels * 2 || pcm_size % (channels * 2) != 0) {
        return false;
    }
    const auto frames = pcm_size / (channels * 2);
    if (frames < rate / 10 || frames > rate * max_seconds) return false;

    wave.sample_rate = static_cast<int>(rate);
    wave.samples.resize(frames);
    for (size_t i = 0; i < frames; ++i) {
        int mixed = 0;
        for (int channel = 0; channel < channels; ++channel) {
            const int sample = le16(pcm + (i * channels + channel) * 2);
            mixed += sample < 32768 ? sample : sample - 65536;
        }
        const float sample = static_cast<float>(mixed) / (channels * 32768);
        wave.samples[i] = sample;
        wave.mean_square += static_cast<double>(sample) * sample;
    }
    wave.mean_square /= frames;
    return true;
}

Status copy_text(const char * text, char ** output) {
    const auto size = std::strlen(text) + 1;
    *output = static_cast<char *>(std::malloc(size));
    if (!*output) return recognition_failed;
    std::memcpy(*output, text, size);
    return success;
}

}  // namespace

#define BC_EXPORT extern "C" __attribute__((visibility("default")))

BC_EXPORT int bc_asr_transcribe(const char * model, const char * tokens,
                               const char * audio, int threads, char ** output) {
    *output = nullptr;
    try {
        Wave wave;
        if (!read_wave(audio, wave)) return invalid_audio;
        if (wave.mean_square < 0.0000001) return copy_text("", output);

        SherpaOnnxOfflineRecognizerConfig config{};
        config.feat_config.sample_rate = 16000;
        config.feat_config.feature_dim = 80;
        config.model_config.sense_voice.model = model;
        config.model_config.sense_voice.language = "auto";
        config.model_config.sense_voice.use_itn = 1;
        config.model_config.tokens = tokens;
        config.model_config.provider = "cpu";
        config.model_config.num_threads = threads;
        config.decoding_method = "greedy_search";

        std::unique_ptr<const SherpaOnnxOfflineRecognizer,
                        decltype(&SherpaOnnxDestroyOfflineRecognizer)> recognizer(
            SherpaOnnxCreateOfflineRecognizer(&config), SherpaOnnxDestroyOfflineRecognizer);
        if (!recognizer) return model_unavailable;
        std::unique_ptr<const SherpaOnnxOfflineStream,
                        decltype(&SherpaOnnxDestroyOfflineStream)> stream(
            SherpaOnnxCreateOfflineStream(recognizer.get()), SherpaOnnxDestroyOfflineStream);
        if (!stream) return recognition_failed;
        SherpaOnnxAcceptWaveformOffline(stream.get(), wave.sample_rate,
                                       wave.samples.data(), static_cast<int>(wave.samples.size()));
        SherpaOnnxDecodeOfflineStream(recognizer.get(), stream.get());
        std::unique_ptr<const SherpaOnnxOfflineRecognizerResult,
                        decltype(&SherpaOnnxDestroyOfflineRecognizerResult)> result(
            SherpaOnnxGetOfflineStreamResult(stream.get()), SherpaOnnxDestroyOfflineRecognizerResult);
        return result && result->text ? copy_text(result->text, output) : recognition_failed;
    } catch (...) {
        return recognition_failed;
    }
}

BC_EXPORT void bc_asr_output_free(char * output) { std::free(output); }
