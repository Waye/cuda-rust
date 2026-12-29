# cuda-device · 纯内核依赖图怎么瘦下来

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-device/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml) · 30 行 · 4 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml#L1-L10)**　设备原语与类型是每份内核都可能使用的层，额外依赖的成本会传到所有使用者。

**[L11–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml#L11-L17)**　cuda-macros 继承 [工作区关默认特性的配置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L98-L102)，避免在纯内核图里生成加载器。反例是一个只写计算、不创建上下文的包，因为展开代码引用了宿主路径，仍被迫安装驱动头文件。

**[L18–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml#L18-L23)**　通过单独的 no_std cuda-repr 与主机共享标记，向量借 bytemuck 的 Pod 支持 cast_chunks。能在两边识别同一个 trait 就够，不必从 cuda-core 拉进资源管理。

**[L24–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml#L24-L30)**　trybuild 是开发依赖。专门登记由 cargo oxide 在完整调试模式控制的内部 cfg，可以一边检查拼写一边让正常构建保持默认行为。
