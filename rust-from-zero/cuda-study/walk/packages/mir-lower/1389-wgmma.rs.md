# mir-lower · 最终的零深度等待藏在哪里？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/intrinsics/wgmma.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/wgmma.rs) · 选读 104 / 1,178 行 · 4 段 · 全文件 43 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

同一段内联汇编持有累加输入和输出。它先生成节流用的部分等待，收尾再排空，因而外部代码无法插到两者之间取结果。

[地图 07 · 异步累加器](../../../map/optimization.md#step-07)　·　[L90–117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/wgmma.rs#L90-L117)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L90–117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/wgmma.rs#L90-L117)**　保留指针形式的线性回退路径用显式加载和存储。加载在 fence 之前，所有存储都在零深度等待之后。

**[L312–345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/wgmma.rs#L312-L345)**　直线值模板按组号取模选择 32 个累加值，按组号顺序取两个描述符。从填满槽的提交开始逐组等待，最后无条件追加零深度等待。

**[L347–353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/wgmma.rs#L347-L353)**　每个 f32 输出对应一个编号相同的输入约束，描述符使用 64 位约束，还声明内存影响。实际物理寄存器分配由后端决定。

**[L1143–1177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/wgmma.rs#L1143-L1177)**　两槽四组的断言逐项数指令并检查 64 个浮点输出和 8 个描述符。模板内部没有显式浮点装载或存储，这不保证最终机器码完全没有溢出写回。

</details>
