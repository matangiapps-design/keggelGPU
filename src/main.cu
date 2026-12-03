#include <cuda_runtime.h>

#include <cmath>
#include <cstddef>
#include <iostream>
#include <memory>
#include <vector>

namespace {
struct CudaDeleter {
    void operator()(float* ptr) const noexcept {
        if (ptr) cudaFree(ptr);
    }
};
using DeviceBuffer = std::unique_ptr<float, CudaDeleter>;

bool checkCuda(cudaError_t status, const char* operation) {
    if (status == cudaSuccess) return true;
    std::cerr << operation << " failed: " << cudaGetErrorString(status) << '\n';
    return false;
}

DeviceBuffer allocateDeviceBuffer(std::size_t count) {
    float* raw = nullptr;
    if (!checkCuda(cudaMalloc(reinterpret_cast<void**>(&raw), count * sizeof(float)),
                   "cudaMalloc")) {
        return DeviceBuffer(nullptr);
    }
    return DeviceBuffer(raw);
}
}  // namespace

__global__ void vectorAdd(const float* a, const float* b, float* c, int n) {
    const int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) c[i] = a[i] + b[i];
}

int main() {
    constexpr int n = 1 << 20;
    constexpr int threadsPerBlock = 256;
    const std::size_t bytes = static_cast<std::size_t>(n) * sizeof(float);

    int deviceCount = 0;
    if (!checkCuda(cudaGetDeviceCount(&deviceCount), "cudaGetDeviceCount")) return 1;
    if (deviceCount == 0) {
        std::cerr << "No CUDA-capable NVIDIA GPU was detected.\n";
        return 1;
    }

    cudaDeviceProp properties{};
    if (!checkCuda(cudaGetDeviceProperties(&properties, 0), "cudaGetDeviceProperties")) return 1;
    if (!checkCuda(cudaSetDevice(0), "cudaSetDevice")) return 1;

    std::cout << "GPU: " << properties.name << " (compute capability "
              << properties.major << "." << properties.minor << ")\n";

    std::vector<float> h_a(n), h_b(n), h_c(n);
    for (int i = 0; i < n; ++i) {
        h_a[i] = static_cast<float>(i);
        h_b[i] = static_cast<float>(i * 2);
    }

    DeviceBuffer d_a = allocateDeviceBuffer(n);
    DeviceBuffer d_b = allocateDeviceBuffer(n);
    DeviceBuffer d_c = allocateDeviceBuffer(n);
    if (!d_a || !d_b || !d_c) return 1;

    if (!checkCuda(cudaMemcpy(d_a.get(), h_a.data(), bytes, cudaMemcpyHostToDevice),
                   "copy input A to device")) return 1;
    if (!checkCuda(cudaMemcpy(d_b.get(), h_b.data(), bytes, cudaMemcpyHostToDevice),
                   "copy input B to device")) return 1;

    const int blocksPerGrid = (n + threadsPerBlock - 1) / threadsPerBlock;
    vectorAdd<<<blocksPerGrid, threadsPerBlock>>>(d_a.get(), d_b.get(), d_c.get(), n);
    if (!checkCuda(cudaGetLastError(), "vectorAdd kernel launch")) return 1;
    if (!checkCuda(cudaDeviceSynchronize(), "vectorAdd kernel execution")) return 1;

    if (!checkCuda(cudaMemcpy(h_c.data(), d_c.get(), bytes, cudaMemcpyDeviceToHost),
                   "copy result to host")) return 1;

    for (int i = 0; i < n; ++i) {
        const float expected = h_a[i] + h_b[i];
        if (std::fabs(h_c[i] - expected) > 1e-5f) {
            std::cerr << "Validation failed at index " << i << ": expected "
                      << expected << ", got " << h_c[i] << '\n';
            return 1;
        }
    }

    std::cout << "GPU vector addition passed validation for " << n << " elements.\n"
              << "Sample: " << h_c[0] << ", " << h_c[1] << ", " << h_c[2] << '\n';
    return 0;
}
