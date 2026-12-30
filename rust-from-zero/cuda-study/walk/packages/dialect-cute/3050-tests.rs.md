# dialect-cute · 测试怎样隔离角色和地址空间错误？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/ops/tests.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/tests.rs) · 选读 89 / 789 行 · 3 段 · 全文件 22 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

用同一组合法输入作基准，每次只改变一个类型条件。通过这些测试只能确认静态拒绝路径。

[地图 20 · 片段顺序](../../../map/decisions.md#step-20)　·　[L37–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/tests.rs#L37-L75)　·　[下一处 · 核算线程地址](../cuda-oxide-mlir-export/867-ldmatrix.rs.md)

## 选读依据

**[L37–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/tests.rs#L37-L75)**　按角色选择两个或四个字的槽，统一采用 64×64 的重排布局。通过形参分别构造错误元素、行列宽度、线程编号或只读的槽。

**[L80–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/tests.rs#L80-L94)**　四种角色分别与共享、通用两种空间组合，验证所有八种合法搭配。

**[L98–132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/tests.rs#L98-L132)**　K 主序 B 对单独检查五种错误输入并拒绝全局指针。使用共享读取指令之前需要先把全局数据搬入共享区。
