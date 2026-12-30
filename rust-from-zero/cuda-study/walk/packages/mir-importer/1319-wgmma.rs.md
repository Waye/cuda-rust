# mir-importer · 导入时为什么还看不到 32 个返回值？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/wgmma.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/wgmma.rs) · 选读 82 / 483 行 · 3 段 · 全文件 10 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

导入器先保存一次调用的累加地址和两个描述符。要确定哪些写回可以合并，还要看到后面的提交与等待。

[地图 07 · 异步累加器](../../../map/optimization.md#step-07)　·　[L140–180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/wgmma.rs#L140-L180)　·　[下一处 · 证明轮转](../mir-lower/1446-wgmma_deferred_accumulator.rs.md)

## 选读依据

**[L140–180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/wgmma.rs#L140-L180)**　要求三个实参，依次翻译累加指针和 A、B 描述符，并沿用上一项的插入位置，保留求值顺序。

**[L182–199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/wgmma.rs#L182-L199)**　新操作放在参数求值之后，再连回正常后继。缺失后继会被拒绝。

**[L219–241](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/wgmma.rs#L219-L241)**　BF16 这一项用指针形式创建无 SSA 结果的操作。后续融合阶段才有机会把一段指针更新整体改写成值输入与输出。
