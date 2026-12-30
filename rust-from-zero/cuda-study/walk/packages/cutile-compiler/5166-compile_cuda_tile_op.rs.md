# cutile-compiler · 带步长的读取如何表示数据与依赖

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compiler/compile_cuda_tile_op.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_cuda_tile_op.rs) · 选读 150 / 4,808 行 · 4 段 · 全文件 46 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

`load_strided_view_tko` 最终生成通用的 `LoadViewTko`。步长视图的类型和参与运算的令牌都要保留，光看操作名无法判断所需版本。

[地图 08 · cuTile 缓存](../../../map/compiler.md#step-08)　·　[L670–696](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_cuda_tile_op.rs#L670-L696)　·　[下一处 · 完成模块](5156-_function.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L670–696](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_cuda_tile_op.rs#L670-L696)**　构造视图、读取聚散视图和读取步长视图由不同分支处理。这里跟进最后一条读取路径。

**[L4392–4439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_cuda_tile_op.rs#L4392-L4439)**　从推断的返回元组分别取出数据块和令牌类型，再求视图的 IR 值。缺少推断结果时要求调用者给出类型标注。

**[L4441–4477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_cuda_tile_op.rs#L4441-L4477)**　将索引拆成一维值列表，拒绝嵌套数组。最后的令牌必须已有明确的 SSA 值，以便后续操作能表达先后依赖。

**[L4479–4516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_cuda_tile_op.rs#L4479-L4516)**　操作数按视图、各维索引、令牌排列，记录各组长度 `[1, 维数, 1]`。结果同时返回数据和新令牌。仅非 Weak 顺序附加内存作用域。

</details>
