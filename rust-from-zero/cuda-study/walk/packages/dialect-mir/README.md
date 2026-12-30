# dialect-mir · 运算定义之外还要表达哪些事实

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs) · 29 行 · 3 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

MIR 方言同时描述操作、类型和副作用。后续优化能否删除或移动一条指令，取决于这些语义是否保留下来。　[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L1-L15)

**接着读**　[导入](../mir-importer/README.md) → [优化](../mir-transforms/README.md) → [降低](../mir-lower/README.md)

## 优化专题

[16 · 枚举判别值](../../../map/optimization.md#step-16)　[检查类型](957-enum_ops.rs.md)

[17 · 保留断言](../../../map/optimization.md#step-17)　[界定语义](955-control_flow.rs.md)

<details>
<summary>文件与研读范围（2 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [ops/enum_ops.rs](957-enum_ops.rs.md) | 选读 128 / 566 行 | 3 | 9 |
| [ops/control_flow.rs](955-control_flow.rs.md) | 选读 51 / 564 行 | 2 | 28 |

</details>

## 决策实验

[06 · 局部数组代价](../../../map/decisions.md#step-06)　[限定候选数](949-aggregate.rs.md)

<details>
<summary>文件与研读范围（1 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [ops/aggregate.rs](949-aggregate.rs.md) | 选读 54 / 1,670 行 | 2 | 22 |

</details>

## 编译追踪

[02 · 切片与别名](../../../map/compiler.md#step-02)　[分开记录](945-attributes.rs.md) → [校验标记](958-function.rs.md)

[03 · 消除局部槽](../../../map/compiler.md#step-03)　[替换直接读写](959-memory.rs.md)

[04 · 指针偏移](../../../map/compiler.md#step-04)　[限制类型变化](964-types.rs.md) → [核对偏移](959-memory.rs.md)

<details>
<summary>文件与研读范围（4 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [attributes.rs](945-attributes.rs.md) | 选读 27 / 241 行 | 1 | 11 |
| [ops/function.rs](958-function.rs.md) | 选读 87 / 405 行 | 2 | 14 |
| [ops/memory.rs](959-memory.rs.md) | 选读 175 / 1,669 行 | 4 | 74 |
| [types.rs](964-types.rs.md) | 选读 65 / 2,477 行 | 2 | 120 |

</details>

<details>
<summary>逐段核对原文（3 段）</summary>

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L1-L15)**　模块表里除属性、操作、类型，还有常量折叠、Rust 原语、副作用、验证。若要移动或删除一个操作，只读它的返回类型无法知道有没有改变内存或同步行为。

**[L16–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L16-L20)**　MIR_DIALECT_NAME 统一保存文本名字。Pliron 的 Context 是注册接收方，与运行时绑定 GPU 的 CUDA Context 不同。

**[L21–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L21-L29)**　`register` 校验固定名称后依次登记 ops、types、attributes。没有在这里运行折叠或副作用分析。注册知识和使用知识的 pass 分开。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`register` L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L21-L29)

</details>
