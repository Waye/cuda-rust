# 向量加法实验记录

各段保留原始行序，安装路径替换为占位符。设备为 RTX 5070 Laptop GPU。`doctor` 记录的是首次构建之前的状态。

## memcheck

```text
========= COMPUTE-SANITIZER
PASS N=1000 grid=4 block=256 calculated_extra=24 checked=1000 last=2997
PASS N=1024 grid=4 block=256 calculated_extra=0 checked=1024 last=3069
PASS N=1025 grid=5 block=256 calculated_extra=255 checked=1025 last=3072
PASS grid=4 N=1025 prefix_ok=1024 c[1024]=-1 (untouched)
PASS N=1025 b.len=1024 host rejected, output unchanged: sum_pairs: size requirement `b.len() >= c.len()` violated: left-hand side is 1024, right-hand side is 1025
========= ERROR SUMMARY: 0 errors
```

## vecadd-memcheck

```text
========= COMPUTE-SANITIZER
=== Unified Compilation Vector Addition ===

Input vectors (first 5 elements):
  a = [0.0, 1.0, 2.0, 3.0, 4.0]
  b = [0.0, 2.0, 4.0, 6.0, 8.0]

Output vector (first 5 elements):
  c = [0.0, 3.0, 6.0, 9.0, 12.0]

✓ SUCCESS: All 1024 elements correct!
========= ERROR SUMMARY: 0 errors
```

## results

```text
test result: ok. 5 passed; 0 failed; 0 ignored; 0 measured; 10 filtered out; finished in 2.86s
test result: ok. 6 passed; 0 failed; 0 ignored; 0 measured; 0 filtered out; finished in 0.23s
test result: ok. 3 passed; 0 failed; 0 ignored; 0 measured; 1 filtered out; finished in 0.13s
✓ SUCCESS: All 1024 elements correct!
SUCCESS: All 1024 elements correct!
rejected undersized launch on the CPU: strided_scale: size requirement `input.len() >= n * stride` violated: left-hand side is 64, right-hand side is 512
rejected overflowing relation on the CPU: strided_scale: arithmetic in size requirement `input.len() >= n * stride` overflowed the u64 range
SUCCESS: mixed ABI typed launch passed
PASS N=1000 grid=4 block=256 calculated_extra=24 checked=1000 last=2997
PASS N=1024 grid=4 block=256 calculated_extra=0 checked=1024 last=3069
PASS N=1025 grid=5 block=256 calculated_extra=255 checked=1025 last=3072
PASS grid=4 N=1025 prefix_ok=1024 c[1024]=-1 (untouched)
PASS N=1025 b.len=1024 host rejected, output unchanged: sum_pairs: size requirement `b.len() >= c.len()` violated: left-hand side is 1024, right-hand side is 1025
✓ SUCCESS: All 1024 elements correct!
========= ERROR SUMMARY: 0 errors
PASS N=1000 grid=4 block=256 calculated_extra=24 checked=1000 last=2997
PASS N=1024 grid=4 block=256 calculated_extra=0 checked=1024 last=3069
PASS N=1025 grid=5 block=256 calculated_extra=255 checked=1025 last=3072
PASS grid=4 N=1025 prefix_ok=1024 c[1024]=-1 (untouched)
PASS N=1025 b.len=1024 host rejected, output unchanged: sum_pairs: size requirement `b.len() >= c.len()` violated: left-hand side is 1024, right-hand side is 1025
========= ERROR SUMMARY: 0 errors
```

## standalone

```text
vecadd.exe
=== Unified Compilation Vector Addition ===

Input vectors (first 5 elements):
  a = [0.0, 1.0, 2.0, 3.0, 4.0]
  b = [0.0, 2.0, 4.0, 6.0, 8.0]

Output vector (first 5 elements):
  c = [0.0, 3.0, 6.0, 9.0, 12.0]

✓ SUCCESS: All 1024 elements correct!
```

## doctor

```text
cargo-oxide environment check
==============================

Rust toolchain... ✓ rustc 1.99.1 (58cf8f9c3 2026-10-13)
rust-toolchain.toml... ✓ channel 1.99.1
Pinned toolchain active... ✓ 1.99.1-x86_64-pc-windows-msvc (overridden by environment variable RUSTUP_TOOLCHAIN)
Required rustup components... ✓ rust-src, rustc-dev, rust-analyzer, clippy, rustfmt, llvm-tools
Codegen backend... - not built yet (run `cargo oxide setup`)
Project config (.cargo/cuda-oxide.toml)... - not present (using defaults)
Shared cache (external projects)... - empty; external projects build on first use
CUDA headers (cuda.h)... ✓ <CUDA_TOOLKIT_PATH>\include/cuda.h (via CUDA_TOOLKIT_PATH)
CUDA toolkit (nvcc)... ✓ Cuda compilation tools, release 13.0, V13.0.88 (<CUDA_TOOLKIT_PATH>\bin\nvcc.exe)
libNVVM (libnvvm.so)... ✓ libNVVM 2.0
nvJitLink (libnvJitLink.so)... ✓ nvJitLink 13.0
libdevice (libdevice.10.bc)... ✓ <CUDA_TOOLKIT_PATH>\nvvm\libdevice\libdevice.10.bc
llc (LLVM)... ✓ LLVM version 23.1.1-rust-1.99.1-stable (<home>\.rustup\toolchains\1.99.1-x86_64-pc-windows-msvc\lib\rustlib\x86_64-pc-windows-msvc\bin\llc.exe)
clang / libclang resource dir... ✗ no clang could report its resource directory
  Host `cuda-bindings` uses bindgen, which needs clang + its resource headers.
  Install with: sudo apt install clang-21
  (or at minimum `libclang-common-21-dev` alongside your libclang)
NVIDIA driver / GPU... ✓ NVIDIA GeForce RTX 5070 Laptop GPU (compute capability 12.0, driver 621.24)
cuda-gdb (optional)... - not found (only needed for `cargo oxide debug`)
compute-sanitizer (optional)... ✓ Version 2025.3.1.0 (build 36400806) (public-release) (<CUDA_TOOLKIT_PATH>\bin\compute-sanitizer.BAT)
```
