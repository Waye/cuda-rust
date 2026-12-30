# cutile-ir · 同一版格式如何区分预览功能

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/src/bytecode/writer.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs) · 选读 111 / 1,655 行 · 3 段 · 全文件 49 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

先决定基本版本，再由模块实际使用的操作决定是否写预览标记。预扫描让后面的各个区段可以通过编号相互引用。

[地图 08 · cuTile 缓存](../../../map/compiler.md#step-08)　·　[L44–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs#L44-L76)　·　[下一处 · 核对缓存键](../cutile-compiler/5186-jit_cache.rs.md)

## 选读依据

**[L44–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs#L44-L76)**　去掉入参的预览位后检查最低版本和受支持列表，询问模块是否真正使用预览操作，再创建本轮的编号表。

**[L77–136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs#L77-L136)**　预先登记类型、字符串和常量，核对函数区域版本。依次写头、全局量、函数、常量、调试、类型和字符串等区段。生产者字段按需写入，最后才写结束标记。

**[L138–155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs#L138-L155)**　同一个 return 在不同区域也有不同规则。for 内直接拒绝，在其他循环中则检查该能力的最低版本。只遍历顶层操作无法覆盖这些情况。
