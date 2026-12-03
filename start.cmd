@echo off
setlocal
cd /d "%~dp0"

where cmake >nul 2>nul
if errorlevel 1 (
  echo ERROR: CMake was not found. Install CMake and add it to PATH.
  exit /b 1
)
where nvcc >nul 2>nul
if errorlevel 1 (
  echo ERROR: NVIDIA CUDA Toolkit was not found. Install the CUDA Toolkit and add nvcc to PATH.
  exit /b 1
)

if not exist build mkdir build
cmake -S . -B build -DCMAKE_CUDA_ARCHITECTURES=89
if errorlevel 1 exit /b 1
cmake --build build --config Release
if errorlevel 1 exit /b 1

if exist build\Release\keggelGPU.exe (
  build\Release\keggelGPU.exe
) else if exist build\keggelGPU.exe (
  build\keggelGPU.exe
) else (
  echo ERROR: Build succeeded but executable was not found.
  exit /b 1
)
endlocal
