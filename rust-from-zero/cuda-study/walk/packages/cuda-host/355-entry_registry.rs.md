# cuda-host · 看到另一种特化能证明主机和后端算错名字吗

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-host/src/entry_registry.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs) · 选读 206 / 413 行 · 4 段 · 全文件 22 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

它是有用的线索，仍需核对实际打包的实例。登记表只认识模块和入口名，没有保存每个名字对应的 Rust 实参，无法证明两个名字理应指向同一实例。

[地图 06 · 泛型入口](../../../map/compiler.md#step-06)　·　[L82–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs#L82-L124)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L82–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs#L82-L124)**　登记时用弱引用关联模块，下一次登记会清除已释放的记录。查询按 Arc 的分配身份匹配。PTX 文本解析失败就不登记，驱动已经成功的装载仍然有效。

**[L126–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs#L126-L183)**　只提取 `.entry`。按最后一处 `_TID_` 分开名字，检查后缀，再找基本名相同且标识不同的项。找不到记录时返回空集合。

**[L185–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs#L185-L235)**　诊断文字会指向 TypeId 提取与工具链版本。触发条件实际只比较名字。函数签名虽返回驱动错误，发现同名异号时却会直接 panic。

**[L313–366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs#L313-L366)**　测试核对两个名字都出现在消息中。无关的基本名、普通函数、短后缀或大写字母均不触发这条诊断。

</details>
