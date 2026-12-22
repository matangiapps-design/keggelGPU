# keggelGPU

A minimal CUDA C++ vector-add sample for testing a CUDA-capable NVIDIA GPU.

## Local build

Requirements: CMake 3.18+, a CUDA-capable NVIDIA GPU, NVIDIA driver, and a compatible CUDA Toolkit.

```bash
cmake -S . -B build
cmake --build build -j
./build/keggelGPU
```

If CMake cannot infer a compatible architecture for your installed toolkit/GPU, pass an architecture supported by that toolkit and GPU, for example:

```bash
cmake -S . -B build -DCMAKE_CUDA_ARCHITECTURES=75
cmake --build build -j
```

Do not assume architecture 75 fits every GPU. Check the GPU compute capability and your CUDA Toolkit's supported targets first.

## Run on Kaggle GPU

Kaggle is an optional, temporary cloud environment; it is not a persistent GPU server.

1. Create a Kaggle Notebook.
2. In notebook settings, select **Accelerator → GPU**.
3. Run:

```bash
!nvidia-smi
!nvcc --version
!git clone https://github.com/matangiapps-design/keggelGPU.git
%cd keggelGPU
!cmake -S . -B build
!cmake --build build -j2
!./build/keggelGPU
```

If `nvcc` or CMake is missing in the selected Kaggle image, that session cannot build this CUDA sample without a compatible toolchain. Check the actual GPU model before choosing a CUDA architecture.

Save required outputs before the notebook session ends. Do not place API keys, browser cookies, or other long-lived credentials in notebook cells or output.

## Scope

This repository currently tests CUDA vector addition. It is not a Kaggle job scheduler, model-serving API, or automatic accelerator for Free-ASTRA/Prism.

## Ready-to-run Kaggle notebook

Open [`notebooks/kaggle-gpu-smoke-test.ipynb`](notebooks/kaggle-gpu-smoke-test.ipynb) in GitHub, download it, and import it into Kaggle. Enable **Accelerator → GPU** in notebook settings, then run the cells from top to bottom. It checks the GPU and toolchain, builds this repository, and runs the CUDA vector-add sample. A successful result validates only that temporary Kaggle session; it does not connect Kaggle to Free-ASTRA or create a persistent worker.
