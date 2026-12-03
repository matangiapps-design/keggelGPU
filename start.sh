#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

command -v cmake >/dev/null || { echo "ERROR: Install CMake first." >&2; exit 1; }
command -v nvcc >/dev/null || { echo "ERROR: Install the NVIDIA CUDA Toolkit first." >&2; exit 1; }

cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_CUDA_ARCHITECTURES=89
cmake --build build --parallel
exec ./build/keggelGPU
