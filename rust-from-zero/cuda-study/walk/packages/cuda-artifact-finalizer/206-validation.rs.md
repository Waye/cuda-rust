# cuda-artifact-finalizer · cubin 验证到底保证了什么

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs) · 305 行 · 12 段 · 11 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

只看 ELF 魔数会放过截断镜像。检查头部、表和区间后，还要单独确认目标内核存在。　[L1–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L1-L30)

<details>
<summary>逐段核对原文（12 段）</summary>

这里是文件结构检查。把返回 true 解释为有指定入口、能在当前 GPU 上装载或运算正确，都会超出它的范围。对读 [入口核对](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L24-L56) 与[保留引用的对照](../../link-lab.md)。

## 按源码顺序

**[L1–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L1-L30)**　定义 64 字节 ELF 头、56 字节程序表项、64 字节节表项。is_valid_cubin 的第一关核对长度、魔数、位数、小端、标识版本、可执行类型、CUDA 机器号 190、版本组合与头长度。

**[L31–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L31-L55)**　独立取程序表和节表的偏移、项宽和项数，另读节名索引。每次读取都能提前失败。程序项数为最大 u16 或两表都空时拒绝。

**[L56–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L56-L71)**　有程序表时要求固定项宽，完整表必须在头之后且落在文件内。无程序表时要求偏移零，项宽允许为零或标准宽度。

**[L72–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L72-L98)**　节表另有名称索引约束。不存在时索引必须为零，有节表时非零索引必须落在项数范围内。两张表只要声明存在却未通过边界计算就拒绝。

**[L99–126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L99-L126)**　对每个程序段都检查文件范围。类型 1 的加载段还要求文件字节数不超过内存容量，且非空才能作为存在实际内容的依据。

**[L127–152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L127-L152)**　节类型 8 表示无文件数据，不要求相应物理区间。除去索引 0、空类型和无文件数据的节，还要有非零文件长度才能让内容标志成立。任一有效加载段或这样的节就足够。

**[L153–167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L153-L167)**　has_supported_cuda_elf_version 保留通用 e_version 为 1 的情况。另容许 ABI 7 搭配 120 到 129，处理部分 CUDA 12 产物。不能从工具包版本号单独推出实际 ELF 头值。

**[L168–190](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L168-L190)**　table_bounds 先防止表覆盖主头，再检查项宽乘个数、偏移加长度、文件上界与主机地址转换。file_range_is_valid 检查文件区间末端，未要求区间彼此不重叠。

**[L191–208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L191-L208)**　read_u16、read_u32、read_u64 都以切片取定长字节，再按小端构造整数，不把任意字节地址强转成要求对齐的头指针。

**[L209–236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L209-L236)**　minimal_cubin 写节表路线，第二个节只放 CUDA 四个字节。这个正例能反证“通过结构检查必然有可执行指令”。

**[L237–260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L237-L260)**　program_only_cubin 改走独立的程序表路径，长度仍为四，内存大小作为测试变量。没有节表也可以满足此层的完整性要求。

**[L261–305](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L261-L305)**　对照末尾少一字节、只留空节、内存正好四字节或少一字节、仅魔数等边界。最后枚举多个 ABI 与 e_version，验证 CUDA 12 的兼容分支不会接受相邻版本或其他 ABI 的同一数字。

</details>

<details>
<summary>按函数名查定义（11 项）</summary>

## 直接查定义

[`is_valid_cubin` L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L17-L151) · [`has_supported_cuda_elf_version` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L153-L166) · [`table_bounds` L168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L168-L183) · [`file_range_is_valid` L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L185-L189) · [`read_u16` L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L191-L195) · [`read_u32` L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L197-L201) · [`read_u64` L203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L203-L207) · [`tests::minimal_cubin` L213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L213-L235) · [`tests::program_only_cubin` L237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L237-L259) · [`tests::validates_complete_cuda_elf_and_rejects_truncation` L262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L262-L273) · [`tests::accepts_cuda_12_runtime_jit_link_versions_without_weakening_other_abis` L276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L276-L304)

</details>
