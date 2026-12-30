# cuda-oxide-codegen · 显式指定的架构会被自动改掉吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs) · 选读 115 / 325 行 · 4 段 · 全文件 9 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

显式目标须同时满足原有特性和生成指令条件，失败就返回诊断。自动探测到的设备只是候选。

[地图 09 · 目标架构交集](../../../map/optimization.md#step-09)　·　[L76–115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L76-L115)　·　[下一处 · 换架构](832-generated_floors.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L76–115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L76-L115)**　先试已有特性的首选目标，再按目录顺序加入候选，最后遍历已知架构及其后缀。选出首个同时通过两套检查的目标。

**[L117–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L117-L135)**　若交集为空，诊断包含标记、名称和选择值。能据此反查哪次生成或变换引入了额外限制。

**[L172–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L172-L195)**　自动结果低于设备代码编译下限时，还要对提高后的架构再验一次。专用指令的约束不一定随架构序号单调放宽。

**[L205–236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L205-L236)**　显式参数解析后做两次检查并保留来源。设备提示还要有已记录的 PTX 下限，条件不足就继续自动选择。

</details>
