# cuda-intrinsics-gen · 什么证据才足以加入一条指令

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs) · 401 行 · 17 段 · 16 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

先区分已收录指令和待验证候选，再查看针对目标的探测结果。生成文件一致不能单独证明后端支持该指令。　[L98–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L98-L130)

**接着读**　[反查生成目录](371-generate.rs.md)

## 优化专题

[09 · 目标架构交集](../../../map/optimization.md#step-09)　[定指令身份](455-warp.rs.md) → [拆开门槛](461-targets.rs.md) → [生成表项](397-collector_targets.rs.md)

## 决策实验

[19 · 异步补零](../../../map/decisions.md#step-19)　[拆分复制参数](384-memory.rs.md) → [限制合法组合](428-cp_async.rs.md) → [生成导入分支](411-importer.rs.md) → [生成降级入口](412-lowering.rs.md)

<details>
<summary>文件与研读范围（4 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [model/contracts/memory.rs](384-memory.rs.md) | 选读 69 / 470 行 | 3 | 5 |
| [resolve/families/cp_async.rs](428-cp_async.rs.md) | 选读 195 / 1,159 行 | 5 | 9 |
| [render/importer.rs](411-importer.rs.md) | 选读 93 / 3,415 行 | 3 | 61 |
| [render/lowering.rs](412-lowering.rs.md) | 选读 79 / 2,370 行 | 3 | 43 |

</details>

<details>
<summary>文件与研读范围（3 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [resolve/families/warp.rs](455-warp.rs.md) | 选读 97 / 1,702 行 | 3 | 10 |
| [resolve/targets.rs](461-targets.rs.md) | 选读 104 / 923 行 | 3 | 14 |
| [render/collector_targets.rs](397-collector_targets.rs.md) | 选读 50 / 1,263 行 | 2 | 18 |

</details>

<details>
<summary>逐段核对原文（17 段）</summary>

看一条新 intrinsic 的证据时，分别检查来源、目标名、PTX 特性和终端汇编器。命令行专门区分“复核已有证据”和“尝试另一组条件”，以免一次试探意外变成正式声明。

## 按源码顺序

**[L1–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L1-L22)**　模块把历史、覆盖、提取、生成、数学库、模型、试验、PTX、渲染与解析拆开。CLI 只负责选择输入和调用哪一步。

**[L23–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L23-L39)**　`ProbeInvocation` 区分 Evidence 和 Candidate。普通证据有单项或全量两个互斥选择，候选配置交给独立的选项结构。

**[L40–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L40-L58)**　`main` 输出完整错误链并以 1 结束。`try_main` 先提取 repo-root，缺省从当前目录向上找，所以即使 help 也在根目录解析之后。缺命令打印用法并报错。

**[L59–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L59-L69)**　extract 将两种上游输入的可选路径放进 ExtractOptions，拒绝剩余参数后交下层。这里尚未决定所有输入组合是否合法。

**[L70–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L70-L77)**　generate 和 check 都调用 generate::run，只切换检查标记。检查任务应选择 check，以同一套生成算法对照已提交文件。

**[L78–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L78-L97)**　extract-libdevice 和 verify-libdevice 都明确要求 bitcode 与 llvm-dis，通过布尔值决定提取还是验证。coverage 可按家族筛选。

**[L98–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L98-L130)**　probe 对现有单项、现有全量、候选分开派发。单项路径传递 per_target，全量路径使用 run_all。check-abi-history 必须指定对照提交。help 正常退出，未知命令打印用法后失败。

**[L131–152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L131-L152)**　`discover_simt_root` 同时检查 overlay 文件和生成器目录，先看当前目录，再看名为 cuda-oxide 的子目录，再向父级移动。这样 Git 根和子工作区下都能找到同一棵源树。

**[L153–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L153-L176)**　`parse_probe_invocation` 普通模式默认 thread_idx_x。all 与 intrinsic 不能同用，llc 可以省略，是否跳过终端和是否逐目标分别是显式开关。

**[L177–201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L177-L201)**　候选模式强制提供 ID、llc、GPU target 和 PTX feature。`skip_terminal == ptxas.is_some()` 时拒绝，正好排除两个都没选和两个都选的组合。保留哪一级证据必须由调用者表态。

**[L202–212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L202-L212)**　`take_option` 找到第一次同名参数，删除名字后再取当前位置的值。只检查后面有字符串，没有在这里判断其长得像不像另一个选项。重复名字往往会留给最后的多余参数检查。

**[L213–245](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L213-L245)**　`take_flag` 同样只消耗第一次，`reject_extra` 拦住未识别的剩余输入。`print_usage` 列出两种提取来源、生成、检查、数学库、覆盖、历史和两种 probe 组合。

**[L246–267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L246-L267)**　`strings` 把测试输入转为拥有型参数数组。默认 probe 测试同时检查目标 ID、无 llc 覆盖、未跳过终端和未逐目标。

**[L268–302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L268-L302)**　全量测试核对显式 llc 与跳过终端，还覆盖 all 和 intrinsic 混用的两种顺序。per_target 单测确认要显式打开。

**[L303–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L303-L350)**　候选中带 all 走剩余参数错误。下一项从完整输入逐一移除必要键值对，分别断言提示包含缺失名字，还验证没选择终端模式时失败。

**[L351–389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L351-L389)**　给 ptxas 路径时应保留它并保持 skip_terminal 为假。再附带 skip 标记应拒绝。避免通过默认搜索路径掩盖候选输入缺失。

**[L390–401](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L390-L401)**　普通 probe 不能混进候选才支持的 gpu-target。这个回归用例保证“按目录既有证据重测”的语义不会被临时选项改变。

</details>

<details>
<summary>按函数名查定义（16 项）</summary>

## 直接查定义

[`main` L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L40-L45) · [`try_main` L47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L47-L129) · [`discover_simt_root` L131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L131-L151) · [`parse_probe_invocation` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L153-L200) · [`take_option` L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L202-L211) · [`take_flag` L213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L213-L220) · [`reject_extra` L222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L222-L227) · [`print_usage` L229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L229-L244) · [`tests::strings` L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L250-L252) · [`tests::normal_probe_defaults_to_thread_idx_x` L255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L255-L266) · [`tests::all_probe_is_explicit_and_exclusive` L269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L269-L289) · [`tests::per_target_probe_is_explicit` L292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L292-L301) · [`tests::candidate_probe_rejects_all_selection` L304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L304-L320) · [`tests::candidate_probe_requires_every_explicit_input` L323](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L323-L349) · [`tests::candidate_terminal_mode_is_explicit_and_has_no_fallback` L352](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L352-L388) · [`tests::normal_probe_does_not_accept_candidate_target_inputs` L391](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L391-L400)

</details>

<details>
<summary>同包文件与测试（1 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs](371-generate.rs.md)<br>生成器 · 为什么只比较 catalog 会漏掉整族新指令 | 370 | 18 | 13 |

</details>
