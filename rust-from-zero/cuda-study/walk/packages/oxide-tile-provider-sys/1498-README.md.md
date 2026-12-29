# provider-sys 文档 · 读 README 后还要核对哪条路径

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider-sys/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md) · 45 行 · 4 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md#L1-L16)**　描述动态库入口、vtable 协议和 bindgen 链。生成宏和真正执行回调的 runtime 是两个包。

**[L17–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md#L17-L29)**　文档说明外部头不随这里发布，给出从头生成的方式。[实际默认分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L71-L75) 还可以使用仓库自带的 Rust 绑定。缺少原始 C 头和无法构建现有绑定是不同结论。

**[L30–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md#L30-L36)**　预发布布局可能在相同版本号下变化，因此需要内容校验。文档提到的 unpinned 开关只影响摘要差异，[版本宏](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L141-L171) 仍强制一致。

**[L37–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/README.md#L37-L45)**　enum 采用整数 newtype，另外导出版本与符号。已有绑定的布局约束来自生成时的头，成功运行默认测试并不意味着此次对一份本机头重新做过 libclang 验证。
