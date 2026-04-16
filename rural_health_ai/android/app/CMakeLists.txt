cmake_minimum_required(VERSION 3.22.1)
project(ruralhealthllm)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -O3")
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -O3")

set(LLAMA_ROOT ${CMAKE_SOURCE_DIR}/../llama.cpp)
set(LLAMA_INCLUDE ${LLAMA_ROOT}/include)
set(LLAMA_SRC ${LLAMA_ROOT}/src)

add_library(
    ruralhealthllm
    SHARED
    src/main/cpp/llm_bridge.cpp
    ${LLAMA_SRC}/llama.cpp
    ${LLAMA_SRC}/ggml.c
    ${LLAMA_SRC}/ggml-alloc.c
    ${LLAMA_SRC}/ggml-backend.c
    ${LLAMA_SRC}/ggml-quants.c
)

if(ANDROID_ABI STREQUAL "arm64-v8a")
    target_compile_definitions(ruralhealthllm PRIVATE GGML_USE_NEON=1 GGML_USE_CPU_AARCH64=1)
endif()

target_include_directories(
    ruralhealthllm
    PRIVATE
    src/main/cpp
    ${LLAMA_INCLUDE}
    ${LLAMA_SRC}
)

find_library(log-lib log)

target_link_libraries(
    ruralhealthllm
    ${log-lib}
)
