#!/bin/bash
set -exo pipefail

GPU_ARGS=()
if [[ "${target_platform}" == "linux-64" ]]; then
    # The core is built with both GPU devices enabled so that the installed config.h defines
    # OIDN_DEVICE_HIP and OIDN_DEVICE_CUDA. The device modules are shipped as separate outputs and
    # the core falls back to the CPU device when they are not installed.
    GPU_ARGS+=(
        -DOIDN_DEVICE_HIP=ON
        # The HIP CMake package lives in the host prefix, while the ROCm clang lives in the build
        # prefix. The HIP compiler activation sets HIP_PATH and HIP_CLANG_PATH from CONDA_PREFIX,
        # which rattler-build sets to the host prefix, so it does not point at the ROCm clang.
        -DROCM_PATH="${PREFIX}"
        -DOIDN_DEVICE_HIP_COMPILER="${BUILD_PREFIX}/bin/clang++"
        -DOIDN_DEVICE_CUDA=ON
    )
fi

cmake -S . -B build -G Ninja \
    ${CMAKE_ARGS} \
    -DBUILD_SHARED_LIBS=ON \
    -DOIDN_DEVICE_CPU=ON \
    "${GPU_ARGS[@]}" \
    -DOIDN_FILTER_RT=ON \
    -DOIDN_FILTER_RTLIGHTMAP=ON \
    -DOIDN_APPS=ON \
    -DOIDN_APPS_OPENIMAGEIO=ON \
    -DOIDN_INSTALL_DEPENDENCIES=OFF
cmake --build build --parallel ${CPU_COUNT}
cmake --install build
