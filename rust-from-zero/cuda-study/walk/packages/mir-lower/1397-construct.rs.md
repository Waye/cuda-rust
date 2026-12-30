# mir-lower · 能算出字段地址，就一定能拼出一个结构值吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/construct.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/construct.rs) · 选读 57 / 1,001 行 · 3 段 · 全文件 14 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

地址路径能退到字节偏移，构造完整值还要确认整体表示。前者成功不能作为后者的凭据。

[地图 04 · 字段与填充](../../../map/decisions.md#step-04)　·　[L62–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/construct.rs#L62-L81)　·　[下一处 · 还原字段](1400-fields.rs.md)

## 选读依据

**[L62–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/construct.rs#L62-L81)**　输入数先按声明字段数检查。若槽表无法忠实表示整个值，要求保留指针并通过精确字节路径访问。此时盲目拼装会把错误延迟到复制或传参。

**[L88–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/construct.rs#L88-L102)**　对紧凑布局中的共享空间指针再检查专门的内部调用约定。仅凭这一版尺寸能对上，不能保证切换目标表示后仍保持相同存储。

**[L104–125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/construct.rs#L104-L125)**　从未定义的聚合值出发。按内存次序遍历，取输入时用声明下标，写入时用映射槽号。零大小成员不产生插入指令，全部为空时仍有一个类型正确的结果。
