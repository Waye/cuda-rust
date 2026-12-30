# 第 4 天 · 让程序说清楚哪里出错

**目标**　用结构体装信息，用枚举区分结果。长度不相等时报告两边的长度，程序仍能处理下一组输入。

## 先检查三次调用

在课程根目录运行 `./learn 04 demo`。打开 [starter.rs](starter.rs)，从下往上读 main、show、checked_add。三次调用分别是等长、左边短、右边短。请先标出本该报错的两组。

## 读懂错误的形状

```rust
let lengths = Lengths { left: 1, right: 2 };
let error = AddError::LengthMismatch(lengths);
println!("{error:?}");
```

1. `struct Lengths` 定义有名字的字段。`usize` 是 Rust 常用来记录长度和下标的非负整数类型。用 `lengths.left` 读取左边的长度。
2. `enum AddError` 列出可能的错误种类。现在只有长度不匹配这一种，`LengthMismatch(lengths)` 还带着具体数字。
3. `#[derive(Debug, PartialEq)]` 请编译器生成调试打印和相等比较的实现，测试才能方便地核对错误内容。

函数返回的 `Result<Vec<f32>, AddError>` 有两种情况。成功时 `Ok(out)` 装着结果向量，失败时 `return Err(...);` 立即交回错误。调用者用 `match` 分别处理两种情况，`=>` 右侧是匹配后应执行的动作。

## 动手与验收

原程序只检查左边更长的情况。左边短时，zip 会提前结束并把丢了元素的结果当作成功。把 TODO 行中的 `>` 改为表示“不相等”的运算符。注意 `=` 是赋值，`==` 判断相等，`!=` 判断不相等。

```bash
./learn 04 demo
./learn 04 check
```

预期 3 个测试都通过，演示程序依次打印以下三行。

```text
成功 = [4.0, 6.0]
长度不同，左 1，右 2
长度不同，左 2，右 1
```

用 `./learn 04 diff` 比较[参考解](solution.rs)，或用 `./learn 04 answer` 运行它。加练时在 main 里追加 `show(&[], &[]);`，猜完输出再运行。

## 自测

1. 两组都是空的应返回什么？
2. 为什么要在循环之前检查长度？

**核对**　① `Ok` 包装的空向量。② 提前拒绝无效输入，防止漏算。后面在启动 GPU 内核之前，也会检查输入形状和工作范围。

**学完前四课**　试做[第 3 周综合练习](../../roadmap/README.md#week-03)。这次由调用者提供输出切片。长度不同时，怎样保证原有数据一项都不变？
