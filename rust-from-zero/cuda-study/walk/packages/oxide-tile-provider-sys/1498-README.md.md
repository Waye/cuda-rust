# oxide-tile-provider-sys · 谁拥有回调接口

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider-sys/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md) · 45 行 · 5 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md#L1-L10)**　在汇编器处理 Tile 内核时装入的宿主动态库里，入口先返回函数表，再由表查实现及代码。这里是 C ABI，行为由 [provider](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L1) 实现。注册与调用是两个独立的故障点。

**[L11–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md#L11-L16)**　图示头文件到 OUT_DIR 的现场生成路径。与 [实际分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L47-L75) 对读，未指定头文件时还有复制仓库内绑定的路径。

**[L17–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md#L17-L29)**　外部头来自 Tile IR 编译器源码。文档指出接口仍处于预发布阶段，独立发布的 CUDA 工具链不能当成头文件来源。此处关于构建必需品的说明需要结合 build.rs 和 [锁文件](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock#L3-L10) 看。

**[L30–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md#L30-L36)**　ABI 仍可能在相同版本号下面改变布局，因此记录生成依据的指纹。即使显式允许不同头，[版本宏检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L141-L170) 也会继续执行。

**[L37–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md#L37-L45)**　整数 newtype 留下未知枚举值的表达空间。ABI_VERSION、ENTRY_SYMBOL 分别解决协商和符号查找。不要从这段文档就断言本地执行了 bindgen，先看实际采用哪份绑定。
