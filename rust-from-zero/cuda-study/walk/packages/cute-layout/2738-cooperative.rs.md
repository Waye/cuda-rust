# cute-layout · 一次全局到共享复制要证明哪些事

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs) · 490 行 · 18 段 · 8 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

复制计划证明两端的字节布局与线程分工匹配。真实地址和尾块边界要等运行时拿到指针与尺寸才能检查。　[L480–490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L480-L490)

<details>
<summary>逐段核对原文（18 段）</summary>

读这个文件时把三个集合分开。线程与局部序号组成任务集，TV 把任务分配给逻辑格子，两套布局分别把格子映到源和目标字节。每一层都有独立的失败条件。把地址计算留到最后，前面才能先排除错误分工。

## 按源码顺序

**[L1–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L1-L45)**　导入来自代数、验证、组合布局三组接口。`CooperativeCopyPlan` 同时保存 tiler、TV、两份字节布局和尺寸。minimum_smem_capacity 按元素计，固定偏移和地址空洞都要占容量。

**[L46–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L46-L64)**　CooperativePlanError 在此把低层错误转成带角色的文本。Display 透传说明，plan_error 统一构造。好处是知道哪一张图失败，代价是上层不能直接按原错误变体匹配。

**[L65–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L65-L78)**　checked_plan_layout_size 把有限枚举的代价写进接口。先求受检大小，再拒绝超过静态验证上限的规模。

**[L79–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L79-L104)**　validate_plan_layout_arithmetic 先逐叶读原始 stride。长度为 1 的轴只计算 0 × stride，光枚举最终地址看不到隐藏的大步长，它还可能在后续代数运算中相乘。

**[L105–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L105-L123)**　再枚举每个扁平坐标，检查算术溢出与幅值限制。绝对值采用 unsigned_abs，包含最小有符号数这个边界。

**[L124–162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L124-L162)**　validate_canonical_row_major_tile_layout 先把 cell 解成 row = cell % rows 与 col = cell / rows，再按 row × columns + col 逐点核实。2×3 示例中的 cell 1 对应偏移 3。逻辑枚举顺序和内存顺序分属两层。

**[L163–205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L163-L205)**　validate_source_atom_rows 按一组能装多少个元素步进。把每个 TV 结果对行数取余，第一项确定本组所属行，其余必须相同。即使两行在当前稠密块中恰好首尾相接，真实源矩阵仍可能有 padding。

**[L206–237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L206-L237)**　validate_physical_smem_map 枚举每个线程、值和元素内字节。用 checked_call_with_outer_delta 把字节增量放在 swizzle 前面，覆盖重排破坏元素连续性的情况。

**[L238–257](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L238-L257)**　负位置、偏移超过上限、同字节两个写者都会失败。BTreeMap 保存首次归属三元组，遇到冲突同时报告双方。存储开销随触达的字节数增长。

**[L258–270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L258-L270)**　从最高字节加一得到所需范围，向上取整到元素数。若触达 8 到 31 号字节，f32 需要容量 8，即使真正写了 6 个元素。

**[L271–314](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L271-L314)**　两线程样例把输入契约串起来。线程布局负责行，值布局负责列。TV 让线程 0 取格子 0、2，行主序映射恰好得到元素偏移 0、1，形成连续 8 B。

**[L315–343](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L315-L343)**　`validate_cooperative_copy_plan` 先验指令宽度和元素的正二次幂、整除条件。调用者仍负责真实容量、地址、行距和线程参与，编译能够证明的范围止于所给承诺。

**[L344–380](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L344-L380)**　检查各布局大小、任务总数等于格子数、总字节预算、组合偏移幅值，再依次检查四个输入布局。进入代数前先控制可枚举规模。

**[L381–393](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L381-L393)**　验证紧凑线程号和块线程上限，调用 [make_layout_tv](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L70-L79) 推导分工，再验证结果。代数运算能算出布局不自动保证每个格子恰好有人。

**[L394–423](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L394-L423)**　分别求 tile 两轴尺寸，和 TV 推导的 tiler 逐轴比较。要求二维且行主序，显式再查覆盖。共享布局在此只查总元素数，允许不同的物理组织。

**[L424–453](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L424-L453)**　以一线程负责一个 atom 验证分组可整除，接着排除跨源行的组。把源元素布局转成字节，查 [每个事务的对齐与连续](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L261-L345)。

**[L454–479](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L454-L479)**　共享布局含可选 swizzle，同样转换并独立逐字节验证。最后通过所有写者的全局唯一性检查得到最低容量。单个事务合法仍不能排除跨线程写重叠。

**[L480–490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L480-L490)**　返回已核实的双边字节图与任务尺寸。计划没有实际指针或运行时边界。边缘读多少另看 [源端谓词模型](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L261-L333)。

</details>

<details>
<summary>按函数名查定义（8 项）</summary>

## 直接查定义

[`fmt::Display for CooperativePlanError::fmt` L53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L53-L55) · [`plan_error` L61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L61-L63) · [`checked_plan_layout_size` L66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L66-L77) · [`validate_plan_layout_arithmetic` L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L92-L122) · [`validate_canonical_row_major_tile_layout` L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L137-L161) · [`validate_source_atom_rows` L164](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L164-L204) · [`validate_physical_smem_map` L216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L216-L269) · [`validate_cooperative_copy_plan` L320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L320-L490)

</details>
