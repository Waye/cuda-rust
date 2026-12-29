# oxide-tile-provider · 汇编器怎样按需索取实现

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md) · 59 行 · 7 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L1-L12)**　动态库在编译 Tile 内核的宿主进程里回答查询。静态形式预先给出实现，动态形式可以等调用站点具体化之后再做选择。

**[L13–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L13-L21)**　顺序从协商版本、给出实现目录、候选排序、实例化到释放。排名全给 0，意味着当前实现没有内含按性能筛选的策略。

**[L22–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L22-L25)**　FFI 布局由 sys 层处理。静态与动态都用同一套 tilebc 模型，限制两种路径对参数访问和元素数量的解释分歧。

**[L26–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L26-L40)**　示例嵌入已生成的 LTOIR 和 sm_120。另一路 [自动生成项目](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L81-L97) 嵌入 NVVM IR，可以等实例化时为符号生成包装。两条路径的能力不同。

**[L41–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L41-L44)**　这里的字节码版本来自打包工具认可的最新版本，不等于 provider ABI 的 0.0.1。

**[L45–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L45-L53)**　未识别的声明应允许其他来源提供。文档的符号和架构限制描述已编译 LTOIR 路径，[两种 payload](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L12-L30) 中的 NVVM 路径还可以现场编译。

**[L54–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L54-L59)**　指针及字节缓冲有配对的释放函数，外部调用方不应自行选择分配器。共享状态、线程安全与 panic 隔离都是 FFI 的边界责任，日志能用于定位在哪轮查询失去候选。
