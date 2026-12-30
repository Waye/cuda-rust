# mir-lower · 哪些聚合值得继续证明？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/types/packed_shared_shape.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/packed_shared_shape.rs) · 选读 49 / 71 行 · 3 段 · 全文件 2 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

先查看类型树能否递归拆开。这个判断只回答是否认识各个组成部分，不能替代大小、展开量和使用位置的核验。

[地图 05 · 共享指针宽度](../../../map/decisions.md#step-05)　·　[L19–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/packed_shared_shape.rs#L19-L37)　·　[下一处 · 替换存储类型](1426-target_stable_storage.rs.md)

## 选读依据

**[L19–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/packed_shared_shape.rs#L19-L37)**　对零长数组和元素本身为空的数组递归判断。结构或元组要所有子项都为空才归为零大小。无存储的子项不用制造指针转换。

**[L42–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/packed_shared_shape.rs#L42-L54)**　数值和指针作为叶子直接接受。这一步还没有决定哪个指针要转换，也没有对地址的实际用途下结论。

**[L55–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/packed_shared_shape.rs#L55-L71)**　结构体、元组和数组分别取得子类型，只有所有非空子项都能处理才继续。遇到不认识的形状不会按整数大小给它找替代类型。
