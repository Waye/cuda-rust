# oxide-tile-provider · 一份代码缓冲为什么要带两张名字表

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider/src/module.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs) · 176 行 · 9 段 · 3 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

一张表列出代码缓冲区提供的符号，另一张表把调用点映射到符号。多个调用点因此能共用一份设备代码。　[L1–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L1-L29)

<details>
<summary>逐段核对原文（9 段）</summary>

## 按源码顺序

**[L1–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L1-L29)**　`CodeBufferSpec` 是 Rust 侧用于构造模块的输入，一个诊断名、一份字节、格式及提供的全部符号。调用点到符号的映射另传，因为多个调用可以共用同一实现。

**[L30–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L30-L41)**　`ModuleStorage` 同样依赖 repr(C) 第一字段。data 持有机器相关载荷，strings 持有名字，symbol_views 持有每个缓冲的数组，buffers 与 call_symbols 持有顶层两张表，只有外层 module 供对端读取。

**[L42–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L42-L52)**　`build` 接受两个 Vec，按缓冲数预留。注释要求每个调用符号都存在于某份缓冲，构造器本身没有执行集合相等检查。调用侧应先保证这个关系。

**[L53–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L53-L66)**　把诊断名和每个符号转成 Box<str>，同时保存视图。就算外层 strings 扩容，既有 Box 指向的文本仍在原来的堆位置。把 String 放在栈上再只交出临时地址会破坏这个前提。

**[L67–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L67-L82)**　取 bytes 的地址与长度并附上符号视图。随后移动的是内层 Vec 的控制字段，元素内存不因移动改变。完成后不得再对已借出地址的内层数组作可能重分配的追加。

**[L83–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L83-L94)**　将每个调用序号及最终链接名变成独立记录，重复名称可以出现在多个调用记录中。它们同样由模块的字符串池保活。

**[L95–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L95-L121)**　顶层 C 记录仅放两对指针与长度，空数组给 null。把它和前述所有 owner 一起 Box 化，返回首字段地址。这个构造顺序使对端不必逐个理解 Rust 的不同分配。

**[L122–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L122-L135)**　`free` 空指针直接返回，非空指针还原整个拥有者。释放之后从内部取得的任一符号、缓冲或字节视图都会失效。

**[L136–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L136-L176)**　往返用例只给一份三字节 LTOIR 夹具，列两个符号，三个调用。前两个调用共用 relu，最后一个用 warp_sum。检查长度、内容、名字和索引后回收，不把测试字节当成真实的可链接代码。

</details>
