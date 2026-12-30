# nvvm-transforms · 同一输入为何有两套合法化规则

[逐段目录](../../README.md) · [`cuda-oxide/crates/nvvm-transforms/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs) · 49 行 · 4 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

同一段 LLVM 方言可能交给不同版本的消费者。先处理共同的地址空间约束，再按目标选择合法化规则。　[L38–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L38-L49)

**接着读**　[LLVM 属性](../llvm-export/README.md)

## 编译追踪

[05 · 后端选择](../../../map/compiler.md#step-05)　[适配 NVVM](1489-legalize.rs.md)

<details>
<summary>文件与研读范围（1 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [legalize.rs](1489-legalize.rs.md) | 选读 234 / 4,401 行 | 4 | 126 |

</details>

<details>
<summary>逐段核对原文（4 段）</summary>

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L1-L12)**　在 MIR 到 LLVM 的转换之后、打印文本之前，根据后续消费者选择兼容格式。注释区分旧 LLVM 7 形式和现代形式。

**[L13–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L13-L24)**　helpers 和 legalize 私有，入口使用 llvm-export 的 NvvmIrDialect，避免在这里再定义独立的方言编号。

**[L25–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L25-L37)**　两种格式都需要把非内核函数返回的特殊地址空间指针改为 generic，避免函数边界声明不一致。旧格式的某些替换还要求实际硬件能力，故另传 capability，单凭方言枚举不够。

**[L38–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L38-L49)**　`legalize_for_nvvm` 先统一改写指针返回值，失败立即返回。LegacyLlvm7 继续完整旧格式兼容并传入能力值，Modern 也要处理位运算 intrinsic 的整数宽度。这里没有执行链接或验证驱动可运行性。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`legalize_for_nvvm` L38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L38-L49)

</details>
