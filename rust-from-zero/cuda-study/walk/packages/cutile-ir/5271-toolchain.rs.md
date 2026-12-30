# cutile-ir · 能从 CUDA 工具包的版本推断字节码版本吗

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/src/toolchain.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs) · 选读 128 / 633 行 · 2 段 · 全文件 21 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

写入器支持的格式和汇编器能读取的格式都有限。优先取两边支持的最新公共版本，显式指定的版本不允许悄悄降级。

[地图 08 · cuTile 缓存](../../../map/compiler.md#step-08)　·　[L48–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs#L48-L108)　·　[下一处 · 生成读取操作](../cutile-compiler/5166-compile_cuda_tile_op.rs.md)

## 选读依据

**[L48–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs#L48-L108)**　先校验覆盖值，再问 `--list-versions`。对方给出了列表却没有合适交集就报错。没有可用列表，才用代表性模块探测同一个工具。

**[L296–362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs#L296-L362)**　为候选版本各写一份字节码，按顺序试编。正常拒绝可以试下一个。进程无法启动或没有正常退出码时直接报错，避免将工具故障解释成缺少某一版格式。
