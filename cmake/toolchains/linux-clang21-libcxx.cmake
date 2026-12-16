# Linux toolchain: upstream Clang 21 with libc++. Same as linux-clang-libcxx.cmake, one major back.
# Packages (apt.llvm.org): clang-21, libc++-21-dev, libc++abi-21-dev.
set(SPECLAB_LLVM_MAJOR 21)
include("${CMAKE_CURRENT_LIST_DIR}/linux-clang-libcxx.cmake")
