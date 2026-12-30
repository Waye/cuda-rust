# cutile-kernels · 为什么预热表里也有 cuBLAS

[逐段目录](../../README.md) · [`cutile-rs/cutile-kernels/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs) · 88 行 · 6 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

预热表覆盖首次调用的开销。GEMM 和 GEMV 在这里经过 cuBLAS，因此预热项数不能用来推算自研内核数量。　[L35–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs#L35-L61)

## 决策实验

[12 · 注意力合并](../../../map/decisions.md#step-12)　[保存对数权重](5308-attention_scheduled.rs.md)

[18 · 专家分组](../../../map/decisions.md#step-18)　[跟踪路由去向](5321-nvfp4_moe.rs.md)

<details>
<summary>文件与研读范围（2 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [tileir/attention_scheduled.rs](5308-attention_scheduled.rs.md) | 选读 143 / 1,654 行 | 6 | 8 |
| [tileir/nvfp4_moe.rs](5321-nvfp4_moe.rs.md) | 选读 258 / 1,332 行 | 9 | 6 |

</details>

<details>
<summary>逐段核对原文（6 段）</summary>

## 按源码顺序

**[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs#L1-L14)**　这里分两类算子。cutile 带安全发射器和独占输出，tileir 收纳低层实验路径，包含 split-K、QKV 融合和 NVFP4 MoE。看到名字类似的内核要先查所属层。

**[L15–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs#L15-L22)**　`#[path]` 指向 src 外的两个模块。`include!("compat.rs")` 保留旧路径，兼容范围还包括运行时 JIT 所识别的模块名。普通 Rust 导入通过仍不足以说明旧设备代码能被解析。

**[L23–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs#L23-L34)**　扁平重导出把 argmax、attention、embedding、KV 更新、norm、逐元素和位置编码连成 transformer 常用算子集。动态位置与固定位置版本并存，名称是继续追专用入口的线索。

**[L35–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs#L35-L61)**　`KernelKind` 用 u8 判别值枚举推理冷启动项。Gemm 与 Gemv 在这条路径走 cuBLAS，首次句柄和 workspace 设置也耗时。所以预热名单代表首次成本来源，不能拿来数 JIT 编译次数。

**[L62–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs#L62-L69)**　`COUNT = 17`，`idx` 直接把判别值转为 usize，便于无哈希表索引计数。若把序号存盘，未来在枚举中间插入变体会改变后续映射。

**[L70–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs#L70-L88)**　比对数组和枚举，这版 17 个次序一致。数组长度写死 17 只检查长度，重复一个、漏掉另一个也能编译。可增加按索引遍历验证 `k.idx() == i` 以及 COUNT 相等的回归用例。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`KernelKind::idx` L65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs#L65-L67)

</details>

<details>
<summary>同包文件与测试（1 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cutile-rs/cutile-kernels/src/compat.rs](5300-compat.rs.md)<br>算子迁移要同时保住 Rust 导入与 JIT 路径 | 116 | 7 | 0 |

</details>
