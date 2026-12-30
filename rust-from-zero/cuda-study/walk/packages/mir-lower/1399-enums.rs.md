# mir-lower · 解码时哪一步必须先扩宽？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs) · 选读 145 / 2,205 行 · 5 段 · 全文件 24 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

范围比较和逻辑编号加法使用两套位宽。前者保留存储的回绕行为，后者必须能表示高编号变体。

[地图 16 · 枚举判别值](../../../map/optimization.md#step-16)　·　[L293–312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs#L293-L312)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L293–312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs#L293-L312)**　编码结果为空时移除设置判别值的操作。需要写时，按记录的字节偏移取得地址再存入载体常量，不假设标签永远在首字节。

**[L347–369](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs#L347-L369)**　直接标签从布局指定的槽提取。只有一种可构造变体时，按声明表生成常量，即使唯一合法序号也不必把判别值猜成零。

**[L370–410](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs#L370-L410)**　取出载体，指针先转成同宽整数。减去 niche 起点后，以无符号小于等于比较相对值和区间跨度，保留物理位宽的回绕。

**[L411–453](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs#L411-L453)**　根据宽度关系选择截断、零扩展或沿用原值。再用逻辑位宽加起始下标，最后按先前的范围判断选中计算结果或默认变体。

**[L2047–2064](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs#L2047-L2064)**　测试确认产生了一次零扩展，且加法两端都是 16 位。检查运算本身的宽度才能排除先在八位下算错、最后才扩宽的实现。

</details>
