# mir-importer · 有两个类型实参就能生成 TMA 吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs) · 选读 56 / 818 行 · 2 段 · 全文件 27 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

导入器还要读出元素字节数和共享布局，借布局库推导 swizzle 相位要求。得到的是地址必须满足的条件。

[地图 04 · 识别真实定义](../../../map/optimization.md#step-04)　·　[L604–637](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L604-L637)　·　[下一处 · 建立视图](1180-emit.rs.md)

## 选读依据

**[L604–637](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L604-L637)**　解出静态类型后调用布局库，布局不支持或对齐值无法表示时返回错误。主机创建描述符时还有独立检查。

**[L797–818](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L797-L818)**　用例中的 128×64 单字节重排布局要求 512 字节对齐，1×256 的双字节无重排布局只要求 16。元素较宽并不必然要求更高的基址对齐。
