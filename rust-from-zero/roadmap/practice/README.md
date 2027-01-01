# 28 天 Rust 编程实验手册

[回到逐日讲义](../sprint.md) · [选一天开始](../../cuda-study/map/sprint.html) · [GPU 环境](../../GPU.md) · [已有实测](../../cuda-study/walk/checks.md)

## 每日练习

在完整检出的 `rust-from-zero` 目录打开终端。需 Python 3 和可用的 rustc。Windows 示例用 `py -3`，其他平台换成 `python3`。把 01 替换成当天编号。

```powershell
py -3 roadmap/practice/run.py 01 --check
py -3 roadmap/practice/run.py 01
```

第一条只编译。第二条在临时目录运行测试，遇到 `todo!()` 失败是预期行为。编辑 [day01.rs](day01.rs)，保留函数签名，先猜测试，再实现函数。通过后另加一个边界测试，并在练习副本中故意改错一个条件，验证测试是否能发现。脚本不依赖 CUDA、不会更新原课成绩或自动填写勾选。无 Python 时也可直接运行 `rustc --edition=2021 --test roadmap/practice/day01.rs -o "$env:TEMP/day01-test.exe"`，再运行生成的程序。

**两层任务。** 每日文件只是可以独立编译的 CPU 逻辑练习。完成后继续写当天小工程。建议在仓库旁新建个人练习目录，每周用独立文件夹，保留基线、候选、输入、日志与一页 README。上游源码和教学快照保留作对照。读代码时先跟一个函数，遇到陌生 trait 再查定义。

## 第 1 周 · 资源生命周期

