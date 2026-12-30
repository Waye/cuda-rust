# cuda-host · 长度为零和类型大小为零有什么区别

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-host/src/launch.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs) · 选读 194 / 1,230 行 · 5 段 · 全文件 75 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

零大小标量会被省略，切片的两个物理参数仍需保留。即使分配为零字节，类型化入口仍向设备提供一个非空且满足元素对齐的指针值。

[地图 07 · 主机传参](../../../map/compiler.md#step-07)　·　[L199–215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L199-L215)　·　[下一处 · 对照启动宏](../cuda-macros/493-launch.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L199–215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L199-L215)**　标量通常把自身存储的地址加入 `kernelParams`。对于大小为零的闭包等值，设备没有对应的 `.param`，故不加占位槽，避免挤错后续参数。

**[L217–246](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L217-L246)**　长度为零或元素类型为零大小时，把 `align_of::<T>()` 本身用作启动包中的地址值。原缓冲区没有被改写，也没有新分配。其他情况按实际地址检查非空与对齐。

**[L248–308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L248-L308)**　只读与可写设备缓冲区共用上述规范化，再依次写入设备指针值与 u64 元素数的主机地址。`DisjointSlice` 共享传参格式，[引用属性的证明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L486-L524)仍单独进行。

**[L428–443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L428-L443)**　运行时行宽视图额外推入 u32 行宽。整行宽度与总元素数描述不同信息，二者都要与设备端解包位置一致。

**[L1161–1230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L1161-L1230)**　用数值模拟地址就能验证这些规则。测试同时覆盖空切片、非空空指针、超对齐、零大小元素和指针在前长度在后的次序，无需分配设备内存。

</details>
