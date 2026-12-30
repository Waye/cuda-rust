# cuda-device · 长度正好是四的倍数，能原地转成 F32x4 吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-device/src/vector.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/vector.rs) · 选读 54 / 510 行 · 3 段 · 全文件 13 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

视图重解释不会重新分配或补齐数据。长度与起点对齐共同决定能否安全建立新引用。

[地图 09 · 访存顺序](../../../map/decisions.md#step-09)　·　[L253–265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/vector.rs#L253-L265)　·　[下一处 · 核对生成指令](../../others/2553-main.rs.md)

## 选读依据

**[L253–265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/vector.rs#L253-L265)**　不可变视图先取得向量个数。空切片走独立分支，避免沿用一个只为标量对齐的空指针。非空时才按更强的类型解释相同存储。

**[L270–280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/vector.rs#L270-L280)**　可变视图沿用相同的检查，从原有独占借用得到新的独占视图。转换本身没有解决多个线程同时写到同一项的问题。

**[L284–313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/vector.rs#L284-L313)**　编译期断言向量没有多余存储。非空路径拒绝零宽、零大小、尾部不足一组以及地址未对齐。只切走一个标量可能使原来可用的宽视图失效。
