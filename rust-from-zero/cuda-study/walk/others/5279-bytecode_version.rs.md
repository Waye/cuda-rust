# tests · 什么时候连一份字节码也写不出来？

[逐段目录](../README.md) · [`cutile-rs/cutile-ir/tests/bytecode_version.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_version.rs) · 选读 56 / 205 行 · 3 段 · 全文件 12 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_version.rs) · [决策实验](../../map/decisions.md)

在没有其他运算干扰的入口上只附加工作 warp。这样能让写入器的版本门槛和前端限制分别显现。

[地图 13 · 工作线程束](../../map/decisions.md#step-13)　·　[L21–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_version.rs#L21-L37)　·　[下一处 · 查版本特例](5274-bytecode_13_4.rs.md)

## 选读依据

**[L21–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_version.rs#L21-L37)**　构造没有参数、只有返回指令的入口，保留有效的函数签名和区域。没有任何矩阵操作引入额外的架构要求。

**[L39–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_version.rs#L39-L55)**　在入口上为 sm_120 追加提示字典。测试显式创建结构化属性，因此无需通过 Rust 宏解析。

**[L140–161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/tests/bytecode_version.rs#L140-L161)**　相同的 4 在 13.2 写入失败且诊断点明最低版本，在 13.3 写入成功。这条基线只证明字段可表达。
