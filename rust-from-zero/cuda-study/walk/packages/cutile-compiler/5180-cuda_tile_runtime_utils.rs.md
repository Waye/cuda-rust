# cutile-compiler · 校验失败与驱动拒绝为什么走两条重编译路径

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs) · 选读 249 / 2,435 行 · 5 段 · 全文件 101 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

读缓存时就发现坏条目，正常重编译后可回填。已交给驱动再被拒绝，则从原存储移除该键，直接调用汇编器，防止取回同一份结果。

[地图 08 · cuTile 缓存](../../../map/compiler.md#step-08)　·　[L595–633](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L595-L633)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L595–633](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L595-L633)**　先检查定义对使用点的支配关系和字节码编号，再按选定版本写入字节。只有请求调试转储时才渲染整份 IR 文本或解码字节码。

**[L972–1001](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L972-L1001)**　受控编译和普通编译使用同一组已选参数，包括工具路径、字节码版本和目标。无需在写完字节码后再次协商版本。

**[L1013–1079](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1013-L1079)**　未安装存储就直接汇编。命中后要解码验证，成功时连同存储对象和键一起返回，以便精确清除。读取失败或条目不匹配都可以重新编译。

**[L1081–1112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1081-L1112)**　重新汇编后复查所链接库是否在编译期间被更换。若有变化，返回结果但不按旧键写回。缓存写入失败也不会抹掉已经取得的编译结果。

**[L1114–1194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1114-L1194)**　即使删除失败，恢复函数也直接走汇编器。[装载端](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L951-L1006)只对磁盘来源的模块装载失败重试一次。新编译的模块装载失败、或装载后找不到入口，都直接报错。[本次网格与视图检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1338-L1365)仍由启动路径执行。

</details>
