# cuda-device · Rust 借用结束后硬件也结束了吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-device/src/wgmma.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wgmma.rs) · 选读 41 / 404 行 · 2 段 · 全文件 9 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

一次异步调用返回时，设备仍可能修改累加值。普通读写须等到整个区域最后的零深度等待返回。

[地图 07 · 异步累加器](../../../map/optimization.md#step-07)　·　[L92–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wgmma.rs#L92-L106)　·　[下一处 · 导入指针](../mir-importer/1319-wgmma.rs.md)

## 选读依据

**[L92–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wgmma.rs#L92-L106)**　规范计数循环可把一次装入和写回跨越整个循环。部分等待的直线路径要求静态深度 1 到 7 及恰好 N+1 个槽。不能把 BF16 的这套能力套到所有变体上。

**[L229–254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wgmma.rs#L229-L254)**　m64n64k16 的接口用可变数组引用和两个共享描述符。执行条件还包括 warpgroup 全体参与及目标架构支持，Rust 类型只表达了其中一部分。
