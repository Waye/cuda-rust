# cutile-compiler · 输入 AST 与输出可执行体在一处会合

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml) · 33 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml#L1-L15)**　继承发布信息，默认特性为空。单看包的关键词 mlir 不能推出它会在普通编译时链接一整套 MLIR。

**[L16–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml#L16-L25)**　syn、quote 和 prettyplease 服务语法变换。half、stacker、uuid、anyhow 帮助表达数据、递归及错误。后续追代码时需要区分按 token 工作的步骤和按 IR 值工作的步骤。

**[L26–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml#L26-L33)**　同时依赖底层主机、异步、纯 Rust Tile IR、linkme 和摘要库。它可以衔接注册、编译与设备端产物，纯 IR 包则不必反向依赖这些机制。
