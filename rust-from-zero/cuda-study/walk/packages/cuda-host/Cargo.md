# cuda-host · 哪些能力要在主机侧显式打开

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-host/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml) · 38 行 · 5 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L1-L10)**　宿主工具有自己的一套依赖和版本。用户可以只构建设备定义，也可以接入数据准备、装载和发射。

**[L11–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L11-L17)**　依赖 cuda-device，同时显式给 cuda-macros 请求 host，保证有模块加载器和包装函数。两个方向的特性开关在 [混合图注意事项](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L14-L36) 会合。

**[L18–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L18-L25)**　cuda-core 管资源，finalizer 管产物，ptx-parse 处理文本，oxide-artifacts 开 object-read。cuda-async 是可选依赖，普通装载路径无需拥有异步运行时。

**[L26–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L26-L33)**　Linux 和 Android 单独加 libc，平台映射与文件身份细节不让其他目标承担。async 同时开运行库和宏特性，避免生成了异步 API 却没有相应实现。

**[L34–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L34-L38)**　测试通过与主机库同源的注册表包构造 bundle，避免两个来源相同名字的结构体类型不兼容。
