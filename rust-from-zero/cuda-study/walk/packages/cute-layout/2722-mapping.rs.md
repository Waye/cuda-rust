# cute-layout · 如何测试一段布局代数

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs) · 222 行 · 9 段 · 8 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

要检验左逆，先确认原布局没有把两个坐标映到同一位置，再逐点验证能否还原原坐标。　[L200–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L200-L222)

<details>
<summary>逐段核对原文（9 段）</summary>

## 按源码顺序

**[L1–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L1-L18)**　coalesce_examples 用连续、含单点轴、不可合并、全单点四种样本核对表达式。它主要锁定标准化后的写法。

**[L19–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L19-L40)**　flatten_is_definitional 检查秩、叶顺序，再核对所有扁平编号的偏移。嵌套例子覆盖左右不同的分组方式，最后验证单叶去括号。

**[L41–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L41-L71)**　composition_is_definitional 先从 coalesce 结果算各位起始边界，枚举单轴右操作数。只挑能落在范围内，且满足此处限制的一部分组合。

**[L72–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L72-L99)**　跳过不符合筛选条件和 composition 返回错误的组合。对成功结果逐点验 r(i) = a(b(i))，并要求至少 61 组。这个性质测试不会自动揭示所有误拒绝。

**[L100–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L100-L120)**　两个已知样本分别锁定嵌套结果的表示和二维结果的逐项值。

**[L121–143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L121-L143)**　带 padding 的 (6,4):(1,10) 遇到步幅 4，走四次要访问偏移 0、4、12、20。当前表示不能安全跨越该边界，组合和切块都要报错。只走两次可行，防止拒绝范围过宽。

**[L144–178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L144-L178)**　complement_is_definitional 把原图和补集联合枚举，排序后与完整目标区间比较。计数相同仍可能重复漏格，比较整个序列才能发现。

**[L179–199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L179-L199)**　right_inverse_is_definitional 在逆的实际定义域内验 a(r(i))。对样本中紧凑布局额外检查逆的长度，阻止退化为只覆盖一个点。

**[L200–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L200-L222)**　left_inverse_is_definitional 先排序去重判断原图是否单射，再逐原坐标验 r(a(i))。左右逆的测试循环上界体现了它们分别承诺什么。

</details>

<details>
<summary>按函数名查定义（8 项）</summary>

## 直接查定义

[`coalesce_examples` L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L12-L17) · [`flatten_is_definitional` L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L22-L39) · [`composition_is_definitional` L55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L55-L98) · [`composition_known_examples` L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L102-L119) · [`composition_rejects_walks_that_leave_a_non_dividing_mode` L126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L126-L142) · [`complement_is_definitional` L147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L147-L177) · [`right_inverse_is_definitional` L182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L182-L198) · [`left_inverse_is_definitional` L203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L203-L222)

</details>
