# keggelGPU

A small CUDA C++ GPU-computing starter project. The sample detects the active NVIDIA GPU, runs a vector-add kernel, checks CUDA errors, validates every output element, and releases device memory automatically.

## Requirements

- CMake 3.18 or newer
- NVIDIA CUDA Toolkit with `nvcc`
- A CUDA-capable NVIDIA GPU and a compatible NVIDIA driver
- A C++17-capable compiler

## NVIDIA L40S

The default build target is CUDA architecture **89** (Ada Lovelace / compute capability 8.9), appropriate for NVIDIA L40S. Other GPUs can be targeted by overriding the architecture list.

## Windows

PowerShell:

```powershell
pwsh -File .\start.ps1
```

Command Prompt:

```bat
.\start.cmd
```

Install the CUDA Toolkit and CMake first. Both scripts configure, build Release, and run the sample.

## Linux / RunPod

On a RunPod Pod with an NVIDIA GPU, CUDA Toolkit, and CMake installed:

```bash
chmod +x start.sh
./start.sh
```

Check GPU visibility with `nvidia-smi` and verify the compiler with `nvcc --version`. A GPU driver alone does not include `nvcc`; use a CUDA *devel* image or install the toolkit if it is missing.

## Manual build

```bash
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release -DCMAKE_CUDA_ARCHITECTURES=89
cmake --build build --parallel
./build/keggelGPU
```

For multiple architectures, pass for example `-DCMAKE_CUDA_ARCHITECTURES="75;86;89"`.

## Scope and validation

This repository currently demonstrates CUDA setup and vector addition; it is not yet a general-purpose GPU engine. The code can only be runtime-tested on a machine with a compatible NVIDIA GPU and CUDA driver. The GitHub-hosted changes do not prove that an L40S build or benchmark has run.
