cmake_minimum_required(VERSION 3.18)

# Default to NVIDIA L40S (Ada Lovelace, compute capability 8.9).
# Override with -DCMAKE_CUDA_ARCHITECTURES="75;86;89" for other GPUs.
if(NOT DEFINED CMAKE_CUDA_ARCHITECTURES)
    set(CMAKE_CUDA_ARCHITECTURES 89 CACHE STRING "CUDA architectures to compile for")
endif()

project(keggelGPU LANGUAGES CXX CUDA)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CUDA_STANDARD 17)
set(CMAKE_CUDA_STANDARD_REQUIRED ON)

add_executable(keggelGPU src/main.cu)

target_compile_features(keggelGPU PRIVATE cxx_std_17)
set_target_properties(keggelGPU PROPERTIES
    CUDA_ARCHITECTURES "${CMAKE_CUDA_ARCHITECTURES}"
)
