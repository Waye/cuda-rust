# cute-layout · 布局文本为什么保留嵌套括号

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/parse.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/parse.rs) · 116 行 · 4 段 · 6 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/parse.rs#L1-L45)**　`IntTuple::fmt` 递归写整数或括号包围的子树，逗号只分隔同层项。Layout::fmt 把形状树与步长树配对。诊断和参考实现对照使用同一格式。

**[L46–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/parse.rs#L46-L60)**　ParseLayoutError 由单一类型表示语法失败，Display 给出固定短消息。调用者想标注原始文本位置，还需要上层上下文。

**[L61–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/parse.rs#L61-L88)**　`parse_int_tuple` 每次返回解析的子树及剩余切片。开括号就至少读一项，接着只允许逗号或右括号。整数词段允许负号，最终的合法性和宽度交给 i64 解析。

**[L89–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/parse.rs#L89-L116)**　IntTuple 的 FromStr 要求只剩空白，防止接受一个合法前缀。Layout 的版本还要求中间有分隔符，两棵树同构。它没有验证尺寸、紧凑性、无重叠或静态验证限额。
