# 导出 MLIR · 注册规则之后还有哪些检查

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs) · 58 行 · 5 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

导出器面向指定的 MLIR 消费端。注册了源操作后，仍要检查目标支持的类型、操作组合和架构。　[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs#L1-L11)

**接着读**　[边界复制](856-cooperative.rs.md) → [地址对照](883-cooperative.rs.md)

## 优化专题

[01 · 两圈屏障](../../../map/optimization.md#step-01)　[分两圈](875-sm120.rs.md) → [发起复制](861-tma.rs.md)

[02 · 缩放值配对](../../../map/optimization.md#step-02)　[展开乘加](871-sm120.rs.md)

[03 · 张量内存寿命](../../../map/optimization.md#step-03)　[拆开许可](879-sm100.rs.md) → [归还累加槽](874-sm100.rs.md)

[05 · 按值传描述符](../../../map/optimization.md#step-05)　[保留布局](885-grid_constant.rs.md) → [封装模块](908-profile.rs.md)

[13 · 常驻调度](../../../map/optimization.md#step-13)　[核实算术](878-sm120.rs.md)

[14 · 注意力布局](../../../map/optimization.md#step-14)　[看信号](860-sm100_attention.rs.md) → [换单位](870-sm100_attention.rs.md)

[15 · 在线 softmax](../../../map/optimization.md#step-15)　[查导出结果](905-tcgen05.rs.md) → [辨数值模式](898-attention.rs.md)

[17 · 保留断言](../../../map/optimization.md#step-17)　[核对导出](894-memory.rs.md)

## 决策实验

[01 · 线程块形状](../../../map/decisions.md#step-01)　[对照 MLIR](893-core.rs.md)

[08 · 乘加舍入](../../../map/decisions.md#step-08)　[导出显式乘加](901-numeric.rs.md)

[16 · 点积导出](../../../map/decisions.md#step-16)　[核对乘法来源](881-gemv.rs.md)

[20 · 片段顺序](../../../map/decisions.md#step-20)　[核算线程地址](867-ldmatrix.rs.md)

<details>
<summary>文件与研读范围（4 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [mir/core.rs](893-core.rs.md) | 选读 74 / 2,057 行 | 3 | 53 |
| [nvvm/numeric.rs](901-numeric.rs.md) | 选读 30 / 705 行 | 2 | 16 |
| [cute/tensor/gemv.rs](881-gemv.rs.md) | 选读 178 / 1,316 行 | 6 | 39 |
| [cute/mma/ldmatrix.rs](867-ldmatrix.rs.md) | 选读 203 / 290 行 | 6 | 3 |

</details>

<details>
<summary>文件与研读范围（13 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [cute/pipeline/sm120.rs](875-sm120.rs.md) | 选读 112 / 627 行 | 3 | 14 |
| [cute/copy/tma.rs](861-tma.rs.md) | 选读 55 / 207 行 | 2 | 5 |
| [cute/mma/sm120.rs](871-sm120.rs.md) | 选读 125 / 1,254 行 | 4 | 15 |
| [cute/sm100.rs](879-sm100.rs.md) | 选读 57 / 836 行 | 3 | 10 |
| [cute/pipeline/sm100.rs](874-sm100.rs.md) | 选读 41 / 95 行 | 3 | 1 |
| [grid_constant.rs](885-grid_constant.rs.md) | 选读 131 / 155 行 | 3 | 2 |
| [profile.rs](908-profile.rs.md) | 选读 69 / 473 行 | 3 | 25 |
| [cute/scheduler/sm120.rs](878-sm120.rs.md) | 选读 138 / 271 行 | 4 | 5 |
| [cute/copy/sm100_attention.rs](860-sm100_attention.rs.md) | 选读 36 / 105 行 | 2 | 1 |
| [cute/mma/sm100_attention.rs](870-sm100_attention.rs.md) | 选读 72 / 203 行 | 4 | 3 |
| [nvvm/tcgen05.rs](905-tcgen05.rs.md) | 选读 60 / 1,677 行 | 3 | 26 |
| [nvvm/attention.rs](898-attention.rs.md) | 选读 56 / 216 行 | 2 | 6 |
| [mir/memory.rs](894-memory.rs.md) | 选读 97 / 2,090 行 | 4 | 50 |

</details>

<details>
<summary>逐段核对原文（5 段）</summary>

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs#L1-L11)**　当前包把操作翻译给固定的 CUTLASS 消费端，通用 interop 库打印目标图。打印器只看目标图，无需理解整个 Rust 前端。

**[L12–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs#L12-L28)**　文档示例先以目标架构建 profile，再 translate_module，最后 render_module。具体 profile 还验证源操作、包装 gpu.module。只注册映射规则不能替代这些检查。输出文本也无需实际 GPU。

**[L29–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs#L29-L39)**　内部按诊断、CuTe、grid constant、互操作、MIR、NVVM、映射包、原语与消费者拆分。诊断 profile 有自己的导出入口。不能拿诊断文本当成 Native SIMT 的生产编译路径。

**[L40–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs#L40-L48)**　互操作版本与渲染公开，CuTe 逐元素包可单独注册。注意力、GEMM、SM100 等组合入口限 crate 内可见，减少外部直接拼出不完整 profile 的机会。

**[L49–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs#L49-L58)**　公开若干 NVVM 类别、内置包、primitives 源检查与完整 CuTe 配置。判断算子被哪个 profile 接受要读该配置实际选择的包，不能只看这里有同名导出。

</details>

<details>
<summary>同包文件与测试（5 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs](856-cooperative.rs.md)<br>cuda-oxide-mlir-export · 从九个操作数生成统一的部分读取 | 137 | 9 | 1 |
| [cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs](857-emit.rs.md)<br>cuda-oxide-mlir-export · 生成的地址怎样与静态证明一致 | 254 | 8 | 17 |
| [cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/mod.rs](858-mod.rs.md)<br>cuda-oxide-mlir-export · 复制翻译的模块边界 | 12 | 1 | 0 |
| [cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/registry.rs](859-registry.rs.md)<br>cuda-oxide-mlir-export · 为什么布局属性可以被丢弃 | 30 | 3 | 1 |
| [cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs](883-cooperative.rs.md)<br>cuda-oxide-mlir-export · 如何在 CPU 检验导出的指令地址 | 1111 | 30 | 23 |

</details>
