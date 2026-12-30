# cute-layout · 边缘线程怎样安全地搬半个向量

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs) · 475 行 · 14 段 · 9 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

16 字节复制遇到只剩 8 字节的尾块时，可以只读 8 字节，把目的端剩余部分补零。有效读取宽度与写入宽度要分别核对。　[L1–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L1-L39)

<details>
<summary>逐段核对原文（14 段）</summary>

从块内协作的反例入手。若最后一行直接提前退出，分给该线程的共享区就没人写了，还可能绕过块内同步。这里的参考模型让所有参与者走到同一个复制操作，用有效字节数表达差异。

## 按源码顺序

**[L1–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L1-L39)**　先把指令宽度固定为 16 B。整组、半组、全部越界三种情况分别读 16、8、0 B，目标仍覆盖 16 B。余下部分用零填满，零字节读也有可观察的写入。

**[L40–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L40-L59)**　同时理解 leading_dim 和 columns。前者给出相邻两行起点相差多少元素，后者规定哪些列有意义。即使分配里还有 padding，也不能把 padding 读进有效数据。

**[L60–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L60-L74)**　任何情况都需要合法的源地址操作数。模型在越界时选对齐的原点。设备端由导出器另行生成检查，这个函数本身不发射指令。

**[L75–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L75-L99)**　`GmemMatrixBounds` 把行数、列数、行距和基址对齐承诺放在一起。前三项按元素解释，最后一项按字节解释。AtomCoord 指向整组首元素。

**[L100–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L100-L139)**　`SafeSourceOffset` 区分真实元素偏移和安全备用偏移。element_offset 只投影数值，所以偏移零可能是合法首元素，也可能是备用地址。PredicatedSource 额外携带实际读取的字节数。

**[L140–188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L140-L188)**　PredicationError 将不支持的指令、元素尺寸错误、行距、基址保证、两次溢出和起点失配分开。这样可以区分需要变更布局、缩小向量还是修复调用者承诺。

**[L189–239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L189-L239)**　Display 保存失败时的实值与要求。输出元素偏移乘宽度出错和输入的行乘行距出错时使用不同消息，便于定位量纲转换。

**[L240–291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L240-L291)**　`plan_uniform_cp_async_source` 先验证宽度为 4、8 或 16，元素非零且整除事务，行距不小于列数，基址有非零且兼容的对齐。不能靠坐标越界掩盖错误配置。

**[L292–304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L292-L304)**　在地址运算前判断行列边界。即使传入两个 u64::MAX，越界时直接给出 AlignedFallback(0) 和零读取。

**[L305–322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L305-L322)**　合法坐标先 checked_mul 再 checked_add 求元素偏移，接着受检转成字节，并验证当前事务起点对齐。整个分配对齐仍然允许出现未对齐的列。

**[L323–334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L323-L334)**　取可用列数与每组元素数的最小值，再乘元素宽度。结果至多 16，转成 u32 有前面的上界支撑。返回的地址增量仍按元素计。

**[L335–371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L335-L371)**　回归用 3 行、每行 10 列、行距 12、基址对齐 16。第 1 行第 4 列偏移 16 个元素，读满。第 8 列偏移 20 个元素，只读 8 B。

**[L372–420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L372-L420)**　行内无效列和极大坐标都应走同一个备用分支。合法坐标配极大行距则分别触发元素运算溢出与字节换算溢出。

**[L421–475](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L421-L475)**　对 12 B 指令、0 B 或 3 B 元素、行距 9 各查一次诊断。最后两例把弱基址保证和合法基址加 4 B 的错误分离开。

</details>

<details>
<summary>按函数名查定义（9 项）</summary>

## 直接查定义

[`SafeSourceOffset::element_offset` L119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L119-L125) · [`fmt::Display for PredicationError::fmt` L190](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L190-L235) · [`plan_uniform_cp_async_source` L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L261-L333) · [`tests::full_atom_reads_the_whole_width` L350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L350-L358) · [`tests::partial_atom_stops_at_the_logical_row_edge` L362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L362-L370) · [`tests::zero_atom_uses_the_aligned_base_fallback` L374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L374-L390) · [`tests::valid_offset_arithmetic_is_checked` L394](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L394-L419) · [`tests::malformed_widths_and_matrix_pitch_are_loud_errors` L423](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L423-L451) · [`tests::base_and_atom_start_alignment_are_checked` L455](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L455-L474)

</details>
