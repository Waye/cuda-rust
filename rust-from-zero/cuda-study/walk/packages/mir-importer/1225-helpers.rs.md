# mir-importer · 原本独立的寄存器值为何会变成数组？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/terminator/helpers.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/helpers.rs) · 选读 34 / 1,121 行 · 2 段 · 全文件 22 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

某些设备操作一次返回多项，但 Rust 接口希望得到一个数组。导入器必须先适配语义，同时留下恢复原值的线索。

[地图 06 · 局部数组代价](../../../map/decisions.md#step-06)　·　[L264–273](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/helpers.rs#L264-L273)　·　[下一处 · 限定候选数](../dialect-mir/949-aggregate.rs.md)

## 选读依据

**[L264–273](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/helpers.rs#L264-L273)**　给构造操作加一个专用布尔属性。这是后续搜索的起点，不能单靠一个标记跳过对使用关系的检查。

**[L281–304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/helpers.rs#L281-L304)**　按生产者结果的原顺序构造无符号 32 位元素数组。位置和专用属性随新节点保存，数组紧跟生产者。任意拼接的用户数组不能仅凭长度获得同等待遇。
