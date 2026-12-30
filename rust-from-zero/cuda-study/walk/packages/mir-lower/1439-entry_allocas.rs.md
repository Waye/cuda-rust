# mir-lower · 循环里的栈槽何时能提到入口

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/entry_allocas.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs) · 153 行 · 6 段 · 3 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

分配提到入口后，初始化仍留在原来的分支。循环中复用一块存储会改变逐次分配的地址身份，必须先证明这一差异不可观察。

[地图 03 · 消除局部槽](../../../map/compiler.md#step-03)　·　[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L1-L17)

<details>
<summary>逐段核对原文（6 段）</summary>

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L1-L17)**　函数序言可能让原来的 `bb0` 退居第二个块。大小固定的 `alloca` 一旦留在那里，也会阻碍后端把它当成静态栈槽。[调用顺序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L436-L456)安排在清除死块和拆分合流参数之后。

**[L18–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L18-L48)**　先收集 LLVM 函数再逐个处理。每个函数独立寻找真正入口，局部存储不跨函数移动。

**[L49–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L49-L83)**　只收集入口外、元素数量由整型常量直接提供的分配。动态数量留在原处，入口已就位的分配也无需移动。

**[L84–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L84-L98)**　用强连通分量识别循环。入口在环中则整函数放弃。非循环块最多执行一次，循环块则必须额外证明仅供本地临时读写。

**[L99–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L99-L122)**　在入口重建数量常量，避免引用仅在条件块定义的值。移动原分配以保留对齐、位置与调试信息，存储和生命周期操作留在原处。

**[L123–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L123-L153)**　沿指针偏移和转换追踪所有用途，只放行作为读写地址的终点。把指针作为值写出、比较、传参或返回都可能暴露地址身份，因此拒绝跨轮复用。

</details>

<details>
<summary>按函数名查定义（3 项）</summary>

## 直接查定义

[`hoist_fixed_allocas` L36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L36-L47) · [`hoist_function_allocas` L52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L52-L121) · [`pointer_is_local_scratch` L126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L126-L153)

</details>
