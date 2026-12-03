$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

if (-not (Get-Command cmake -ErrorAction SilentlyContinue)) {
    throw "CMake was not found. Install CMake and add it to PATH."
}
if (-not (Get-Command nvcc -ErrorAction SilentlyContinue)) {
    throw "NVIDIA CUDA Toolkit was not found. Install it and add nvcc to PATH."
}

cmake -S . -B build -DCMAKE_CUDA_ARCHITECTURES=89
if ($LASTEXITCODE -ne 0) { throw "CMake configuration failed." }

cmake --build build --config Release
if ($LASTEXITCODE -ne 0) { throw "Build failed." }

$exe = @(
    (Join-Path $PSScriptRoot "build/Release/keggelGPU.exe"),
    (Join-Path $PSScriptRoot "build/keggelGPU.exe")
) | Where-Object { Test-Path $_ } | Select-Object -First 1

if (-not $exe) { throw "Build completed, but keggelGPU.exe was not found." }
& $exe
exit $LASTEXITCODE
