# hashmap_v2 · 为何额外指定 bench

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/run-bench.sh`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/run-bench.sh) · 13 行 · 2 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/run-bench.sh#L1-L9)**　普通运行保留 12 个硬件检查，避免冒烟测试顺便跑完整性能矩阵。

**[L10–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/run-bench.sh#L10-L13)**　Bash 严格模式，从脚本自身位置回到 cuda-oxide，exec 选择第二个 binary 并原样转发额外参数。Windows 可在相同目录直接调用编译工具。
