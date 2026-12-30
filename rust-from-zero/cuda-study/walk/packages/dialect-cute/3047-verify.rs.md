# dialect-cute · 验证器能证明两边都结束了吗？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/verify.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/verify.rs) · 选读 114 / 199 行 · 4 段 · 全文件 3 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

函数级检查能确认所需操作存在、静态计划一致。动态相位、线程选择和指针关系仍靠调用前提保证。

[地图 03 · 张量内存寿命](../../../map/optimization.md#step-03)　·　[L22–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/verify.rs#L22-L46)　·　[下一处 · 拆开许可](../cuda-oxide-mlir-export/879-sm100.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L22–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/verify.rs#L22-L46)**　仅在存在对应 MMA 时进入检查。读取 CTM 列数时只识别直接定义的 MIR 整数字面量，宽度最多 64 位。

**[L53–85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/verify.rs#L53-L85)**　分配与释放可以分别由 CuTe 标记或对应的 group 2 操作提供。使用 CTM 分配还要出现许可交还。只有能读到列数时才比较容量，未知值在此处得不到相等证明。

**[L86–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/verify.rs#L86-L108)**　逐项查找输入流水线、累加器、尾处理和存储操作。找到释放操作只能证明它存在，无法保证所有执行路径都在正确时刻走到它。

**[L134–166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/verify.rs#L134-L166)**　CuTe 的列数和组大小直接来自计划。输入流水线核对总字节数，累加器流水线核对 8 次消费到达，每个 CTA 四个 warp。

</details>
