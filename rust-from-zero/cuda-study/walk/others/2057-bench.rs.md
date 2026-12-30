# hashmap_v2 · 吞吐率数字究竟包括哪些操作

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs) · 556 行 · 12 段 · 13 个 Rust 函数或声明

GPU 插入计时包含清表，输入分配在计时外。比较吞吐前先对齐两边实际计算了哪些步骤。　[L136–200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L136-L200)

<details>
<summary>逐段核对原文（12 段）</summary>

## 按源码顺序

**[L1–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L1-L44)**　GPU 端以事件围住流上的工作，CPU 端单线程造表、多线程查找。速度比只代表这套输入与计时边界，不能解释把 CPU 手里的数据传上去再读回要多久。

**[L45–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L45-L82)**　2²⁰ 个位置约占 1 MiB 控制字节加 8 MiB 载荷。按 50%、75%、90% 扫描，3 轮预热、10 轮计时。`random_distinct_u32_keys` 以固定乘数更新状态，用 hashbrown 去重并排除禁用键。

**[L83–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L83-L135)**　`mops` 用操作数除以平均时间。`reset_table_async` 在同一条流上两次 memset 成全 1。`time_gpu_iters` 放一对事件包住整个循环，最后均分耗时，未记录每轮分布。

**[L136–200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L136-L200)**　`bench_gpu_insert` 预热后同步，每次计时都重置两块缓冲再调用协议特定闭包。`bench_gpu_find` 用同一张建好的表和输出缓冲重复查找，计时区间不含重置。

**[L201–253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L201-L253)**　`bench_cpu_insert` 在 Instant 之前预留容量，计时内反复插入，black_box 保住结果。注释写 median，实现把总时间除以次数。`bench_cpu_find` 用 rayon 分发每个 get，black_box 返回的借用，包含线程调度和遍历。

**[L254–303](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L254-L303)**　`main` 按设备 0 和默认流加载嵌入模块，记录环境。预生成最大样本量两倍的互异键池，每个装载率取相邻两段做命中与未命中输入。

**[L304–346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L304-L346)**　键、值、未命中查询与输出在计时前分配。B、A 两组共用发射形状和表。最后重置并重新用 B 建表，两组查询共享相同的物理分布。

**[L347–374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L347-L374)**　命中侧用单线程、手写 warp、typed warp 跑同一批键。两种 warp 需要 32 倍线程，吞吐分母仍是完成的查询数。

**[L375–436](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L375-L436)**　未命中侧只换成 absent_dev。基准未逐项读回结果，所以逻辑正确性还要查 [正确性套件](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/main.rs#L272-L349)。CPU 也先建一次表再做两次批量查询。

**[L437–499](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L437-L499)**　分插入、全中、全失打印原始吞吐和比值。typed 除以 hand-written 直接比较两种表达，不能用 CPU 基线反推包装开销。

**[L500–521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L500-L521)**　`print_section_header/print_row/print_ratios` 固定三列和一位小数，分母非正打印 0。接近 1.0 的打印数会掩盖小差距。

**[L522–556](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L522-L556)**　`print_environment_banner` 从 git 读短提交和分支，用 driver 取设备和能力，失败给出占位。这里的 PTX arch 文本由硬件能力拼接，实际编译目标仍要看 .ptx 的 .target。

</details>

<details>
<summary>按函数名查定义（13 项）</summary>

## 直接查定义

[`random_distinct_u32_keys` L69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L69-L81) · [`mops` L88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L88-L90) · [`reset_table_async` L94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L94-L113) · [`time_gpu_iters` L119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L119-L134) · [`bench_gpu_insert` L143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L143-L170) · [`bench_gpu_find` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L174-L199) · [`bench_cpu_insert` L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L208-L230) · [`bench_cpu_find` L235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L235-L252) · [`main` L258](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L258-L498) · [`print_section_header` L500](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L500-L506) · [`print_row` L508](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L508-L510) · [`print_ratios` L512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L512-L520) · [`print_environment_banner` L530](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/bin/bench.rs#L530-L556)

</details>
