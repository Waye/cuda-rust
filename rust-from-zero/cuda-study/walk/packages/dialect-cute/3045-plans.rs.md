# dialect-cute · 为什么要分开算 512 列和 77,824 字节？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/plans.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/plans.rs) · 选读 68 / 347 行 · 3 段 · 全文件 9 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

512 列约束输出的张量内存容量，77,824 字节是给定形状下两个 CTA 共同搬运的输入总量。两者由不同字段决定。

[地图 03 · 张量内存寿命](../../../map/optimization.md#step-03)　·　[L18–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/plans.rs#L18-L43)　·　[下一处 · 核生命周期](3047-verify.rs.md)

## 选读依据

**[L18–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/plans.rs#L18-L43)**　通用计划把计量单位定为每个 CTA 的列数，约束 CTA 组大小为 2，列数必须是范围内的二次幂。

**[L82–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/plans.rs#L82-L91)**　A、B0、B1 各有 K 个 FP16 元素沿行展开。代入测试形状得 `(256 + 192 + 160) × 64 × 2 = 77,824`。这已经包含两个 CTA。算术溢出返回空值。

**[L93–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/plans.rs#L93-L124)**　先复用通用检查，再收紧到 M256、K64、512 列。两段 N 各按 16 对齐，局部共享布局只包含对应行数的一半，因此单个 CTA 的输入字节会少一半。
