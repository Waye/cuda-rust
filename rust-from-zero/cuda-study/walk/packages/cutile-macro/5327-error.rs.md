# 宏诊断 · 在用户写错的位置报错

[逐段目录](../../README.md) · [`cutile-rs/cutile-macro/src/error.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs) · 76 行 · 5 段 · 8 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L1-L23)**　`Error::Syn` 是单分支包装，核心信息是 syn 错误携带的位置。先保留位置再决定输出格式，比最早转成字符串更方便。

**[L24–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L24-L37)**　`From` 支持 `?` 自动传播。`to_compile_error` 将错误转成可供 rustc 处理的 token，保留锚点。

**[L38–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L38-L47)**　`Display::fmt` 给人读的描述增加语法错误前缀，同时实现标准 Error。格式化结果与发送给编译器的 token 是两条路径。

**[L48–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L48-L62)**　`syn_err` 从指定 span 建错误，`syn_error_at<T>` 用任意成功类型包装 Err，`call_site_error<T>` 没有更好锚点时退到调用位置。

**[L63–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L63-L76)**　为任意 Spanned 实现 `SpannedError::err<T>`。调用点能直接写 `ty.err(...)`，让编译器标出具体参数。见 [引用参数检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L110-L127)。

## 直接查定义

[`From<syn::Error> for Error::from` L25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L25-L27) · [`Error::to_compile_error` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L31-L35) · [`Display for Error::fmt` L39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L39-L43) · [`syn_err` L49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L49-L51) · [`syn_error_at` L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L54-L56) · [`call_site_error` L59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L59-L61) · [`SpannedError::err` L66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L66) · [`SpannedError for S::err` L73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/error.rs#L73-L75)
