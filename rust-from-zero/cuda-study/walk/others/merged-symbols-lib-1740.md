# 合并 PTX 的库侧 · 设备符号也需要命名空间

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/merged-symbols-lib/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/merged-symbols-lib/src/lib.rs) · 84 行 · 6 段 · 4 个 Rust 函数或声明

## 按源码顺序

**[L1–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/merged-symbols-lib/src/lib.rs#L1-L22)**　回归 #1277 同时构造三族重名风险。静态共享数组、设备全局变量原本容易由各自包内序号撞名，动态共享池还可能合并成功却静默丢掉一方的对齐承诺。

**[L23–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/merged-symbols-lib/src/lib.rs#L23-L33)**　用 `LIB_TAG` 初始化 `LIB_SLOT`。设备读出的特有常量不仅能检查“读到了值”，还能判断来自哪个包。

**[L34–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/merged-symbols-lib/src/lib.rs#L34-L43)**　`pool_base_addr` 把动态共享池的指针作为 u64 返回。两个 crate 都调用这个函数，但能到达它的启动契约集合不同。把辅助函数源码相同当成共享声明必然相同会丢信息。

**[L44–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/merged-symbols-lib/src/lib.rs#L44-L61)**　`lib_shared_roundtrip` 由 x 线程 0 在共享槽中写 1.5，块屏障后再读回。通过 [单块一维启动](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/src/main.rs#L185-L210)才能把 x 为零解释成唯一写入者。这项几何条件并非由 is_empty 检查给出。

**[L62–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/merged-symbols-lib/src/lib.rs#L62-L69)**　`lib_global_read` 只读库内静态槽并写回输出首项。若链接后恰好取到应用侧同名数据，实际值将与 LIB_TAG 不同。

**[L70–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/merged-symbols-lib/src/lib.rs#L70-L84)**　`lib_pool_addr` 固定每块 32 个线程、256 字节动态池和 128 字节对齐。宿主对照应用侧 16 字节契约并交换合并顺序，区分声明完整性和实际地址满足约束两项检查。
