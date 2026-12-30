# cutile-ir · 打印指令为什么不能把令牌算作普通实参？

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/src/bytecode/op_writer.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/op_writer.rs) · 选读 86 / 1,594 行 · 4 段 · 全文件 36 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

令牌的存在由标志位声明，实际编号跟在实参组之后。误把它计入实参数会改变读端理解的操作边界。

[地图 12 · 字节码验证](../../../map/optimization.md#step-12)　·　[L37–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/op_writer.rs#L37-L49)　·　[下一处 · 识别占位值](5250-decoder.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L37–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/op_writer.rs#L37-L49)**　先按操作码查版本，再逐个核对属性引入的特性。成功通过两道检查才按操作形式写入字节。

**[L392–411](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/op_writer.rs#L392-L411)**　依次写结果数与类型、令牌标志、格式串、普通实参个数及编号。仅在有令牌时追加它的编号，不再写一组长度。

**[L1366–1396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/op_writer.rs#L1366-L1396)**　预览调用的断言包含常量参数、类型、字符串和操作数编号。13.5 下逐字节比对，13.3 和 13.4 要明确报告版本不足。

**[L1522–1543](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/op_writer.rs#L1522-L1543)**　一项打印值加令牌的测试期望七个字节 `01 00 01 00 01 00 01`。第五个字节的 1 表示一个实参，最后一个 1 则是令牌编号。

</details>
