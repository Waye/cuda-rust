# oxide-tilebc · 用另一份实现读取生产者输出

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tilebc/tests/disasm.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/tests/disasm.rs) · 166 行 · 5 段 · 7 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/tests/disasm.rs#L1-L32)**　测试必须显式设置 OXIDE_TILEBC_TILEIRDISASM，本机另将 OXIDE_TILEBC_BYTECODE_VERSION 指定为 13.5。没有前者时两项都会提前返回，后者不能解析时默认 13.6。

**[L33–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/tests/disasm.rs#L33-L51)**　decode 以进程 id 和用例名区分临时文件，传入 --preview=simt，记录 stdout 和 stderr，并对工具状态断言。由工具接受才能检查协议两端的理解。

**[L52–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/tests/disasm.rs#L52-L92)**　scalar 构造单个 f32 参数。exports 建立普通标量输出、warp 协作输出、单次处理四项的 inout 三个对照，保持逻辑长度 128 不变。

**[L93–118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/tests/disasm.rs#L93-L118)**　静态测试既检查接口中有固定 128 项 ReLU，又在实现中找 4 组、每组 32 lane 的映射。两边都必须成功反汇编。

**[L119–166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/tests/disasm.rs#L119-L166)**　动态测试把同组说明按参数化形式编码。检查声明的 N 确实传到实现，并分别查普通、warp 和四项片段的 stride、同步标记。它验证字节码可读，尚不验证任意 N 都合法。
