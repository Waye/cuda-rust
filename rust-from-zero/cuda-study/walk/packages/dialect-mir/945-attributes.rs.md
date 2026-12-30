# dialect-mir · 只知道引用非空和对齐时怎样表示

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/attributes.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/attributes.rs) · 选读 27 / 241 行 · 1 段 · 全文件 11 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

属性存在即表示非空。其余三项可以独立表达，避免后续代码把未知长度当成至少有一个元素。

[地图 02 · 切片与别名](../../../map/compiler.md#step-02)　·　[L79–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/attributes.rs#L79-L105)　·　[下一处 · 校验标记](958-function.rs.md)

## 选读依据

**[L79–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/attributes.rs#L79-L105)**　`ReferenceParamValidityAttr::new` 只要求对齐，默认不声称 `no_alias`，字节数默认为零。对齐 1 也记录在 MIR 里，打印时才省略。
