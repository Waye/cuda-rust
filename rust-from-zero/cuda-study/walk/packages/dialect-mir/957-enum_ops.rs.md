# dialect-mir · 只知道待写的序号，能否直接写入指针？

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/ops/enum_ops.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/enum_ops.rs) · 选读 128 / 566 行 · 3 段 · 全文件 9 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

指针指向的枚举决定哪些变体能实际构造，也决定应在哪个位置存什么。地址仍有类型时就要核对这些信息。

[地图 16 · 枚举判别值](../../../map/optimization.md#step-16)　·　[L113–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/enum_ops.rs#L113-L153)　·　[下一处 · 定位字节](../mir-lower/1429-enum_layout.rs.md)

## 选读依据

**[L113–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/enum_ops.rs#L113-L153)**　按变体序号取得声明，排除越界与已知不可构造的变体。字段数一致后再逐项核类型，避免合法的序号掩盖不匹配的载荷。

**[L224–258](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/enum_ops.rs#L224-L258)**　读判别值的输入必须是至少有一种可构造变体的枚举。输出类型必须匹配逻辑判别类型，不能直接返回用于存储的窄整数。

**[L340–391](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/enum_ops.rs#L340-L391)**　写入要求可变枚举指针。操作记录的枚举类型必须等于指针的目标类型，目标序号还要在范围内且明确可构造。
