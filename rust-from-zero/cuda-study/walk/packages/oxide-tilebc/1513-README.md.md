# oxide-tilebc · 为什么同一函数要描述两次

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tilebc/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/README.md) · 56 行 · 6 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/README.md#L1-L11)**　调用者声明按整个 tile 说话，原生实现按单次调用收到的片段说话。打包还需要实现代码。这里专门写头两个说明，不承担通用程序的 IR 编码。

**[L12–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/README.md#L12-L25)**　声明和实现各自写为独立字节码，和 LTOIR 一同输入汇编器。发布预览版时按工具支持的最新版本写，不能只看最低版本阈值。

**[L26–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/README.md#L26-L39)**　ReLU 输入输出具有相同的 128 个 f32，声明侧只说明 In / Out。实现侧分别给一个标量的内存布局与单元素连续内存、以及从参与线程到 tile 元素的映射。

**[L40–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/README.md#L40-L47)**　构造 Library 后先验证，两个 writer 各按版本生成字节码。同时可以展开可读文本用于核对参数顺序和布局。

**[L48–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/README.md#L48-L53)**　写参数必须连续，片段要与声明的类型和访问吻合，参与者要覆盖 tile，按值传递还受只读和存储空间限制。验证覆盖结构规则，函数数值逻辑需要真正在设备端执行。

**[L54–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/README.md#L54-L56)**　说明给出了作者用实际打包与 C++ 调用校对格式的方式。当前机器是否能读这些字节还取决于本地汇编器的预览版本。
