# cutile-compiler · 把可能的张量归入有限的特化类别

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/specialization.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs) · 191 行 · 9 段 · 9 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

地址和步幅会被归入有限的整除类别，便于复用编译结果。比较两个提示前先弄清单位是字节还是元素。　[L1–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L1-L36)

<details>
<summary>逐段核对原文（9 段）</summary>

手算例子足以预测实测的一部分。0x1000 加 0、4、8、12、16 字节，提示依次为 16、4、8、4、16。它只概括代码可用的整除条件。地址指向什么、写入是否独占、各轴有多长，还要靠实际传参和验证。

## 按源码顺序

**[L1–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L1-L36)**　`DivHint` 同时保留可用除数与上限。默认只保证能被 1 整除，上限为 16。值本身没有单位，调用处要知道是在谈字节还是元素。

**[L37–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L37-L68)**　`from_value` 取二次幂除数再封顶。from_ptr 对完整 u64 统计低位连续的零，最多取 4 位，再把 1 左移。这样不会把低 32 位为 0x80000000 的地址解释成负数。

**[L69–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L69-L78)**　`with_max` 再对已有的除数取 min。它既不会恢复之前丢掉的高位信息，也没在这里检查 max 必为正的二次幂。不能据此假设任意数字都能当安全的新整除条件。

**[L79–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L79-L106)**　`SpecializationBits` 按轴存 shape_div、stride_div 和 stride_one，按整个张量存基址和元素是否错开的判断。指针用字节，形状步长按元素，最后一轴步长为 1 的 f32 与 f16 都记作 1。

**[L107–129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L107-L129)**　一般整数可用最低置位取因子，零直接给上限。对 i32::MIN 先用可表示的正 2³⁰ 再截到 16。`max_pow2_divisor` 统一封顶，防止极端负值流入后续判断。

**[L130–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L130-L150)**　整数包含有无符号的 8 到 64 位，浮点组含 f16、bf16、f32、f64，另列 bool。is_integer_scalar 与 is_scalar 要区分是否可带整数整除提示和是否可当标量。

**[L151–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L151-L171)**　`compute_spec` 遍历形状，按同一轴取步长。调用者要给相容的向量。_dtype_bytes 不参与计算，指针必须事先算好字节偏移。普通 view 若重复乘元素宽度会产生假对齐。

**[L172–188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L172-L188)**　按步长排序后，正步长且后一轴步长不小于前一轴步长乘长度，才保留 disjoint。它是保守判据。例如形状 [2,2]、步长 [2,3] 的四个偏移 0、2、3、5 不重复，却不满足 3 ≥ 4。乘积在此处直接用 i32，极大布局还需注意表示范围。

**[L189–191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L189-L191)**　测试独立放在 [相同指针、两种字宽](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L107-L194) 等用例。把数值、单位和缓存相等性分开断言，能更早定位错误。

</details>

<details>
<summary>按函数名查定义（9 项）</summary>

## 直接查定义

[`Default for DivHint::default` L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L29-L34) · [`DivHint::from_value` L42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L42-L48) · [`DivHint::from_ptr` L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L62-L67) · [`DivHint::with_max` L71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L71-L76) · [`max_pow2_divisor_unclamped` L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L110-L122) · [`max_pow2_divisor` L126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L126-L128) · [`is_integer_scalar` L140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L140-L142) · [`is_scalar` L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L145-L149) · [`compute_spec` L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L152-L187)

</details>
