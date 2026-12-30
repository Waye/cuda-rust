# dialect-cute · 把两次复制放在互斥分支也能相加吗？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs) · 选读 67 / 623 行 · 3 段 · 全文件 9 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

验证器先把所有直接使用者的字节相加，再要求每次复制都支配游标推进。两条分支各自搬一半、汇合后推进，会在第二关被拒绝。

[地图 01 · 两圈屏障](../../../map/optimization.md#step-01)　·　[L128–165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L128-L165)　·　[下一处 · 分两圈](../cuda-oxide-mlir-export/875-sm120.rs.md)

## 选读依据

**[L128–165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L128-L165)**　逐个检查使用者的操作码和操作数位置，按操作去重。无使用者、取不到静态字节数或 `u64` 累加溢出都会报错。

**[L486–498](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L486-L498)**　按游标来源归集事件。把流水线的固定承诺扩宽后与真实总量做相等比较，超报和少报都不接受。

**[L553–568](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L553-L568)**　除生产者自身的事件顺序，还逐份检查 `expect_tx` 支配复制、复制支配推进。只比较文本先后或整个函数的总字节数都会漏掉条件分支。
