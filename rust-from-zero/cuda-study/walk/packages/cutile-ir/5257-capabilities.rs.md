# cutile-ir · 同一个操作码为什么有时需要更高的版本

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/src/capabilities.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs) · 选读 100 / 364 行 · 3 段 · 全文件 11 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

操作码、类型、属性和目标架构都有约束。通用读取只要接收了步长视图，就要满足该视图的最低格式要求。

[地图 08 · cuTile 缓存](../../../map/compiler.md#step-08)　·　[L105–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L105-L139)　·　[下一处 · 写字节码](5256-writer.rs.md)

## 选读依据

**[L105–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L105-L139)**　先检查类型形状，再递归核对元素和附加属性。`StridedView` 也会检查视图自身的[版本要求](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/requirements.rs#L104-L111)，因此这里至少需要 Tile IR 13.3。

**[L141–187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L141-L187)**　先确认目标架构属于支持范围且格式够新，再检查全局量与所有入口。升级 GPU 无法代替升级字节码格式。

**[L189–206](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L189-L206)**　每个操作先查操作码的要求，然后检查结果和操作数的类型。因此即使只有输入携带较新的视图形状，也不能绕过前一层规则。
