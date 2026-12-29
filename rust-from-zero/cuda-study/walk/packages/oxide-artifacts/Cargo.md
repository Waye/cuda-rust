# oxide-artifacts · 谁需要解析对象文件

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-artifacts/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/Cargo.toml) · 18 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/Cargo.toml#L1-L10)**　0.2.1 的共享设备产物元数据独立版本。将描述放在中立包，构建端写和宿主读可以共享格式定义。

**[L11–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/Cargo.toml#L11-L16)**　默认不启用对象解析。object-read 声明 read、std，object-write 声明 write，object 组合两者。实测单开任一项仍会连带开启另一项。原因是 object/read 等强转发会激活同名的 object 特性。保留 dep:object 并把转发改成 object?/read 等的独立副本中，两条路径才分离。详见[特性对照](../../../map/cargo-lab.md)。

**[L17–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/Cargo.toml#L17-L18)**　object 依赖可选，关闭默认功能。上层开关决定实际编译的读写能力。跨图的来源统一另见 [Windows 后端补丁](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21)。
