# 泛型内核库 · 类型实参和常量实参由谁决定

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs) · 73 行 · 7 段 · 5 个 Rust 函数或声明

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs#L1-L13)**　库导出带 kernel 标记的泛型函数。当前例子让应用端提供具体实参，设备代码在实例化处生成。库声明一个名字不等于已经有对应的可装载符号。

**[L14–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs#L14-L19)**　`cuda_module` 同时看见四个内核和普通辅助函数，统一组织导入与启动接口。Mul、Add 的 Output 都限制为 T，便于复用相同元素类型的缓冲区。

**[L20–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs#L20-L32)**　`scale<T>` 先取 ThreadIndex 和数值下标，成功取得输出槽后再读输入乘系数。系数作为运行参数，替换系数不需要换泛型实例。

**[L33–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs#L33-L42)**　`add<T>` 改为两个输入并把约束换成 Add，既检验切片参数数量也检验具体类型对加法实现的选择。

**[L43–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs#L43-L52)**　`add_const<VALUE>` 把加数提升为 const 泛型，启动时不传这个标量。两个不同 VALUE 对应不同实例，命名若只含类型就会发生碰撞。

**[L53–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs#L53-L59)**　`device_helper` 提供普通可内联的乘法。它可能作为设备可达依赖出现，自身没有主机启动入口。

**[L60–73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/kernel-lib/src/lib.rs#L60-L73)**　`scale_with_helper` 保留相同读写和计算，只把乘法移到 helper。对照 `scale`，若只有这一项失败，应向跨包辅助函数的可见性和收集路径排查。
