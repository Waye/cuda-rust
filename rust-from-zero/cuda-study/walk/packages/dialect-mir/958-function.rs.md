# dialect-mir · 如何挡住错挂到裸指针的标记

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/ops/function.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/function.rs) · 选读 87 / 405 行 · 2 段 · 全文件 14 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

属性键按源参数编号。验证器会再次核对函数、编号、类型和对齐，防止改写后的 IR 继续携带失效保证。

[地图 02 · 切片与别名](../../../map/compiler.md#step-02)　·　[L125–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/function.rs#L125-L154)　·　[下一处 · 拆分参数](../mir-lower/1430-func_abi.rs.md)

## 选读依据

**[L125–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/function.rs#L125-L154)**　`set_reference_param_validity` 和查询方法共用同一种键，读取返回可选值。缺标记时后续阶段没有依据补出额外承诺。

**[L312–368](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/function.rs#L312-L368)**　内核之外、越界、属性类型错误、对齐为零或非二次幂都会失败。还要检查指针或切片的 `pointer_kind` 确为引用。LLVM 的裸指针形状已经不足以补做这项检查。
