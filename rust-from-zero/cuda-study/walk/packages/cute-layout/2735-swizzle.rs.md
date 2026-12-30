# cute-layout · 位重排能保留多大的连续块

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs) · 422 行 · 11 段 · 19 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

先看位重排保留哪些低位。最低四位不变时，原本对齐的 16 字节块内部仍然连续，块与块之间的次序却可能改变。　[L384–422](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L384-L422)

<details>
<summary>逐段核对原文（11 段）</summary>

## 按源码顺序

**[L1–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L1-L25)**　Swizzle 输入是局部相对偏移。共享内存中改变放置顺序可用于分散对同一存储体的访问，实际冲突还要结合参与线程和指令。转换数值本身不执行复制。

**[L26–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L26-L61)**　B 表示位宽，M 是不动的低位数，S 是有符号的相对位移。正位移把高位移右，负位移把低位移左。源与目标分离时，同一组源位可连续两次异或回原值。

**[L62–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L62-L105)**　字节单位下保留低四位，已经对齐的 16 字节块就能整体移动。以元素计量时保留的是 16 个元素。结构的三个字段各用无符号宽度或有符号偏移表达。

**[L106–152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L106-L152)**　BIT_WIDTH 为 32，限制可选位域的位置。new 遇到非法参数就 panic。try_new 返回 Option，供解析编译器输入时把错交回诊断接口。

**[L153–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L153-L181)**　`parameters_are_valid` 用 unsigned_abs 取得距离，要求距离至少等于位宽，再逐项检查求和无溢出，最高范围不超过 32。公开字段允许直接构造，所以另有 is_valid 供边界检查。

**[L182–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L182-L222)**　IDENTITY 把 B 设为零。y_mask 取源位，正方向需要在 M 上叠加位移，z_mask 取被改写的位，负方向才在 M 上叠加距离。

**[L223–259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L223-L259)**　apply 对 B=0 原样返回，否则只移动源位再做异或。is_involution 核对源域与移动后位域没有交集。源不变才保证第二次能撤销第一次。

**[L260–303](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L260-L303)**　max_alignment 给 2ᴹ 个输入单位。恒等映射的 M 为占位，不应据此限制可用宽度。cuda_device_absolute_source_bit 把相对距离换成源起始位，目标接口表示不了反向位移时返回 None。

**[L304–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L304-L350)**　Display 还原 S 三元参数。测试对正、负各取具体偏移，例如 8 变 9，相反方向 1 也变 9。上界、重叠、最小有符号移位分别有判定。

**[L351–383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L351-L383)**　非法构造按预期 panic。恒等映射遍历 256 个位置，两次恢复遍历 1024 个偏移，再查 512 项的完整窗口是否仍是一一映射。

**[L384–422](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L384-L422)**　2048 个偏移都要保留低四位。再独立校验源与目标掩码、保护的长度和绝对位号。负方向在自身计算里可用，却不能被另一接口表示。

</details>

<details>
<summary>按函数名查定义（19 项）</summary>

## 直接查定义

[`Swizzle::new` L123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L123-L133) · [`Swizzle::try_new` L141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L141-L151) · [`Swizzle::parameters_are_valid` L158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L158-L170) · [`Swizzle::is_valid` L178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L178-L180) · [`Swizzle::y_mask` L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L198-L207) · [`Swizzle::z_mask` L215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L215-L221) · [`Swizzle::apply` L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L230-L242) · [`Swizzle::is_involution` L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L250-L258) · [`Swizzle::max_alignment` L274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L274-L277) · [`Swizzle::cuda_device_absolute_source_bit` L296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L296-L301) · [`fmt::Display for Swizzle::fmt` L305](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L305-L311) · [`tests::hand_checked_values` L321](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L321-L335) · [`tests::validity_matches_cutegen_boundaries` L339](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L339-L349) · [`tests::unchecked_construction_fails_loudly` L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L354-L356) · [`tests::identity_is_identity` L360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L360-L364) · [`tests::involution_on_disjoint_fields` L368](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L368-L382) · [`tests::base_bits_pass_through` L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L386-L395) · [`tests::masks_and_alignment_match_the_bit_fields` L399](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L399-L404) · [`tests::cuda_device_conversion_is_explicit_and_positive_only` L408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L408-L421)

</details>
