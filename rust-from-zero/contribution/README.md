# 第一次上游贡献 · 缩小到一个可以证明的问题

[按课程选题](../roadmap/README.md) · [13 张任务卡与对照实验](../roadmap/sprint.md#issue-1503) · [假期导图](../cuda-study/map/sprint.html#issue-1503)　优先复验 FP4 补丁。若上游已经覆盖，改做 #1538 的构造边界验证。

## 从 #1503 开始

[Issue #1503](https://github.com/NVIDIA/cuda-rust/issues/1503) 涉及布尔值、逻辑位宽、实际存储、填充、转换与外部内存。先读清一个小问题。`F4E2M1FNX2` 的 `size_in_bytes()` 返回 1，这个 1 是谁占用的空间？

[候选补丁](1503.patch) 只解释一个存储元素对应一对逻辑 FP4 值，补齐数个 FP8 名称或字节数断言，并用全部 256 个字节检查 FP4 顺序和往返。没有改动公开 API 或运行行为。它不处理布尔值有效性、外部内存和布局策略，不能据此关闭整个 issue。若评审希望聚焦 FP4，可拆掉 FP8 断言另行讨论。

```sh
./learn upstream
```

[实验脚本](../tools/probe.py) 在临时目录校验两个原始文件，独立编译 `cuda-repr`，然后对 [dtype.rs](../upstream/cuda-core/src/dtype.rs) 的副本执行 `git apply --check`。挑选不依赖外部库的定义和测试，先跑原始版本，再跑补丁版本，最后向两份副本注入同一个错误。预期原有 6 项测试漏过人为故障，补丁增加的第 7 项能检出它。细节见[第 9 天](../days/09/README.md)。

## 真的要提交时

1. 重看 issue 最新讨论和关联 PR，尤其是 [#1863](https://github.com/NVIDIA/cuda-rust/pull/1863) 涉及类型定义位置。若文件已搬迁或已有同等测试，先调整范围。不要从学习分支直接向 NVIDIA 提 PR。
2. 在完整仓库从最新上游主分支建立独立工作分支。保留学习目录里的补丁副本。先核对 `git apply --check`，只挑需要的改动。用 `git diff` 确认没有把课程夹带进去。
3. 按当时版本的构建指南配好环境。若还是原有布局，在根工作区运行 `cargo test -p cuda-core --lib dtype::`，核对真正执行的测试数，检查 `cargo fmt --all -- --check` 和 `git diff --check`。这里依赖上游构建环境，单独摘取源码不能代替完整构建。
4. 对照 [CONTRIBUTING.md](../upstream/CONTRIBUTING.md) 亲自检查每一行。提交要有作者自己的 DCO sign-off 和可验证的签名，两个选项分别是 `-s` 与 `-S`。记录实际跑过的命令和未测范围。

可以先写一段英文草稿，供自己审阅。

> Would a small PR clarifying the storage unit of F4E2M1FNX2 and checking all 256 packed bytes be useful here? I would leave tensor shape, boolean validity and foreign-memory policy to the broader discussion. Is there a preferred location for these tests given the dtype refactor?

## 下一轮自己提问题

| 方向 | 可以先做的实验 | 怎样判断 |
| --- | --- | --- |
| [#1503](https://github.com/NVIDIA/cuda-rust/issues/1503) 奇数列 | 比较连续打包和每行补零，固定元素数改变形状 | 汇报占用字节、随机取一行的代价、解包是否一致 |
| [#1413](https://github.com/NVIDIA/cuda-rust/issues/1413) 异步等待 | 固定等待策略，先模拟短任务和长任务混合，再上实机 | 同时报告 CPU 占用与完成通知 p95 延迟。核对 [#2002](https://github.com/NVIDIA/cuda-rust/pull/2002) 的计数修复 |
| [#1994](https://github.com/NVIDIA/cuda-rust/issues/1994) PTX 导出 | 为两个目标架构预测输出路径，检查是否重名、污染源目录 | 比较产物清单、内容与退出状态。核对 [#2004](https://github.com/NVIDIA/cuda-rust/pull/2004) 的文档范围 |

这些是基于课程快照的候选问题。状态会变化。每一次对外讨论前，先用当前上游版本复现，记录最小输入、预期、实测和无法确认的部分。
