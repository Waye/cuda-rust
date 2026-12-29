# 跨包闭包 · 设备收集不能假定每个 DefId 有名字

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/helper-lib/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/helper-lib/src/lib.rs) · 48 行 · 4 段 · 3 个 Rust 函数或声明

## 按源码顺序

**[L1–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/helper-lib/src/lib.rs#L1-L22)**　依赖里的闭包用作可调用 trait 的接收者。旧的检查对候选一律索取名字，匿名闭包没有普通 item_name。放到外部 crate 是复现要点，因为本地项会提前返回。

**[L23–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/helper-lib/src/lib.rs#L23-L31)**　`apply<F: FnOnce()>` 刻意禁止内联。即使函数体只有 `f()`，这一帧也能迫使收集器追到具体闭包，避免优化把回归条件消掉。

**[L32–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/helper-lib/src/lib.rs#L32-L42)**　`gated_load` 同时检查 keep 和下标，再把捕获的切片与索引传给闭包。失败走 None，成功才有读取。

**[L43–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/helper-lib/src/lib.rs#L43-L48)**　`double_even` 先做回绕乘二，再以 `bool::then` 和嵌套 move 闭包传递结果。两种表面写法都要求外部匿名接收者可被处理，避免为单一组合器打补丁。
