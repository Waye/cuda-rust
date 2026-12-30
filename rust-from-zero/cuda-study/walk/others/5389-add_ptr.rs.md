# gpu · 只传四项，省掉的信息由谁给出？

[逐段目录](../README.md) · [`cutile-rs/cutile/tests/gpu/add_ptr.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_ptr.rs) · 选读 45 / 72 行 · 2 段 · 全文件 3 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_ptr.rs) · [决策实验](../../map/decisions.md)

这个例子把三份一维张量约束成相同长度、步长 1。改变布局后必须重新审视这些前提。

[地图 03 · 张量与指针](../../map/decisions.md#step-03)　·　[L22–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_ptr.rs#L22-L41)　·　[下一处 · 分开证据](../packages/cutile-compiler/5181-dump.rs.md)

## 选读依据

**[L22–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_ptr.rs#L22-L41)**　辅助函数手工从指针创建形状和单位步长。内核按块编号读取两份宽 4 的分区，再按相同编号写回。这里没有为三个输入各自传独立长度。

**[L47–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_ptr.rs#L47-L71)**　调用方保留张量到同步完成。若长度不能被 4 整除，直接拿整数除法得到的块数会漏掉末片。该用例选 32，读回三组值逐项核对，可以分辨不同下标。
