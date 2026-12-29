# cargo-oxide · 诊断命令能不能在缺少 Toolkit 时启动

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml) · 33 行 · 3 段 · 0 个 Rust 函数或声明

同包　[main.rs](README.md)

## 按源码顺序

**[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L1-L14)**　这是 cargo 子命令，二进制目标明确指定 src/main.rs。把入口独立打包，让诊断环境与编译实际用户程序分开。

**[L15–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L15-L19)**　注释提出一个可以检查的依赖约束。doctor 的职责包括诊断缺失的 Toolkit，如果构建自己先依赖 cuda-bindings 的头文件生成脚本，最需要它的人反而用不上。

**[L20–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L20-L33)**　clap 负责命令解析，finalizer、libnvvm-sys、nvjitlink-sys 都允许推迟加载。静态处理还需要产物、Tile 描述、字节码、PTX 解析与调度、保留符号、JSON 和 TOML。检查边界要连传递依赖一起看。
