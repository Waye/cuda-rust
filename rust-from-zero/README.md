# Rust from Zero · 从第一行 Rust 到 CUDA

**[四周 28 天实战](roadmap/sprint.md)**　每天 12 小时预算，从共享运行时走到 cuda-oxide、CuTe 与 cuTile。[28 份 Rust 练习](roadmap/practice/README.md)。[可勾选的交互导图](cuda-study/map/sprint.html) · [按原 15 周查13 个 issue](roadmap/README.md)

[15 周学习计划](roadmap/README.md) · [第 3 周自测](roadmap/README.md#week-03) · [源码笔记](cuda-study/walk/README.md) · [系统导图](cuda-study/map/README.md)

**准备读懂 CUDA Rust 源码？** 打开本地 [`index.html`](index.html#roadmap) 选择「15 周学习计划」。每周按 5 小时安排，先写切片加法，再跟一次编译，最后推演 CuTe 注意力。十天课程中的 7 课已经排进计划。

**想从小练习开始？** 用十天走完一条具体路线。先给两个整数相加，再算一整列，接着弄清 GPU 上谁负责哪一个位置。最后用真实的 NVIDIA 源码做一次测试实验，写一个自己的四位数据存储模块。

**第一步**　双击 `index.html` 看离线讲义。准备好下面的环境后，Windows 双击 `Start.cmd`，macOS 双击 `Start.command`。在菜单直接按回车进入第 1 天，再按 `2` 运行。看到 `Hello, Rust!` 就已经成功编译了第一个 Rust 程序。

这是一套社区自学材料。十天的练习都能在 CPU 上运行。硬件验证单独安排在[换机与 GPU 实验](GPU.md)。课程不会安装软件、改动显卡环境或自动上传答案。

想继续读 GPU 实现，可从 [CUDA Rust 源码研读](cuda-study/README.md) 进入实验讲义、系统设计、函数批注和验证记录。

## 在另一台电脑上打开

已有离线包就先完整解压，进入含 `index.html` 的文件夹。用 Git 获取公开课程时，在一个新目录里运行以下两行。Windows 建议放在较短的路径下，例如 `C:\work`。

```sh
git clone --single-branch --branch study/rust-from-zero https://github.com/Waye/cuda-rust.git
cd cuda-rust/rust-from-zero
```

- **Windows**　准备 [Python 3.9 或更新版本](https://www.python.org/downloads/windows/)、[Rust stable](https://rustup.rs/) 和 MSVC 链接器。安装 Visual Studio Build Tools 时选“使用 C++ 的桌面开发”，包含 MSVC x64 和 Windows SDK。重新打开 PowerShell。若没有 `py` 命令，可用 `python` 替代 `py -3`。
- **Mac**　准备 Python 3.9+、[Rust stable](https://rustup.rs/) 以及 Xcode Command Line Tools。提示缺少链接器时先运行 `xcode-select --install`。如果双击启动受限，在终端进入课程目录后运行 `python3 learn`。
- **两端**　用 [Git](https://git-scm.com/downloads) 克隆仓库或做第 9 天补丁实验。其余练习可用离线包。先安装 stable 工具链，`rustc` 至少为 1.73。无需安装 Python 第三方包。

| 目标 | Windows PowerShell | Mac 终端 |
| --- | --- | --- |
| 检查 Rust 与 Cargo | `py -3 learn doctor` | `python3 learn doctor` |
| 启动菜单 | `py -3 learn` | `python3 learn` |
| 第一次运行 | `py -3 learn 01 demo` | `python3 learn 01 demo` |
| 测试自己的答案 | `py -3 learn 01 check` | `python3 learn 01 check` |
| 第 3 周综合自测 | `py -3 learn week03` | `python3 learn week03` |
| 查看已过关的练习 | `py -3 learn status` | `python3 learn status` |

## 今天只改一行

打开 [第 1 天讲义](days/01/README.md) 和 [starter.rs](days/01/starter.rs)。程序写了一个 `add` 函数。给它 3 和 2，先猜它会打印多少。测试中 `left` 是实际算出的结果，`right` 是预期值。

1. 菜单按 `2` 运行，再按 `4` 测试。每一关都故意留下一个待完成的地方，首次有红字很正常。
2. 按 `3` 编辑，找到 `TODO`，自己改完并保存。回到菜单按 `4`。第一天的目标是依次打印 5 和 6，三个测试全部通过。
3. 卡住时按 `5` 对比差异，按 `6` 运行参考程序。只有自己的 `starter.rs` 通过测试才记录进度。按 `0` 换天，按 `q` 退出。

第 3 周的[综合自测](roadmap/README.md#week-03)放在第 4 课之后。编辑 [`roadmap/week03.rs`](roadmap/week03.rs)，在选天菜单按 `w` 跑六项测试。这份自测独立于十天进度。

## 十天路线

每天预留约 90 到 150 分钟。先预测输出，再跑代码，最后独立写一个额外测试。进度按你实际完成的练习记录。

| 天 | 主题 | 当天能独立回答的问题 |
| --- | --- | --- |
| [01](days/01/README.md) | 变量、函数、返回值 | 为什么三个测试里有一个一开始就绿了？ |
| [02](days/02/README.md) | 数组、切片、Vec 和迭代器 | 两列数字怎样逐个相加？ |
| [03](days/03/README.md) | 所有权、借用、原地修改 | 谁可以改动同一块缓冲区？ |
| [04](days/04/README.md) | struct、enum、Result、match | 如何向调用者报告两边长度不同？ |
| [05](days/05/README.md) | 位运算、打包 | 3 和 12 怎样放进同一个字节？ |
| [06](days/06/README.md) | SIMT、线程和块 | 5 个元素分给 8 个线程，谁应该停下？ |
| [07](days/07/README.md) | Tile、分块和尾块 | 一次处理一段数据时，下标怎么换算？ |
| [08](days/08/README.md) | Stream、完成通知与回收 | 旧任务的通知能释放当前缓冲区吗？ |
| [09](days/09/README.md) | 读源码、写回归测试 | 如何证明新测试能发现旧测试漏掉的错误？ |
| [10](days/10/README.md) | Cargo、库、集成测试 | 为什么六个四位值有时需要四字节？ |

如果只有七天，可以把 01 和 02、03 和 04、06 和 07 分别合并。建议给第 9 和第 10 天各留完整一天。

## 把答案带到另一台电脑

GitHub 上保存课程、起始代码、测试和参考答案。自己写过的 `starter.rs` 是本地改动。`.progress` 只记录已通过的版本。换机时按下面的顺序做。

1. 旧电脑在选天菜单按 `e`，会生成 `my-answers.zip`。已有同名文件时先将旧包移走。也可用 `./learn export`。
2. 在新电脑下载同一版课程，把自己的 `my-answers.zip` 放到 `learn` 旁边，保持压缩状态。
3. 新电脑启动菜单，按 `i`，确认来源是自己后输入 `yes`。导入会先备份新电脑的十份起始文件、第 3 周自测和十天进度到 `.progress/backup-*.zip`，再恢复带来的内容。也可用 `./learn import`。
4. 若需要撤销，把备份复制到课程根目录并改名为 `my-answers.zip` 再导入。改动过练习或测试后，该关需要重新测试。

这个小包携带十份 `starter.rs`、十天进度和 `roadmap/week03.rs`。导入旧版答案包时保留当前的第 3 周练习。浏览器里的周计划勾选只保留在本机。自己新增的测试、笔记和 `module` 改动请另行保留。不要把个人答案包提交到公开仓库。Git 版课程更新前也请先导出，若遇到本地改动冲突，可用新目录克隆再导入。

## 接下来读哪里

- [框架源码导读与 Windows GPU 验收](GPU.md) 从向量加法走到第一次真实的 kernel 启动。
- [第一次上游贡献](contribution/README.md) 从一个现有 open issue 中找出可独立评审的部分。
- [pair-layout](module/README.md) 练习自己的 Rust 小模块。`./learn module` 离线构建、测试并运行它。
- `./learn verify` 检查所有参考程序，不会替你过关。终端里的 `./learn` 在 Windows 上写作 `py -3 learn`，Mac 也可写成 `python3 learn`。

上游对照文件固定在 [NVIDIA/cuda-rust 92b6886](https://github.com/NVIDIA/cuda-rust/tree/92b68869333f8dc16146657942d95db292932b78)，保留[原许可证](upstream/LICENSE)与文件头。[快照清单](upstream/SNAPSHOT.json) 列出所选文件。只在完整仓库中构建官方示例。离线讲义展示发布时的源码，自己的修改以本机编辑器和测试结果为准。
