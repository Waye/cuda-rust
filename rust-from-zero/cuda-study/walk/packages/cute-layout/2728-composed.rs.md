# cute-layout · 为什么先加固定偏移，再做地址重排

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs) · 594 行 · 16 段 · 30 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

固定偏移会改变参与位重排的高低位。先加偏移再做 swizzle，与重排完再平移可能得到不同地址。　[L278–302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L278-L302)

<details>
<summary>逐段核对原文（16 段）</summary>

应用顺序是 outer 坐标映射，加入固定偏移，最后 inner 重新排列位。它们都在相对偏移空间完成。实际分配地址最后才加，换一块显存不应改变局部布局。

## 按源码顺序

**[L1–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L1-L39)**　2×4 的行主序布局先得到 0 到 7。组合对象把固定偏移和 Swizzle 一起携带，让验证与实际使用都能看到整份映射。

**[L40–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L40-L66)**　S<1,0,2> 用位 2 改变位 0。第一行不变，第二行 4、5、6、7 变为 5、4、7、6。若早早把绝对基址加入，重排的就可能是分配地址的位。

**[L67–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L67-L83)**　一个 f32 的元素偏移 3 是字节偏移 12。相同的位序号在两种单位里的含义不同，固定偏移、步长、输入和结果必须同单位。

**[L84–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L84-L120)**　OffsetUnit 在 Elements 与 Bytes 间区分，Display 也明确写出单位。ComposedLayoutError 分成非法重排、元素字节数不可编码和算术溢出。

**[L121–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L121-L158)**　Display 为三种成因各给错误信息。ComposedLayout 私有字段持有 inner、offset、outer 和 unit，刻意不保存设备指针。

**[L159–202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L159-L202)**　`new` 重新验证位域是否合法，包括绕过构造函数直接提供字段的输入。from_layout 给普通布局加恒等重排和零偏移，让它通过相同接口参与后面的验证。

**[L203–256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L203-L256)**　inner、offset 和 outer 读字段，get_swizzle_portion 与 get_nonswizzle_portion 用 DSL 的术语给出相同两部分。unit 确认解释尺度。size 只看坐标数，重排不改变逻辑大小。

**[L257–277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L257-L277)**　call 与 checked_call 都令额外偏移为零。后者沿有检查的路径，对坐标不合法和加法溢出返回 None，适合处理编译器读进的布局。

**[L278–302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L278-L302)**　`call_with_outer_delta` 先把元素内的额外位移加到外层结果，再做重排。checked 版本对两次加法分别检查。若直接对重排后首字节加值，就在验证前假定了本应证明的连续性。

**[L303–334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L303-L334)**　元素大小为 2ᵏ 字节，改用字节时两个位域同时左移 k。因此只需把 M 增加 k，保持 B、S 不变。形状原样，所有嵌套步长与固定位移都乘字节宽度。

**[L335–365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L335-L365)**　`to_byte_offsets` 已是 Bytes 时直接克隆。Elements 才校验正二次幂、位域窗口以及乘法。用四字节元素解释时，元素版 S<2,2,3> 对应字节版 S<2,4,3>。

**[L366–401](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L366-L401)**　`max_alignment` 以外层布局、固定位移和重排保留宽度的公因数作保守估计。零位重排不加限制。这个量没有核实真实分配地址，具体一段也可能比通用估计更整齐。

**[L402–441](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L402-L441)**　Display 输出组合顺序与单位。checked_scale_tuple 按树遍历并汇总 Option。gcd 使用绝对量做辗转相除。唯一无法转回正 i64 的边界保守地返回 1。

**[L442–490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L442-L490)**　文本与顺序测试核对每一个坐标。再把 4×4 带固定偏移的布局从元素变为字节，逐点核对结果为原来的四倍，连同新 M、步长与偏移一起比较。

**[L491–541](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L491-L541)**　检查各别名访问器与恒等重排。三个字节无法直接移位换算，过高位域左移后会越界。手构非法位域也必须在组合时被拦下。

**[L542–594](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L542-L594)**　静态偏移加坐标超过 i64 产生 None。三种最弱条件分别限制结果为 16、8、4。最后恒等重排下的两个例子保留 32 和 128，说明占位的 M 并不形成额外限制。

</details>

<details>
<summary>按函数名查定义（30 项）</summary>

## 直接查定义

[`fmt::Display for OffsetUnit::fmt` L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L100-L105) · [`fmt::Display for ComposedLayoutError::fmt` L122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L122-L135) · [`ComposedLayout::new` L169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L169-L184) · [`ComposedLayout::from_layout` L194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L194-L201) · [`ComposedLayout::inner` L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L208-L210) · [`ComposedLayout::offset` L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L214-L216) · [`ComposedLayout::outer` L220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L220-L222) · [`ComposedLayout::get_swizzle_portion` L231](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L231-L233) · [`ComposedLayout::get_nonswizzle_portion` L241](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L241-L243) · [`ComposedLayout::unit` L246](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L246-L248) · [`ComposedLayout::size` L253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L253-L255) · [`ComposedLayout::call` L264](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L264-L266) · [`ComposedLayout::checked_call` L274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L274-L276) · [`ComposedLayout::call_with_outer_delta` L287](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L287-L290) · [`ComposedLayout::checked_call_with_outer_delta` L295](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L295-L301) · [`ComposedLayout::to_byte_offsets` L335](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L335-L364) · [`ComposedLayout::max_alignment` L391](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L391-L399) · [`fmt::Display for ComposedLayout::fmt` L403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L403-L409) · [`checked_scale_tuple` L413](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L413-L422) · [`gcd` L425](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L425-L432) · [`unsigned_to_i64` L435](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L435-L440) · [`tests::l` L449](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L449-L451) · [`tests::call_uses_cutegen_composition_order` L455](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L455-L467) · [`tests::byte_conversion_preserves_the_physical_mapping` L471](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L471-L489) · [`tests::portion_accessors_split_the_swizzle_from_the_outer_layout` L493](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L493-L506) · [`tests::byte_conversion_rejects_unrepresentable_sizes` L510](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L510-L523) · [`tests::construction_revalidates_deserialized_swizzles` L527](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L527-L540) · [`tests::checked_call_rejects_offset_overflow` L544](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L544-L548) · [`tests::max_alignment_combines_every_part` L552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L552-L579) · [`tests::zero_bit_swizzle_adds_no_alignment_cap` L583](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L583-L593)

</details>
