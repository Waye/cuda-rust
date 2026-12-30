# cute-layout · 组合、补集和逆各保留什么

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs) · 505 行 · 19 段 · 10 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

布局组合先算内层坐标，再让外层解释这个位置。只有简单的单轴情况才能直接把步幅相乘。　[L161–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L161-L176)

<details>
<summary>逐段核对原文（19 段）</summary>

同一个数据布局能有多种表示。判断一次改写是否等价，先约定比较的是坐标结构、偏移序列，还是可触达的位置集合。三者强度不同。重点看能否把一条按线程寻址的计算链写得更简单且保留关心的性质。

## 按源码顺序

**[L1–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L1-L30)**　flatten 按同一顺序拉平 shape 与 stride，再由 [layout_from_flat](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mod.rs#L131-L146) 复原最简单的层次。丢掉括号，保留叶子及扁平坐标的偏移。

**[L31–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L31-L59)**　合并有两个依据。长度 1 的轴唯一可用的坐标为 0。若第二个轴走一步，恰好等于第一轴走完整个长度，就可以把二者连成一次等步幅遍历。

**[L60–89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L60-L89)**　coalesce 跳过单点轴，遇到 d₁ = s₀d₀ 就把长度相乘。8:3 也能是合并结果，连续的逻辑编号依旧每次跳 3 个位置。判断向量可搬运要继续看实际字节。

**[L90–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L90-L102)**　filter 先将步长 0 的广播轴压成一个点再合并。补集只需知道已占用哪些偏移，同一位置被访问几次在这里不重要。

**[L103–129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L103-L129)**　composition(a,b) 将 b 的输出当成 a 的输入。例中 b 每次跨两格，a 每格再走两步，得到 4:4。多层寻址可以在发射前先组合。

**[L130–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L130-L160)**　右操作数为 tuple 时，对各层递归，重组时保留右侧的分组。叶子交给 compose_int，非同形的叶子与分支返回错误。两个元组在此通过 zip 配对，调用前需保证结构合法。

**[L161–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L161-L176)**　compose_int 对广播直接返回零步长。简化后的左侧只有一个轴时步幅相乘就够了。多个轴时要处理类似进位的问题。

**[L177–205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L177-L205)**　遍历左侧除末轴外的每一位。大步长要落在位边界上，小步长不整除轴长时仍可在轴内走完一个短序列，一旦越过边界就拒绝。可用 [4:4 与 2:4](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/mapping.rs#L121-L142) 比较。

**[L206–224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L206-L224)**　跳过大小为 1 的段，其他段要求整分余下长度，写入当前步幅与左侧步幅的乘积，再传递未消费的长度与下一位的步幅。

**[L225–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L225-L242)**　末轴吸收剩余部分，最后再合并。ceil_div 使用普通加法和除法，依赖正除数与可表示的中间值。受外部输入影响时先看 [幅值限制](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L79-L122)。

**[L243–270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L243-L270)**　complement 构造的是可加在原偏移上的另一个选择。4:2 到达偶数，加上 2:1 的 0 或 1 后覆盖 0 到 7。所求目标端点可以和原布局 cosize 不同。

**[L271–298](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L271-L298)**　广播或单点不提供变化，直接补整个区间。其他情况按步长排序，依次补相邻层之间的倍率。需要每层步长被已覆盖范围整除，否则无法用这种布局表达。

**[L299–317](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L299-L317)**　末层先补剩余空隙，再按目标上界向上取整决定重复次数。用 4 格去覆盖 6 格会描述到第 8 格，最后两个位置需由边界逻辑处理。

**[L318–365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L318-L365)**　right_inverse 的关键用途是倒转所有权查询。2 个线程各 3 个值，以 thread + 2 × value 编号，前向图对六个格子给出 0、2、4、1、3、5。

**[L366–401](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L366-L401)**　反查得到 0、3、1、4、2、5。保证式是 a(r(x)) = x，x 只取 r 所覆盖的范围。洞和多对一都可能让它不足以支持完整分工。

**[L402–423](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L402-L423)**　在排序前先保存原轴长度的前缀积，它们是从各位还原扁平坐标的权重。按原步幅排序，位次改变时权重仍跟随对应轴。

**[L424–441](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L424-L441)**　从期望步长 1 开始，广播跳过，遇到缺口就停止。结果可能只有 1:0。调用者不能将 Ok 等同于逆覆盖全体。

**[L442–482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L442-L482)**　left_inverse 要求 r(a(i)) = i。比如 3:2 的奇数偏移从来不会被查询，缺口可以用补集填上再求右逆。两个输入撞到同一个偏移时左逆无解，函数本身未穷举验证单射。

**[L483–505](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L483-L505)**　with_shape 用目标形状的列主序布局作为右操作数，把扁平输入拆成多个轴。只有总格数相同时才完整保留原遍历，本函数不强制这个条件。

</details>

<details>
<summary>按函数名查定义（10 项）</summary>

## 直接查定义

[`flatten` L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L27-L29) · [`coalesce` L73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L73-L88) · [`filter` L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L95-L101) · [`composition` L130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L130-L159) · [`compose_int` L162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L162-L236) · [`ceil_div` L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L239-L241) · [`complement` L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L275-L316) · [`right_inverse` L402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L402-L440) · [`left_inverse` L477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L477-L481) · [`with_shape` L503](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L503-L505)

</details>
