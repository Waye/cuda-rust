# cutile-ir · 为什么要单独提供读回器

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs) · 34 行 · 4 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

内存中的 IR 便于构造和验证，序列化字节码才交给外部工具。读回器让格式问题可以在生成设备代码前暴露。　[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs#L1-L13)

**接着读**　[编译器](../cutile-compiler/README.md) → [离线生成](../cutile-compiler/5153-compile_api.rs.md)

## 优化专题

[12 · 字节码验证](../../../map/optimization.md#step-12)　[查值编号](5264-module.rs.md) → [对照版本](5270-requirements.rs.md) → [验操作数](5272-verify_target.rs.md) → [辨线格式](5255-opcode.rs.md) → [查实际字节](5254-op_writer.rs.md) → [识别占位值](5250-decoder.rs.md)

<details>
<summary>文件与研读范围（6 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [ir/module.rs](5264-module.rs.md) | 选读 116 / 486 行 | 4 | 26 |
| [requirements.rs](5270-requirements.rs.md) | 选读 62 / 340 行 | 4 | 5 |
| [verify_target.rs](5272-verify_target.rs.md) | 选读 26 / 842 行 | 2 | 9 |
| [bytecode/opcode.rs](5255-opcode.rs.md) | 选读 54 / 388 行 | 2 | 5 |
| [bytecode/op_writer.rs](5254-op_writer.rs.md) | 选读 86 / 1,594 行 | 4 | 36 |
| [bytecode/decoder.rs](5250-decoder.rs.md) | 选读 94 / 1,040 行 | 4 | 33 |

</details>

## 编译追踪

[08 · cuTile 缓存](../../../map/compiler.md#step-08)　[协商版本](5271-toolchain.rs.md) → [检查能力](5257-capabilities.rs.md) → [写字节码](5256-writer.rs.md)

<details>
<summary>文件与研读范围（3 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [toolchain.rs](5271-toolchain.rs.md) | 选读 128 / 633 行 | 2 | 21 |
| [capabilities.rs](5257-capabilities.rs.md) | 选读 100 / 364 行 | 3 | 11 |
| [bytecode/writer.rs](5256-writer.rs.md) | 选读 111 / 1,655 行 | 3 | 49 |

</details>

<details>
<summary>逐段核对原文（4 段）</summary>

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs#L1-L13)**　目标是写出 `tileiras` 消费的字节码。把内存 IR 和磁盘格式分离之后，构造逻辑可在 Rust 内测试，外部工具再负责设备代码生成。

**[L14–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs#L14-L18)**　builder、bytecode、capabilities、ir 分别提供构造、格式、能力与数据模型。区分 IR 表达能力和具体目标支持度，能解释为什么构造成功后还需要目标验证。

**[L19–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs#L19-L27)**　requirements、toolchain 是 `pub` 加 doc(hidden)，可以跨 crate 使用；verify_target 和 error 模块本身私有。隐藏文档并不会阻止外部编译引用。

**[L28–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs#L28-L34)**　根导出 Error、Result、Module、OpBuilder 及文件和内存两对编解码函数。先写再解可把信息丢失定位在格式层。两个方向共享同一误解时，自身往返仍可能通过，外部消费者是另一项检查。

</details>
