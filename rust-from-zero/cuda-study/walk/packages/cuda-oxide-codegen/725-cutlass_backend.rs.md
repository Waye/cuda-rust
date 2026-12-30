# cuda-oxide-codegen · 同样是 !llvm.ptr，怎么知道应占几字节？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs) · 选读 231 / 1,681 行 · 6 段 · 全文件 50 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

先用完整签名计算预期值，再按序号对照实际参数记录。主机对象、设备目标、内核代码和参数布局都通过检查后才发布。

[地图 05 · 按值传描述符](../../../map/optimization.md#step-05)　·　[L126–151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L126-L151)　·　[下一处 · 手算偏移](835-grid_constant.rs.md)

<details>
<summary>展开关键代码与边界（6 段）</summary>

## 选读依据

**[L126–151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L126-L151)**　普通指针占 8 字节，按值参数沿用自身大小和对齐。两种参数的空间码分别为 5 和 0，这是镜像记录中的编码。

**[L198–225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L198-L225)**　从送交编译的同一份 MLIR 解析预期 ABI。可先输出 MLIR 方便定位失败阶段，最终 cubin 要等提取验证通过才原子发布。

**[L353–402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L353-L402)**　有属性的指针只接受完整的三项约定。字节数组非空且不超过 0x3fff 字节，对齐为二次幂。空属性的普通指针按全局指针处理。

**[L483–549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L483-L549)**　检查主机 ELF 类型与架构，找到唯一定义且非空的 `kernels_binary` 数据符号。按所在节切出字节，再区分直接 cubin 与 fatbinary。

**[L756–772](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L756-L772)**　除了目标记录，每个预期入口还要有非空代码节和对应参数节。仅凭同名符号无法确定可以启动。

**[L885–927](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L885-L927)**　按参数序号向上对齐，逐项检查偏移、大小和空间码，最后核对总大小。只有零参数入口允许省略整块参数大小。

</details>
