# mir-importer · 同样大小、同样字节的提升常量何时不能共享？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/rvalue/promoted.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/promoted.rs) · 选读 67 / 1,721 行 · 2 段 · 全文件 27 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

提升对象用内容构造键，必须把指针身份和对齐也纳入内容。

[地图 17 · 指针重定位](../../../map/decisions.md#step-17)　·　[L916–952](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/promoted.rs#L916-L952)　·　[下一处 · 还原存储布局](../mir-lower/1412-device_global.rs.md)

## 选读依据

**[L916–952](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/promoted.rs#L916-L952)**　序列化完整的重定位集合，与类型文本、字节和对齐一起编码。分段注明长度，区分相同字节串的不同解释。

**[L1691–1720](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/promoted.rs#L1691-L1720)**　固定八个零字节，分别只改目标键、只把对齐从 8 改到 16。两次都要求键不同，隔离了普通数值测试不容易发现的错误复用。
