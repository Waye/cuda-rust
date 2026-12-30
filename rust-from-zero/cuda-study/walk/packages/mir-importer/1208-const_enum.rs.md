# mir-importer · 编译期解码能否提前转换为 usize？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/rvalue/const_enum.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_enum.rs) · 选读 57 / 651 行 · 3 段 · 全文件 15 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

主机的索引位宽可能小于被解析的存储。先截断再比较会把本该落在区间外的值误认成某个变体。

[地图 16 · 枚举判别值](../../../map/optimization.md#step-16)　·　[L319–338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_enum.rs#L319-L338)　·　[下一处 · 检查类型](../dialect-mir/957-enum_ops.rs.md)

## 选读依据

**[L319–338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_enum.rs#L319-L338)**　先以 u128 做回绕减法，再用实际存储的掩码截取结果。只有无符号相对值不超过区间长度减一，才转成主机索引并加起始下标。

**[L576–596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_enum.rs#L576-L596)**　显式标签的常量逐个对照声明值，双方都掩到相同宽度。找不到即返回空，不把原始字节直接拿去索引变体表。

**[L635–650](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_enum.rs#L635-L650)**　两个回归测试分别拦住提前截断和忘记回绕。128 位的 2⁶⁴ 不能先截成主机的 0。八位的 0 则恰好是 255 的下一个编码。
