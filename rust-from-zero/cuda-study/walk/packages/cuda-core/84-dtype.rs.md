# cuda-core · 元素类型的位模式承诺与运行时编号

[逐段目录](../../README.md) · [`cuda-core/src/dtype.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs) · 493 行 · 10 段 · 22 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

能装进一个字节不代表任意字节都能当作这种 Rust 值。检查重解释时，先确认目标类型允许哪些位模式。　[L129–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L129-L150)

<details>
<summary>逐段核对原文（10 段）</summary>

`DType` 有两张面孔：编译期是 Rust 类型上的不安全 trait，运行时是 `DTypeId` 枚举。把 FP8、FP4、TF32 这些存储类型接到 `Tensor` 上时，几乎每段注释都在回答同一个问题——哪些位模式算合法值，因此什么时候可以把字节直接当作 `T` 读。

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L1-L16)**　模块文档先给出角色分工：`DType` 标记可作 `Tensor<T>` 元素和标量 kernel 参数的类型，`DTypeId` 是对应的运行时标识。导入 `half::{bf16, f16}` 与 `Debug, Display`。

**[L17–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L17-L55)**　五个透明包装：`tf32(pub u32)`（19 位格式，FP32 范围、FP16 精度，Ampere+ 矩阵乘用）、`f8e4m3fn(pub u8)`（4 位指数 3 位尾数、无无穷，Hopper+）、`f8e5m2(pub u8)`（5 位指数 2 位尾数）、`f8e8m0fnu(pub u8)`（无符号的 8 位指数、仅有限值，作 NVFP4 等缩放块的 scale 类型）、`f8e5m3fnu(pub u8)`（Tile IR 13.4 引入的 scale 格式，算术支持取决于目标）。全是 `#[repr(transparent)]`、`Copy + Clone + Debug + PartialEq + Default`，自身不做算术。

**[L56–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L56-L128)**　`f4e2m1fn(pub u8)` 是 2 位指数 1 位尾数的**逻辑**亚字节 Tile IR 类型：文档说主机张量应存打包形式 `f4e2m1fnx2`，kernel 里再解包后做 FP4 MMA。`f4e2m1fnx2(u8)` 的字段私有，低半字节是第一个逻辑值、高半字节是第二个；五个方法：`from_bits(u8)` 原样保留（任何字节都是合法打包存储，**不校验**是否量化正确，所以是安全函数），`from_nibbles(low, high)` 各自 `& 0x0F` 后 `(low) | (high << 4)`，`low()` / `high()` 拆回 `f4e2m1fn`，`to_bits()` 取字节。`i4(pub u8)` 只是 4 位无符号整数的 Tile IR 元素标记，注释特别澄清它不是 NVFP4、在本 crate 也不是主机可按字节寻址的张量元素（打包主机存储用字节）。

**[L129–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L129-L150)**　一段关键的安全论证：这些包装的底层 `u8` / `u32` 每种位模式都是合法值，字段公开或经安全 `from_bits` 可达，没有保留值，所以在 bytemuck 意义上就是 plain old data，可让字节存储在 `cast_elem`、`cast_chunks`、`Tensor::reinterpret` 这些以 `AnyBitPattern` 为界的接口下被重新解释（引用 #1506）。`bool` 虽是 `DType` 却**故意没有**这个 impl：只有 0/1 合法，`bool` 缓冲区只能来自按 `bool` 写过的内存。`impl_pod_newtype!` 宏为 `tf32, f8e4m3fn, f8e5m2, f8e8m0fnu, f8e5m3fnu, f4e2m1fn, f4e2m1fnx2, i4` 逐个 `unsafe impl Zeroable` 与 `Pod`（`i4` 也在内）。

**[L151–215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L151-L215)**　`DTypeId` 枚举的 19 个变体：`Bool, U8, U16, U32, U64, I8, I16, I32, I64, F16, BF16, F32, TF32, F64, F8E4M3FN, F8E5M2, F8E8M0FNU, F8E5M3FNU, F4E2M1FNX2`（没有 `I4`，也没有单个 `F4E2M1FN`：运行时只认打包形式）。`as_str` 把每个变体写成内核泛型能对上的类型名（`"f8e4m3fn"`、`"f4e2m1fnx2"` …）；`size_in_bytes` 按字节宽分组：1 字节组含 `Bool` / `U8` / `I8` / 四种 8 位浮点 / `F4E2M1FNX2`（打包后是一个字节），2、4、8 字节组为常规整数和浮点，`TF32` 占 4 字节。

**[L216–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L216-L242)**　`Display for DTypeId` 直接写 `as_str()`。接着是不安全 trait `DType: Send + Sync + Copy + Debug + 'static`，带关联常量 `DTYPE: DTypeId` 与 `zero()` / `one()`。安全文档要读懂：实现者承诺**设备能为 `Self::DTYPE` 产出的每个字节序列都是合法的 `Self`**；主机侧把设备内存原样读回为 `Self`（`to_host_vec`、借用张量的元素）时不会校验，因此一个非法位模式在读取瞬间就是 UB。整数与浮点天然满足；`bool` 的承诺依赖 DSL 编译出的 kernel 只写 0/1，且从外部借来当 `Tensor<bool>` 的内存也必须同样保证。

**[L243–284](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L243-L284)**　`impl_dtype!` 宏把 `(type => variant, zero, one)` 展开成 `unsafe impl DType`，列出关联常量并生成两个函数。调用列表：`bool`（尽管没有 Pod）、`u8…u64`、`i8…i64`、`f16` / `bf16`（`ZERO` / `ONE`）、`f32` / `f64`、`tf32`（0 与 `0x3F800000`，即 f32 位的 1.0），FP8 各自用编码的 1.0：`f8e4m3fn(0x38)`、`f8e5m2(0x3C)`、`f8e8m0fnu(0x7F)`、`f8e5m3fnu(0x78)`，`f4e2m1fnx2` 的零是 `from_bits(0)`、一是 `from_nibbles(0x2, 0x2)`。前面的注释再强调：除 `bool` 外每种位模式都合法（NaN 载荷、非规范编码也是值）。

**[L285–360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L285-L360)**　测试批一：`dtype_enum_as_str` 覆盖各变体的字符串（没有列出 `F8E5M3FNU`，但 trait 实现里有该变体）；`dtype_enum_size_in_bytes` 断言 1/2/4/8 字节的分组；`dtype_enum_display` 与 `dtype_enum_equality` 验证 `Display` 与派生比较；`dtype_trait_associated_constants` 对 `bool`、各整数、`f16`、`bf16`、`f32`、`f64`、`f8e8m0fnu`、`f4e2m1fnx2` 检查 `<T as DType>::DTYPE`。

**[L361–433](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L361-L433)**　测试批二针对两处一致性：`dtype_as_str_matches_type_name` 断言 `f32/i32/u64` 的 `DTYPE.as_str()` 与 Rust 类型名相同，注释说这对 kernel 编译的泛型参数传递很重要；`dtype_size_matches_std_mem_size` 对 `bool`、整数、`f16/bf16/f32/f64`、`f8e8m0fnu`、`f4e2m1fnx2` 逐一对 `std::mem::size_of::<T>()`。

**[L434–493](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L434-L493)**　测试批三：`dtype_zero_one` 验证 `bool` 的 `false/true`、各数值类型的零与一、`f8e8m0fnu(0x7F)`、`f4e2m1fnx2::from_nibbles(0x2, 0x2)`。`packed_f4_pair_nibble_order_is_low_then_high`：`from_nibbles(0x3, 0xC)` 得 `0xC3`，`low()==0x3`、`high()==0xC`；`packed_f4_pair_from_bits_preserves_raw_byte`：`0xAB` 原样，低半字节 `0x0B`、高半字节 `0x0A`，证明半字节顺序。最后 `_assert_dtype_bounds<T: DType>()` 只是泛型约束的编译期检查，`dtype_satisfies_bounds` 用它点名一批实现类型。

</details>

<details>
<summary>按函数名查定义（22 项）</summary>

## 直接查定义

[`f4e2m1fnx2::from_bits` L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L90-L92) · [`f4e2m1fnx2::from_nibbles` L99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L99-L101) · [`f4e2m1fnx2::low` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L104-L106) · [`f4e2m1fnx2::high` L109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L109-L111) · [`f4e2m1fnx2::to_bits` L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L114-L116) · [`DTypeId::as_str` L177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L177-L199) · [`DTypeId::size_in_bytes` L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L202-L214) · [`Display for DTypeId::fmt` L218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L218-L220) · [`DType::zero` L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L239-L239) · [`DType::one` L241](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L241-L241) · [`tests::dtype_enum_as_str` L290](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L290-L309) · [`tests::dtype_enum_size_in_bytes` L312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L312-L329) · [`tests::dtype_enum_display` L332](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L332-L335) · [`tests::dtype_enum_equality` L338](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L338-L341) · [`tests::dtype_trait_associated_constants` L344](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L344-L360) · [`tests::dtype_as_str_matches_type_name` L363](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L363-L369) · [`tests::dtype_size_matches_std_mem_size` L372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L372-L433) · [`tests::dtype_zero_one` L436](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L436-L455) · [`tests::packed_f4_pair_nibble_order_is_low_then_high` L458](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L458-L463) · [`tests::packed_f4_pair_from_bits_preserves_raw_byte` L466](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L466-L471) · [`tests::_assert_dtype_bounds` L474](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L474-L474) · [`tests::dtype_satisfies_bounds` L476](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/dtype.rs#L476-L492)

</details>
