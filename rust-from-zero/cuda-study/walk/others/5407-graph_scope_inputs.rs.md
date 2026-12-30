# gpu · 怎样用很小的图检验数据依赖？

[逐段目录](../README.md) · [`cutile-rs/cutile/tests/gpu/graph_scope_inputs.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/graph_scope_inputs.rs) · 选读 29 / 69 行 · 3 段 · 全文件 2 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/graph_scope_inputs.rs) · [决策实验](../../map/decisions.md)

第一个节点生成中间数组，第二个节点通过别名视图读取它。两个输出都在捕获之前准备好，重放后逐项核对。

[地图 14 · 图重放](../../map/decisions.md#step-14)　·　[L38–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/graph_scope_inputs.rs#L38-L46)

## 选读依据

**[L38–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/graph_scope_inputs.rs#L38-L46)**　预分配八个元素的输入与两份独立输出，第二输入由共享所有权持有。录制时只提交用这些既有缓冲区的工作。

**[L48–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/graph_scope_inputs.rs#L48-L56)**　第一节点把序号加一，第二节点从第一份结果构造视图再加序号。视图描述同一份存储，录制本身无须拿到中间的主机值。

**[L58–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/graph_scope_inputs.rs#L58-L68)**　发射并同步后核对两份数组，期望为 `i + 1` 与 `2i + 1`。这个测试检验一次真实的依赖重放，多帧输入变化由独立小程序补测。
