# mir-importer · 查表时该不该保留包名前缀？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/cute/registry.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/registry.rs) · 选读 48 / 876 行 · 3 段 · 全文件 4 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

完整表项保存包名，供外部判断路径的辅助函数则收以双冒号开头的包内路径。两处参数格式不同。

[地图 04 · 识别真实定义](../../../map/optimization.md#step-04)　·　[L190–201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/registry.rs#L190-L201)　·　[下一处 · 决定分派](1179-dispatch.rs.md)

## 选读依据

**[L190–201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/registry.rs#L190-L201)**　比较前只从表项剥去 `cute_rs`。注释举例的模块名与当前 TMA 表项不同，具体拼写以注册表和测试为准。

**[L704–713](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/registry.rs#L704-L713)**　`copy_tma_2d` 和反向的 `copy_tma_s2g_2d` 都在 `nvgpu::cpasync` 下，泛型都是两个类型，靠完整路径区分方向。

**[L835–860](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/registry.rs#L835-L860)**　测试同时拒绝旧别名、带包名前缀和遗漏开头双冒号的写法。照搬终端显示名会造成漏认。
