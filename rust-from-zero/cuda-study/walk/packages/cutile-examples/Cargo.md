# cutile-examples · GPU 样例为什么也会卡在 CPU 指令

[逐段目录](../../README.md) · [`cutile-rs/cutile-examples/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml) · 43 行 · 5 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L1-L12)**　教学示例不发布，沿用 workspace 元数据。

**[L13–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L13-L21)**　experimental-tune 只是转发开关。reference-cpu 才会拉入 Candle。注释记录了 aarch64 通用目标缺 fullfp16 时，CPU 数学库可能先在汇编阶段失败。默认关闭让其他示例仍可运行。

**[L22–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L22-L25)**　autotune 单独要求特性，避免未开启实验 API 就编译这个目标。

**[L26–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L26-L37)**　公用库依赖编译器、IR 和主机层。两个 Candle 包均 optional，和 [源码条件](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L11-L24) 配合才真正移除 CPU 参考依赖。

**[L38–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L38-L43)**　仅示例目标用的 cutile、cutile-kernels、Tokio、JSON 留在 dev-dependencies。普通库构建成功还不能覆盖所有示例的依赖组合。
