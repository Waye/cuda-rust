# cuda-macros · 一个函数为什么需要两个名字？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/device.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/device.rs) · 选读 91 / 442 行 · 4 段 · 全文件 6 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

源码仍可按原名调用，设备收集器又需要可靠地识别外部声明。宏把对外的包装函数与收集器看到的名字拆开，最终链接时再对齐。

[地图 18 · 跨模块链接](../../../map/optimization.md#step-18)　·　[L336–359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/device.rs#L336-L359)　·　[下一处 · 先立声明](../cuda-oxide-codegen/817-lower.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L336–359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/device.rs#L336-L359)**　这条路径采用 C 调用约定。显式写成其他 ABI 时在宏层报错，避免参数或返回值按两套规则解释。

**[L363–384](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/device.rs#L363-L384)**　逐项排除保留名和可变参数。即使没有内核调用这份声明，宏也能在这里发现省略号。若只靠可达性收集，未使用的声明就不会进入检查。

**[L386–401](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/device.rs#L386-L401)**　保存原名与签名，把外部声明改为带保留前缀的名字，附上指向原名的 link_name。这是宏生成的常规映射，不能从中推断任意自定义别名都受支持。

**[L403–431](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/device.rs#L403-L431)**　生成同名的内联包装，沿用原属性和签名，收集具名参数并依次转发。包装层不提供设备函数体，定义仍由其他模块提供。

</details>
