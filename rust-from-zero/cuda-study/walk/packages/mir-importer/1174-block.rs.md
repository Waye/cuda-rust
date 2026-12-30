# mir-importer · 哪一种 panic 可以跳过整块语句

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/block.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs) · 131 行 · 6 段 · 1 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

可达的 panic 块仍要让 GPU 停下。模式匹配成功时，翻译器跳过消息构造，生成带标记的陷阱和终结指令。普通无返回调用还要另查函数身份。

[地图 01 · 分支选择](../../../map/compiler.md#step-01)　·　[L1–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L1-L22)　·　[下一处 · 生成跳转或陷阱](1320-mod.rs.md)

<details>
<summary>逐段核对原文（6 段）</summary>

## 按源码顺序

**[L1–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L1-L22)**　`body` 先建空块，这里填语句与终结指令。跨块的局部值先走共享的局部槽，后续优化才能把合流改写成块参数。

**[L23–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L23-L55)**　该层依赖语句、调试记录和终结指令三条翻译路径。`block_map` 负责跳转目标，`ValueMap` 负责局部值。两种编号不能混用。

**[L56–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L56-L70)**　入口把初始化之后的最后一条操作传给 `prev_op`。其他块从空位置开始，避免把普通语句插到初始存参之前。

**[L71–89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L71-L89)**　遇到符合条件的发散 panic 时直接结束本块。连指针写入也会随消息构造一起省掉，依据是本项目把中止后的内存状态视作未指定。不能把这种处理套到普通 `-> !` 函数上。

**[L90–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L90-L106)**　在每条主语句之前插入该位置的调试记录，再沿 `prev_op` 追加真实操作。对应表先由[函数体入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L2214-L2237)核对块数和每块的语句数。

**[L107–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L107-L131)**　最后一批调试记录位于终结指令之前。`translate_terminator` 接收当前块的实例后继，因而单边的 `SwitchInt` 可以直接变成跳转。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`translate_block` L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L57-L131)

</details>
