# 第 8 天 · 提交以后，什么时候能复用缓冲区

CPU 一侧称为主机（Host），GPU 一侧称为设备（Device）。缓冲区是存放输入或结果的一段内存。异步提交会让 CPU 有机会先做别的事，提交返回时 GPU 可能还在使用那段内存。

## 用三个状态表示一次任务

想象你只有一个存放结果的格子。提交任务 7，格子被占用。收到任务 7 的完成通知后，格子里还有待读取的结果。使用者读完并主动回收后，才能交给任务 8。

| 当前状态 | 允许的事件 | 下一状态 |
|---|---|---|
| Free 空闲 | Submit(7) 提交 | InFlight(7) |
| InFlight(7) 在执行 | Finish(7) 完成 | Ready(7) |
| Ready(7) 结果可读 | Recycle 回收 | Free |

本练习每次使用新的任务编号，旧通知 `Finish(6)` 不能让任务 7 提前完成。这里的回收步骤是我们为教学约定的规则。

## 跟着做

```sh
./learn 08 demo
./learn 08 check
```

在 [starter.rs](starter.rs) 找到 `step`。`match (state, event)` 自上而下匹配状态和事件。下划线 `_` 代表任意值。原程序丢掉了正在执行的编号，所以迟到的通知也能让结果变成可读。

修改 TODO 所在的匹配分支。把 `InFlight(_)` 中的下划线改成变量 `id`，并在箭头前加上条件 `if id == done`。这是匹配守卫，条件不满足时继续找下一条规则。最后一条规则用 `Err` 拒绝操作，主循环保持状态不变。

```sh
./learn 08 check
./learn 08 diff
./learn 08 answer
```

正确输出中，提前回收和 `Finish(6)` 都会被拒绝。最后三行应与下面一致。

```text
Finish(7) -> Ready(7)
Recycle -> Free
Submit(8) -> InFlight(8)
```

## 对照真实源码

CUDA 流（Stream）为同一流中的任务提供顺序。不同流共享数据时需要明确依赖。在 [reactor.rs](../../upstream/cuda-async/src/reactor.rs) 中找 `scan_loop`、`SPIN_PASSES` 和 `yield_now`，看看线程何时让出执行机会。我们的事件由数组提供，没有驱动、真实等待或多线程。[Issue #1413](https://github.com/NVIDIA/cuda-rust/issues/1413) 研究 CPU 等 GPU 完成时应连续轮询多久再让出执行机会。今天只检查收到通知后的状态转换，不能据此评价哪种等待策略更快。

## 自检

1. 任务提交成功就能回收吗？　不能，设备可能仍在使用缓冲区。
2. 为什么要检查通知编号？　避免旧任务的完成通知误放行当前任务。
