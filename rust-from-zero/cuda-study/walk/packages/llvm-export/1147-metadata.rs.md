# llvm-export · 上限为什么也有三个值？

[逐段目录](../../README.md) · [`cuda-oxide/crates/llvm-export/src/export/metadata.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/metadata.rs) · 选读 69 / 474 行 · 3 段 · 全文件 15 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

注解的键名决定语义。上限表里的两个 1 不能读成 y 与 z 各自必须等于 1。实机的 16×4×1 对照直接区分两种解释。

[地图 01 · 线程块形状](../../../map/decisions.md#step-01)　·　[L128–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/metadata.rs#L128-L150)　·　[下一处 · 对照 MLIR](../cuda-oxide-mlir-export/893-core.rs.md)

## 选读依据

**[L128–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/metadata.rs#L128-L150)**　形状写成三个 `reqntid*` 键，上限写成 `maxntid*` 的数值与两个 1。每一项独立取元数据编号并绑定函数引用，轴的身份来自键名。

**[L152–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/metadata.rs#L152-L171)**　有最少块数时再发出 `minctasm`，最后汇入模块级注解列表。手写 PTX 的对应拼写为 `.minnctapersm`。提示只影响资源规划，不能据此声称实际每个 SM 一定运行了两个块。

**[L409–434](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/metadata.rs#L409-L434)**　测试直接构建已经选定的导出状态，既查三轴、独立提示和编号，也反查没有上限键。这能定位发射层错误，无法替代对两个源属性相互矛盾的测试。
