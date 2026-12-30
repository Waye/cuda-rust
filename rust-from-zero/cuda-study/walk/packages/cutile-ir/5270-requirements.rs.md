# cutile-ir · 能否用一个大版本号代替目标检查？

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/src/requirements.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/requirements.rs) · 选读 62 / 340 行 · 4 段 · 全文件 5 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

每项特性分别定义最早格式和硬件限制。版本号通过后，还要按该特性要求比较硬件。

[地图 12 · 字节码验证](../../../map/optimization.md#step-12)　·　[L34–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/requirements.rs#L34-L65)　·　[下一处 · 验操作数](5272-verify_target.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L34–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/requirements.rs#L34-L65)**　硬件条件分为任意、至少某型号、指定型号和限定集合。后两类不能由数字更大推导出兼容。

**[L104–115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/requirements.rs#L104-L115)**　基线是 13.2 且至少 SM 80。块缩放矩阵乘要求 13.3 且至少 SM 100。GDC 令牌的格式起点又是 13.4。

**[L139–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/requirements.rs#L139-L147)**　同样是 13.4，有的条件限定具体架构，有的允许从某个 SM 起。预览外部调用单独列在 13.5。

**[L332–340](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/requirements.rs#L332-L340)**　操作码只映射到一个特性标识。写入和目标检查可以共享这份起始版本表，避免两端独立维护数字。

</details>
