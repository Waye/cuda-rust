# iket-lower · 从事件名走到物理插桩之前

[逐段目录](../../README.md) · [`cuda-oxide/crates/iket-lower/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/lib.rs) · 30 行 · 3 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

先把事件名和位置元数据关联起来，再选择物理记录方式。这样可以在不改变事件含义的情况下更换插桩方案。　[L17–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/lib.rs#L17-L21)

<details>
<summary>逐段核对原文（3 段）</summary>

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/lib.rs#L1-L16)**　模块依次提供事件名、元数据、方法、物理占位和计划。文档仍用 eventual 描述完整降低过程，看到这些入口不能断言已具备完整运行时采集。

**[L17–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/lib.rs#L17-L21)**　event_name 将名称编码与名字表放在一起。metadata 暴露位置、范围、对象编码和 fnv1a_32。设备上的紧凑记录需要主机能解码的附加信息。

**[L22–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/lib.rs#L22-L30)**　method 提供兼容配置与策略选择。physical 负责占位 PTX、共享地址模式和 ABI 错误。plan 决定操作组合。把方法不合适和编码不合法分成不同错误，有助于定位在哪一步停止。

</details>
