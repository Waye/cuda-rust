# cute-layout · 从覆盖所有格子到每个字节都能搬

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs) · 366 行 · 12 段 · 8 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

检查线程和值的分工时，先看每个位置是否恰好出现一次。访问次序可以变化，漏项或重复都不行。　[L1–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L1-L25)

<details>
<summary>逐段核对原文（12 段）</summary>

沿四层约束读。线程编号要紧凑，格子分配要恰好一次，人数和值数要能分成完整的指令组，每个组在真实布局上还要连续且对齐。前面三层都过了，仍可能败在最后一层。

## 按源码顺序

**[L1–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L1-L25)**　紧凑指恰好产生 0 到 n−1，每个一次。布局 (2,2):(2,1) 会枚举成 0、2、1、3，顺序不同不影响合格。

**[L26–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L26-L56)**　`validate_compact_thread_layout` 先查元素数可表示且可枚举。遍历每个扁平坐标，从布局求编号。越界报告具体位置，重复则连同第一次的坐标一起报出。

**[L57–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L57-L90)**　TV 是把线程号和线程内的局部序号映到一个格子。validate_tv_exact_coverage 首先要求组数、每线程项数和块大小为正，TV 须恰有两个顶层模式。

**[L91–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L91-L121)**　两个模式各自都要大小匹配。即使 2×8 和 4×4 的总项数都为 16，二者承诺的每线程工作量不同。乘积还要通过 checked_mul，和整个逻辑块相等。

**[L122–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L122-L153)**　为每个格子设置空的 owner 槽，按线程和值枚举。越界和重复直接返回首个反例，最后再查是否尚有空槽。已证明等势且为单射时，自然也没有空洞。

**[L154–182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L154-L182)**　`validate_tv_layout` 接收源线程布局、源值布局、块形状与推导出的 TV。检查线程号，再受检累乘 tiler 各轴，交给前一层。只验证布局，不涉及指令宽度。

**[L183–224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L183-L224)**　`validate_atom_compatibility` 把线程与值看成两个独立分组轴。先查四个量为正，再分别看能否整除。250 个线程分成 8 人小组会失败，即使每个人都能正好分完自己的值。

**[L225–260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L225-L260)**　每个线程一次搬 16 字节，要求真实序列为对齐的 P、P+1 直到 P+15。只知道布局能覆盖所有格子不够。这里讨论的是单线程负责一个 atom 的情形。

**[L261–298](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L261-L298)**　`validate_per_thread_atom_contiguity` 先检查指令和元素宽度，要求传入字节布局，并使用 outer 的格子数验证完整覆盖。值数按指令宽度分组，实际保证的基址对齐必须为 atom 宽度的整数倍。

**[L299–315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L299-L315)**　逐线程、逐组找到第一个格子，经过内存布局得到实际起点。起点不对齐时先返回 AtomStartMisaligned，后续即使还有交错也不会先报它。

**[L316–345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L316-L345)**　对每个字节，把组内编号拆成第几个元素和该元素内的偏移。先取逻辑格子，再用 [重排前加入字节偏移](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L292-L301)。和从组起点顺数的预期值比较，遇到第一处不连续就给出线程、值、字节和两个位置。

**[L346–366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L346-L366)**　tv_coord 构造二元坐标。positive_count 排除零负输入。host_count 再限制枚举规模并安全转 usize，避免主机验证为错误的形状分配无界空间。

</details>

<details>
<summary>按函数名查定义（8 项）</summary>

## 直接查定义

[`validate_compact_thread_layout` L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L26-L55) · [`validate_tv_exact_coverage` L75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L75-L152) · [`validate_tv_layout` L161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L161-L181) · [`validate_atom_compatibility` L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L197-L223) · [`validate_per_thread_atom_contiguity` L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L261-L344) · [`tv_coord` L347](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L347-L349) · [`positive_count` L352](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L352-L358) · [`host_count` L361](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L361-L366)

</details>
