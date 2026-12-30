# tests · 为什么升级字节码有时会缩小允许值域？

[逐段目录](../README.md) · [`cutile-rs/cutile-ir/tests/bytecode_13_4.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_13_4.rs) · 选读 33 / 226 行 · 3 段 · 全文件 10 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_13_4.rs) · [决策实验](../../map/decisions.md)

本例先增加字段，随后一个版本收紧范围，下一个版本又恢复。单查最小版本不能识别中间的例外。

[地图 13 · 工作线程束](../../map/decisions.md#step-13)　·　[L191–204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_13_4.rs#L191-L204)　·　[下一处 · 对照驻留条件](5468-tile_ir_13_5.rs.md)

## 选读依据

**[L191–204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_13_4.rs#L191-L204)**　给空入口增加一个可替换的整数值，目标始终为 sm_120，避免把硬件切换和格式切换混在同一次对照中。

**[L207–216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_13_4.rs#L207-L216)**　同一份数值 16 在 13.3 被接受，在 13.4 触发值域错误。调用的是目标能力校验，和独立写出字节是两条可分别测试的路径。

**[L218–226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_13_4.rs#L218-L226)**　13.5 对六个二的幂分别测试成功，同时拒绝 3。恢复的是一组离散值，仍然不能在 1 到 32 之间任意选择。
