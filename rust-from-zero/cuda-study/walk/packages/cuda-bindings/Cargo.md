# cuda-bindings · 生成 ABI 与加载驱动属于不同阶段

[逐段目录](../../README.md) · [`cuda-bindings/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml) · 39 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml#L1-L17)**　普通 Rust 库关闭文档测试。`libloading` 是正常依赖，实际运行时符号查找依赖它。

**[L18–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml#L18-L24)**　大量复杂依赖属于 build-dependencies。bindgen 解析 C 声明，syn、quote 和 prettyplease 便于改写、输出 Rust。应用使用方不需要在每次 CUDA 调用时重复解析头文件。

**[L25–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml#L25-L39)**　测试另引入 bindgen 与 syn，用于直接校验生成结构。lint 例外主要针对底层接口的命名和复杂度，不会替调用者验证指针生存期。
