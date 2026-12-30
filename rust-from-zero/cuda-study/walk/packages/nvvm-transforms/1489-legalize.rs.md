# nvvm-transforms · 同一份 LLVM 表示为什么不能直接交给所有 NVVM

[逐段目录](../../README.md) · [`cuda-oxide/crates/nvvm-transforms/src/legalize.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs) · 选读 234 / 4,401 行 · 4 段 · 全文件 126 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

[公共入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs#L25-L49)先统一特殊地址空间的指针返回，再按方言分流。旧方言需要更多替换，现代方言仍有位操作宽度限制。

[地图 05 · 后端选择](../../../map/compiler.md#step-05)　·　[L50–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L50-L87)　·　[下一处 · 导出 LLVM](../llvm-export/1149-module.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L50–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L50-L87)**　旧方言在这一轮改写前遍历整个模块，检查半精度、操作和原子语义。部分带作用域的原子操作需要内联 PTX 来保留顺序，硬件能力不够就失败。

**[L88–152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L88-L152)**　按已通过的检查改写原子操作和取负等操作，处理已知直接调用，清理过期声明。最后再核对结果是否落在旧方言可接受的子集。

**[L154–214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L154-L214)**　现代分支只在这一步处理受限制的位操作。先验全部候选，改写后重扫模块，发现残留调用即报错。

**[L216–285](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L216-L285)**　两条路线共用的返回值处理只改能控制两端的非内核定义。共享地址指针在此布局下为 32 位，旧签名可能与 64 位返回槽不符。改成通用指针并在调用处转回。若函数地址被取走，就无法保证间接调用者也能改签名。

</details>
