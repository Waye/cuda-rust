# cutile-ir · 令牌可以出现在任何输入位置吗？

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/src/verify_target.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/verify_target.rs) · 选读 26 / 842 行 · 2 段 · 全文件 9 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

令牌表达顺序依赖。支持某个操作码的格式仍可能收到不合法的令牌数量、类型或分组。

[地图 12 · 字节码验证](../../../map/optimization.md#step-12)　·　[L569–580](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/verify_target.rs#L569-L580)　·　[下一处 · 辨线格式](5255-opcode.rs.md)

## 选读依据

**[L569–580](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/verify_target.rs#L569-L580)**　GDC 操作和别名围栏都产生一个令牌。前者最多接收一个令牌，后者要求恰好一个。空输入在两者间有不同含义。

**[L693–706](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/verify_target.rs#L693-L706)**　预览调用的输入和结果只允许具体 Tile 或令牌。令牌负责在 IR 中表达依赖，不作为普通值传给外部函数。