- D01–03 写 `data.rs`。从借来的切片生成输出、错误时不触碰哨兵、穷举 FP4 两个半字节。用第 03 天的独立参考检查 `from_nibbles`。只在副本中交换高低位。原 [FP4 教学实验](../../contribution/README.md) 可运行 `py -3 learn upstream`，它只验证摘录的 CPU 逻辑。
- D04–06 写 `pool.rs`。定义 `Slot { id, readers, writer, pending }` 和状态枚举，写申请、提交、取消、完成和尝试复用五个方法。用一列事件驱动，避免依赖 sleep。先覆盖同一缓冲区两个读者，再加入跨流写入。保留一次提前释放的失败时间线。
- D07 写 `replay.rs`，由固定容量和地址决定是否可重放，打印选择原因。做一张表比较参数内容变化、地址变化、容量变化及已完成事件。对照[设备端图实验](../../cuda-study/walk/decision-lab.md#case-14)。

## 第 2 周 · cuda-oxide

在仓库根目录的开发者 PowerShell 中，按 [GPU 环境与 vecadd](../../GPU.md) 预先准备工具。先检查可用显存、驱动和工具链，只运行一个小例子。

```powershell
nvidia-smi
$env:CARGO_BUILD_JOBS = "1"
Push-Location cuda-oxide
try {
    cargo oxide doctor
    if ($LASTEXITCODE -eq 0) { cargo oxide run vecadd }
} finally { Pop-Location }
```

1. D08–10 在自己的实验工程里仿写 [vecadd](../../../cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs)。先按 [边界实验](../../cuda-study/lab/experiment.md) 的独立目录布局构建。添加 `axpy(out, a, x, y)`，明确长度、块大小与尾部，将输入输出缓冲区的实际长度与参数逐一核对。对非法长度只做主机侧拒绝测试。对照 [LLVM、PTX、SASS](../../cuda-study/lab/device.md)，记录签名、地址宽度和发射形状。
2. D11–12 写 `reduce.rs`。先保留顺序 CPU 版本，再写双缓冲模拟蝶形，最后读 [safe_warp_reduce](../../../cuda-oxide/examples/safe_warp_reduce/src/main.rs)。分别记录 u32 与浮点的正确性要求。整数优化候选只能用于满足设备能力、掩码及操作约束的输入。先看反汇编再解释原因。
3. D13–14 增加 f64 前缀和参考、单 Warp 与多 Warp 对照。实现独立的分组求和接口，测试长度 0、1、31、32、33、1025，保留原先后顺序。设备编译受阻时交编译错误、最小代码与参考结果，不用 CPU 耗时替代 GPU。

## 第 3 周 · CuTe Rust

- D15–17 写 `layout.rs`。先实现二维坐标和偏移，再生成整张表，验证单射、重复与跨度。添加行主序、列主序、行填充、异或重排。把实际地址与假设的 32 个 bank 画成矩阵。附 [四元素窗口](../../cuda-study/walk/window-lab.md) 和 [共享内存实验](../../cuda-study/walk/decision-lab.md#case-10) 的一个对照。
- D18–20 写 `fragments.rs`。用枚举标注来源与尺度类型，把槽号映射为逻辑坐标。复制、屏障、消费、回收各输出一条事件。分别制造尾部不补零、寄存器交换、尺度放大三个故障。核对 [19](../../cuda-study/walk/decision-lab.md#case-19)、[20](../../cuda-study/walk/decision-lab.md#case-20)、[15](../../cuda-study/walk/decision-lab.md#case-15)。
- D21 写 `attention.rs`。每块保留最大值 m、分母 l、加权和 u。两块合并令 M=max(m1,m2)，用 exp(mi−M) 同时缩放各自 l 和 u，再分别相加，最后返回 u/l。空块跳过。对同一输入比较整行、正确分块、错用对角掩码三版。先手算 63、64、130，再核对 [SM120 实验](../../cuda-study/walk/decision-lab.md#case-21)。该独立参考不能替代真实 CUTLASS 内核的硬件验证。

## 第 4 周 · cuTile 与贡献

从仓库根目录检查 [cuTile 前置条件](../../../cutile-rs/README.md)。不同示例可能要求不同工具和设备。下面逐个选跑，先确认输出中有没有跳过执行。不要同时启动多组编译或直接使用大模型默认规模。

```powershell
$env:CARGO_BUILD_JOBS = "1"
Push-Location cutile-rs
try {
    cargo run -p cutile-examples --example saxpy
} finally { Pop-Location }
```

- D22–23 写 `tiles.rs`。比较整段索引与按块 SAXPY，再写按键计数、排他前缀、稳定散射和逆映射。验证每个槽只写一次。用[专家路由实验](../../cuda-study/walk/decision-lab.md#case-18)的形状解释填充代价。
- D24–25 写 `dispatch.rs`，让编译缓存和配置表分开失效。先读 `jit_disk_cache.rs` 和 `autotune.rs`，确认样本规模和缓存目录。具备依赖后，在 cutile-rs 目录按需执行 `cargo run -p cutile-examples --example jit_disk_cache` 或 `cargo run -p cutile-examples --features experimental-tune --example autotune`。只使用独立缓存目录做冷启动对照。
- D26–27 对照 [Oxide 与 cuTile 的真实互调记录](../../cuda-study/walk/tilelib-lab.md)复算 128 项的四个结果。把 D08 与 D22 的 SAXPY 改为相同公式、相同输入与精度。以固定种子生成两个小规模样本，每组热身后至少 10 对交替计时，另列首次编译和同步。先检查数值，若只能执行一端则把另一列标为待测。
- D28 交一份 issue 或 PR 讨论草稿。包含版本、最小输入、命令、预期与实际、对照结果、回退和未验证范围。核对最新上游与[贡献要求](../../../CONTRIBUTING.md)。参与现有 PR 时优先提供新证据。没有公开发布步骤。

## 实验日志

```text
日期 / day / commit / 设备与工具版本
假设 / 反例 / 自变量 / 保持固定的项
输入、形状、精度、种子 / 参考输出 / 误差阈值与理由
执行方式（纸面、CPU、编译、GPU）/ 是否跳过 / 失败位置
原始日志位置 / 编译与预热 / 同步点 / 样本数 / 中位数 / 四分位 / 峰值显存
结论的适用范围 / 可以推翻它的下一项测试 / 给 Foundry 留的问题
```

GPU 实验从单块或单条请求开始。若现有程序占用较多显存，先做 CPU 参考和日志复算。设备计时、主机提交、完整请求三种口径各列一行。工作区课程不负责自动运行 GPU 测试。
