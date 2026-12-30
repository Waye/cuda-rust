# hashmap_v3 · 重复率相同，局部排列为什么会改写结论

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs) · 672 行 · 13 段 · 13 个 Rust 函数或声明

相同的全局重复率可能产生不同的合并次数。`match_any` 只能合并同一 warp 内相遇的键，排列顺序也会影响结果。　[L513–538](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L513-L538)

<details>
<summary>逐段核对原文（13 段）</summary>

## 按源码顺序

**[L1–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L1-L49)**　分别考察互异输入插入、命中、未命中、重复输入插入。GPU 排除主机传输但插入包含每轮重置，CPU 写单线程、读 rayon。对比同一行的多个 GPU 变体时容易控制变量。

**[L50–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L50-L87)**　2²⁰ 槽、三档占用、3 次预热与 10 次测量。`random_distinct_u32_keys` 的 wrapping 递推和去重提供特定规模样本，不会产生禁用键。

**[L88–140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L88-L140)**　`mops` 以操作总数和平均毫秒数换算。`reset_table_async` 依次清空标签与载荷，`time_gpu_iters` 一对默认事件跨越整个循环，事件之间的流上工作都会计入。

**[L141–205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L141-L205)**　`bench_gpu_insert` 每轮清表再调用闭包，`bench_gpu_find` 重用已建表与输出。预热结束显式同步。时间分母是批内输入数，去重后实际发起的全局写会更少。

**[L206–258](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L206-L258)**　`bench_cpu_insert` 在计时之前申请新表，`bench_cpu_find` 用共享读并行遍历。两处 black_box 避免丢弃结果。注释称中位数，具体实现按轮求耗时均值。

**[L259–308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L259-L308)**　`main` 加载设备与模块，打印环境，预分足以放下最大装载率下两套键的池子。各装载率用不同长度前缀，命中和未命中两段在该次实验互斥。

**[L309–357](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L309-L357)**　传输在计时区间外。比较普通写与 match_any 写在完全没有重复时的代价。查询前用普通插入建一次干净的表，两套协作宽度分别配置 32 与 16 倍线程。

**[L358–449](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L358-L449)**　两组全命中和全未命中都比较单线程、tile_32、tile_16。相同 out_dev 用于收结果，计时本身不会验证其正确性。CPU 用同一键池和独立建好的 hashbrown。

**[L450–512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L450-L512)**　打印普通插入与去重的比值，分命中与未命中打印三种 GPU 相对 CPU 的比值和 tile_16 相对 tile_32 的比值。原始吞吐保留一位小数，比值也会舍入。

**[L513–538](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L513-L538)**　重复段把同键连续排放，才能让 match_any 在一个 warp 内合并它们。这里标签是全局重复率，实际能合并几次由相邻 32 个输入决定。互异键次数是先四舍五入再做整除。

**[L539–561](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L539-L561)**　补齐时反复追加首键。对 1,048,576 个输入，50%、90%、99% 三列的互异数为 524288、104858、10486，重复次数为 2、9、99，补尾分别为 0、104854、10462。后两列偏离注释里的“几十个”，热点键显著改变竞争形态。

**[L562–615](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L562-L615)**　两条路径各用相同的输入和清表过程，输出每秒处理的输入数。三列同时改变了互异键数、局部重复和尾部偏斜，不能把所有差值都归因于一条 match_any。

**[L616–672](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L616-L672)**　`print_section_header/print_row/print_ratios` 固定三列，分母非正回退到零。`print_environment_banner` 打印 Git 和设备，无法取值时给占位。输出的 PTX arch 是设备能力拼接，实际文本目标要读文件。

</details>

<details>
<summary>按函数名查定义（13 项）</summary>

## 直接查定义

[`random_distinct_u32_keys` L74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L74-L86) · [`mops` L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L93-L95) · [`reset_table_async` L99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L99-L118) · [`time_gpu_iters` L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L124-L139) · [`bench_gpu_insert` L148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L148-L175) · [`bench_gpu_find` L179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L179-L204) · [`bench_cpu_insert` L213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L213-L235) · [`bench_cpu_find` L240](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L240-L257) · [`main` L263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L263-L614) · [`print_section_header` L616](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L616-L622) · [`print_row` L624](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L624-L626) · [`print_ratios` L628](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L628-L636) · [`print_environment_banner` L646](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L646-L672)

</details>
