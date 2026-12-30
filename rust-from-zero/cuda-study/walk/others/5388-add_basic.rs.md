# gpu · 这段调用要发多少个逻辑块？

[逐段目录](../README.md) · [`cutile-rs/cutile/tests/gpu/add_basic.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_basic.rs) · 选读 30 / 45 行 · 2 段 · 全文件 2 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_basic.rs) · [决策实验](../../map/decisions.md)

输出每片四个值。长度 32 恰好需要 8 个块，每块从两个输入的同一片读入，计算后写入自己的片。

[地图 03 · 张量与指针](../../map/decisions.md#step-03)　·　[L13–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_basic.rs#L13-L26)　·　[下一处 · 找初始化](../packages/cutile/5338-api.rs.md)

## 选读依据

**[L13–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_basic.rs#L13-L26)**　输入上的 −1 表示运行时维度，输出的常量形状 S 用来选择每次读取的片。块编号取 x 轴，输出分区承担本块写回位置的选择。

**[L29–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_basic.rs#L29-L44)**　初始化、分片、启动、还原视图和拷回通过操作链连接。同步等待后逐元素比较。两个输入都为 1，只验证这类输入会掩盖片次序错误，因此还要看序号输入。
