# mir-importer · 聚合常量里从另一字段跨进来的指针怎么发现？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/rvalue/const_alloc.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_alloc.rs) · 选读 129 / 2,292 行 · 4 段 · 全文件 40 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

把重叠、来源起点和加数解码分开检查。范围相交只证明有冲突的可能，不能直接归属给当前字段。

[地图 17 · 指针重定位](../../../map/decisions.md#step-17)　·　[L401–414](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_alloc.rs#L401-L414)　·　[下一处 · 拆出符号记录](1221-statics.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L401–414](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_alloc.rs#L401-L414)**　两个半开区间相交才报出，恰好相邻不冲突。用饱和加法找右端点，避免极大偏移回绕后漏掉从左边跨进来的指针字。

**[L426–458](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_alloc.rs#L426-L458)**　薄指针只取字段起点的唯一来源。重复起点和字段内部的其他来源都报错。没有来源返回空值，由调用者判断该类型能否处理。

**[L467–505](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_alloc.rs#L467-L505)**　这条常量字段路径按目标端序还原加数，最多解 16 字节，越界或有未初始化字节就拒绝。这个解码上限不代表设备支持 16 字节的指针槽。

**[L819–861](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_alloc.rs#L819-L861)**　最后反过来查聚合区内有没有来源起点不落在任何字段里。把带有指针信息的填充直接丢掉会破坏后续重建。

</details>
