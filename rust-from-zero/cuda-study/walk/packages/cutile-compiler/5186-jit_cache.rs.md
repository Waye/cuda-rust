# cutile-compiler · 为什么命中键后还要再查条目

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/jit_cache.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs) · 选读 145 / 1,222 行 · 4 段 · 全文件 57 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

键回答是否有对应编译请求，条目检查回答磁盘上的内容能否交给下一步。两者都通过也不保证驱动接受该镜像。

[地图 08 · cuTile 缓存](../../../map/compiler.md#step-08)　·　[L598–634](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L598-L634)　·　[下一处 · 命中与恢复](5180-cuda_tile_runtime_utils.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L598–634](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L598-L634)**　进程内允许替换或关闭存储。关闭磁盘缓存不会清除已加载的函数。想观察第二阶段是否重新汇编，应当绕开更早的[进程缓存](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1175)。

**[L728–765](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L728-L765)**　以实际格式版本、字节码、目标、优化和调试等标志、汇编器身份共同确定键。只有链接 Tile 库时才追加其摘要。源函数名没有作为一个单独字段再加入。

**[L824–850](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L824-L850)**　写入格式头、字节码与载荷摘要、目标和工具信息、编译选项与长度。条目长度有限制，超出表示范围时可放弃本次缓存。

**[L852–894](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L852-L894)**　先检查格式与总长度，再比对请求信息和载荷摘要。截短、有多余尾部或选项不同都会得到 `None`，调用方按未命中处理。

</details>
