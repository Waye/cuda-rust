# dialect-mir · 跳转被合并，检查还在吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-mir/src/ops/control_flow.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/control_flow.rs) · 选读 51 / 564 行 · 2 段 · 全文件 28 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

Rust MIR 的断言终结符在这里拆成一个有副作用的检查和一个普通跳转。检查通过才继续执行，失败必须陷入终止路径。

[地图 17 · 保留断言](../../../map/optimization.md#step-17)　·　[L365–387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/control_flow.rs#L365-L387)　·　[下一处 · 配对访问](../lean-exporter/1133-program.rs.md)

## 选读依据

**[L365–387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/control_flow.rs#L365-L387)**　操作没有返回值，也不负责选择下一块。这样通用控制流简化可以消掉多余的 goto，而不会连带丢掉失败行为。对照[导入时的发射顺序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/mod.rs#L486-L499)。

**[L405–432](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/control_flow.rs#L405-L432)**　本地验证只接收一个 i1，且不允许带后继块。若把整数长度直接当条件，或仍按旧的终结符形式传入跳转目标，就会报错。
