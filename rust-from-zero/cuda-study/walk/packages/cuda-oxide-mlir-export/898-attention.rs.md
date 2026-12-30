# cuda-oxide-mlir-export · 数学上写成 exp2 就能预测设备结果吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/attention.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/attention.rs) · 选读 56 / 216 行 · 2 段 · 全文件 6 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

近似程度和次正规数处理方式都影响实际指令。标量算例只说明更新公式，不能判断设备会在哪些值上舍入到零。

[地图 15 · 在线 softmax](../../../map/optimization.md#step-15)　·　[L70–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/attention.rs#L70-L104)　·　[下一处 · 验算再计时](../../others/3225-main.rs.md)

## 选读依据

**[L70–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/attention.rs#L70-L104)**　同为 FP32 近似 exp2，保留次正规数与将其冲零分别有不同的指令标识。这里的倒数只接受近似且冲零的组合。

**[L106–126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/attention.rs#L106-L126)**　代码注释记录了固定 CUTLASS 工具链对两种中间表示的降级限制。导出器改用内联指令，选择带或不带 ftz 的版本。不能因为两条指令都求指数就合并两个身份。
