# cutile-macro · 走进编译器之前的生成层

[逐段目录](../../README.md) · [`cutile-rs/cutile-macro/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml) · 29 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml#L1-L15)**　名称只说明它提供模块宏。`proc-macro = true` 才说明 Cargo 需要为编译时加载生成这种库，不能拿它当作 GPU 二进制。

**[L16–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml#L16-L18)**　trybuild 是开发依赖，适合固定正负输入和错误位置。运行库的 launch 测试看不到所有编译期失败。

**[L19–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml#L19-L29)**　syn、proc-macro2、quote 负责解析、位置和输出，另有命名转换与 sha2。对 cutile-compiler 的依赖意味着宏在生成代码时也能共用编译器的类型与语法工具。
