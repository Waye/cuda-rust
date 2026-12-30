# dialect-nvvm · GPU intrinsic 进入 IR 的位置

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-nvvm/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs) · 25 行 · 2 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

NVVM 方言把设备专用操作保存在 IR 中，供后端映射到 GPU intrinsic。完成注册后仍要执行转换。　[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs#L1-L12)

**接着读**　[合法化](../nvvm-transforms/README.md)

## 优化专题

[07 · 异步累加器](../../../map/optimization.md#step-07)　[验值接口](1022-wgmma.rs.md)

[08 · 合并原子加](../../../map/optimization.md#step-08)　[验原子语义](980-atomic.rs.md)

<details>
<summary>文件与研读范围（2 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [ops/wgmma.rs](1022-wgmma.rs.md) | 选读 68 / 1,507 行 | 3 | 49 |
| [ops/atomic.rs](980-atomic.rs.md) | 选读 51 / 829 行 | 2 | 51 |

</details>

<details>
<summary>逐段核对原文（2 段）</summary>

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs#L1-L12)**　说明把它定位到 LLVM NVPTX 后端可识别的 intrinsic。这里暴露 ops，让用户能表示 GPU 语义。单纯构造操作还未生成 PTX。

**[L13–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs#L13-L25)**　`register` 将 nvvm 名加入给定上下文，再调用 ops::register。和 [MIR 注册](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs#L21-L29) 对照，这个入口没再单独登记类型和属性，也没有动态加载编译器 DLL。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`register` L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs#L18-L25)

</details>

<details>
<summary>同包文件与测试（2 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/dialect-nvvm/tests/ops_test/allowlist.rs](1023-allowlist.rs.md)<br>NVVM 操作检查 · 新增指令为什么可能先把清单测红 | 80 | 5 | 1 |
| [cuda-oxide/crates/dialect-nvvm/tests/ops_test/main.rs](1028-main.rs.md)<br>dialect-nvvm · 为什么库内测试显示零项 | 16 | 2 | 0 |

</details>
