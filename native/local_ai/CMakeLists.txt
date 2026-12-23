cmake_minimum_required(VERSION 3.20)
project(beecount_local_ai LANGUAGES C CXX)

include(FetchContent)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(BUILD_SHARED_LIBS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_COMMON OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TOOLS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_MTMD ON CACHE BOOL "" FORCE)
set(LLAMA_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_SERVER OFF CACHE BOOL "" FORCE)
set(LLAMA_OPENSSL OFF CACHE BOOL "" FORCE)
set(GGML_NATIVE OFF CACHE BOOL "" FORCE)
set(GGML_OPENMP OFF CACHE BOOL "" FORCE)
set(GGML_METAL OFF CACHE BOOL "" FORCE)
set(GGML_RPC OFF CACHE BOOL "" FORCE)

FetchContent_Declare(llama
  URL https://codeload.github.com/ggml-org/llama.cpp/tar.gz/7258196bf3df9cd7d78e8a00111f5412cf8c55da
  URL_HASH SHA256=1e1bf4f4806dd75a747e9c7cc793eb8f624f492ec2b94ee39e16806c0929bfc1
)
FetchContent_MakeAvailable(llama)

add_library(BeeCountLlama SHARED local_ai.cpp)
target_compile_features(BeeCountLlama PRIVATE cxx_std_17)
target_link_libraries(BeeCountLlama PRIVATE mtmd)
if(APPLE AND CMAKE_SYSTEM_NAME STREQUAL "iOS")
  configure_file("${llama_SOURCE_DIR}/LICENSE" "${CMAKE_CURRENT_BINARY_DIR}/llama.cpp-LICENSE" COPYONLY)
  target_sources(BeeCountLlama PRIVATE "${CMAKE_CURRENT_BINARY_DIR}/llama.cpp-LICENSE")
  set_target_properties(BeeCountLlama PROPERTIES
    FRAMEWORK TRUE
    MACOSX_FRAMEWORK_IDENTIFIER com.tntlikely.beecount.llama
    RESOURCE "${CMAKE_CURRENT_BINARY_DIR}/llama.cpp-LICENSE"
    XCODE_ATTRIBUTE_CODE_SIGNING_ALLOWED NO
  )
elseif(ANDROID)
  set_target_properties(BeeCountLlama PROPERTIES OUTPUT_NAME beecount_llama)
  target_link_options(BeeCountLlama PRIVATE "-Wl,-z,max-page-size=16384" "-Wl,-z,common-page-size=16384")
endif()
