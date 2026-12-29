# cutile · 用户只导入一包，底下需要哪些角色

[逐段目录](../../README.md) · [`cutile-rs/cutile/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml) · 44 行 · 5 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L1-L12)**　库入口组合设备 DSL、主机张量和提交 API。readme 指向上一级，使多个包能围绕同一套使用说明组织。

**[L13–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L13-L18)**　默认特性为空，`experimental-tune` 只负责切换实验模块的可见性，使用者选择承担接口变化。

**[L19–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L19-L28)**　syn、quote、数值与半精度类型属于直接依赖，运行侧也会处理语法和类型元数据。cuda-async 的显式相对路径用于 trybuild 归一化外部工作区的诊断，仍要求主机包 0.5.0。

**[L29–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L29-L37)**　宏、编译器、IR、linkme、序列化与并发映射在入口包汇合。宏和编译器的单独发布不能忽略 [隐式生成接口的约束](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L80-L94)。

**[L38–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L38-L44)**　dev 使用 tokio、sha2 和 trybuild，测试驱动、产物检查与编译诊断可分别验证。
