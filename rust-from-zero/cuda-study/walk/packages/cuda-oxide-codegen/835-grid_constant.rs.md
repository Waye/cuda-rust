# cuda-oxide-codegen · 漏掉填充字节会在哪里被发现？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/tests/cutlass/grid_constant.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/tests/cutlass/grid_constant.rs) · 选读 81 / 190 行 · 3 段 · 全文件 8 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

样例把两份 128 字节描述符放在 8 字节标量之后。第一个描述符前有 56 字节填充，单纯把所有参数大小相加会少算。

[地图 05 · 按值传描述符](../../../map/optimization.md#step-05)　·　[L35–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/tests/cutlass/grid_constant.rs#L35-L59)

## 选读依据

**[L35–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/tests/cutlass/grid_constant.rs#L35-L59)**　同一条函数签名里两个指针分别解析成按值描述符和普通全局指针。单位属性省略值或显式写 unit 均可。

**[L61–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/tests/cutlass/grid_constant.rs#L61-L86)**　分别破坏字节数组、属性数、对齐和参数位置，反例都要求拒绝解析。格式信息不全时不能靠猜测继续。

**[L105–134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/tests/cutlass/grid_constant.rs#L105-L134)**　五项的结束位置为 336。测试再分别改首个描述符的偏移、大小和空间码，也单独把总长改成 280，覆盖字段与总量两类错误。
