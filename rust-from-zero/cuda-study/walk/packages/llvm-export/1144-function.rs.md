# llvm-export · LLVM 文本怎样避免重复写对齐

[逐段目录](../../README.md) · [`cuda-oxide/crates/llvm-export/src/export/function.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/function.rs) · 选读 74 / 1,629 行 · 3 段 · 全文件 19 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

导出时只消费已验证的属性。与网格常量共用同一个物理参数时，对齐统一交给网格常量的输出逻辑。

[地图 02 · 切片与别名](../../../map/compiler.md#step-02)　·　[L138–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/function.rs#L138-L158)

## 选读依据

**[L138–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/function.rs#L138-L158)**　有标记就写 `nonnull`。对齐大于 1 且允许时才写 `align`。另按标记分别决定 `noalias` 与 `dereferenceable(n)`，后者要求正字节数。

**[L885–910](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/function.rs#L885-L910)**　针对展开后的 LLVM 参数再次核对内核身份、参数上界和指针类型。此处能发现误指向长度的标记，却已无法判定源类型是否为 Rust 引用。

**[L1086–1112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/function.rs#L1086-L1112)**　逐个参数先写类型，再合并引用与网格常量属性。后者存在时传入 `include_alignment = false`，其余引用保证仍可保留。
