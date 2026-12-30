# cuda-artifact-finalizer · 从两种编译日志取同一种资源报告

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs) · 223 行 · 9 段 · 10 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

日志里出现栈帧不代表寄存器溢出。要判断 spill，查看溢出读或写的字节数。　[L29–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L29-L35)

<details>
<summary>逐段核对原文（9 段）</summary>

源码中日志解析和产物验收分开。一个要求尽量让人看见资源压力，另一个要求不满足使用条件的产物绝不成功返回。用“报告里没有”去证明“没有溢出”会把两者混淆。

## 按源码顺序

**[L1–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L1-L28)**　同一段 ptxas 日志既可能来自进程，也可能出现在 nvJitLink 的 InfoLog。KernelResourceUsage 记录内核名、可选寄存器数和三种字节数。寄存器未知还能和零区分，后三项缺字段时都会保留初值 0。

**[L29–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L29-L35)**　has_spills 只要溢出读或写非零即成立。栈帧表示每线程需要局部空间，单有栈帧不能推出寄存器不够用。

**[L36–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L36-L56)**　parse_ptxas_resource_usage 顺序扫描。每次遇到函数名就创建或复用对应记录，之后的数字归给这位当前函数。没有名字时先忽略，因此不要求日志从第一行开始就有固定格式。

**[L57–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L57-L77)**　寄存器行还必须含 Used 并且数字能缩到 u32。四项独立取最大值，同一个内核的多份诊断不会被重复加总。各最大值也可能来自不同段落，不能当成某一个版本的完整快照。

**[L78–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L78-L99)**　kernel_name_from_line 识别编译行的一对单引号，也接受 Function properties for 后带引号或尾部分隔符的名字。两者都拒绝空串。

**[L100–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L100-L122)**　ensure_kernel 在线性向量内找旧名，没找到再追加。省去索引表并保留首次出现顺序，代价是每次查找可能扫过已有所有内核。number_before 只取特定短语之前的末一个空白分隔项。

**[L123–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L123-L160)**　两个内核分别报告零与非零溢出，核对切换当前内核后信息没有串行归错。前者用 128 个寄存器，后者用 127 个，不能凭寄存器数大小推断溢出。

**[L161–202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L161-L202)**　同名分段从 64 到 72 且出现溢出时，保留 72 和较大值。再用带引号与结尾分隔符的名字检验没有寄存器字段也能保留栈帧。

**[L203–223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L203-L223)**　只有耗时文字返回空表。最后用先换栈帧再增加读溢出的对照，把 has_spills 的判断边界钉在真正的溢出字段上。

</details>

<details>
<summary>按函数名查定义（10 项）</summary>

## 直接查定义

[`KernelResourceUsage::has_spills` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L31-L33) · [`parse_ptxas_resource_usage` L42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L42-L76) · [`kernel_name_from_line` L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L78-L98) · [`ensure_kernel` L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L100-L116) · [`number_before` L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L118-L121) · [`tests::parses_zero_and_nonzero_spills_for_multiple_kernels` L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L128-L159) · [`tests::repeated_kernel_sections_merge_conservatively` L162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L162-L182) · [`tests::quoted_function_properties_name_with_trailing_colon_is_unwrapped` L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L185-L201) · [`tests::unrelated_info_log_text_is_ignored` L204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L204-L206) · [`tests::has_spills_checks_both_directions_and_ignores_stack_frame` L209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L209-L222)

</details>
