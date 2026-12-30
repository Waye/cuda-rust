# cuda-macros · 只求入口名，为什么宏里还要取函数地址

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs) · 选读 135 / 718 行 · 4 段 · 全文件 11 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

生成代码要同时让编译器收集这个实例、让主机算出设备入口名。取地址负责前一件事，具体函数项的类型负责后一件事。

[地图 06 · 泛型入口](../../../map/compiler.md#step-06)　·　[L75–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L75-L105)　·　[下一处 · 收集设备实例](../rustc_codegen_cuda/2576-collector.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L75–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L75-L105)**　CUDA 入口指令与原实现的 Rust 属性分开，条件编译覆盖所有生成项。若仅本入口选择省略索引检查，生成隐藏实现，避免其他调用原函数的内核无意继承该选择。

**[L208–248](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L208-L248)**　原实现可内联，供收集器识别的带前缀入口禁止内联。入口插入配置、准备作用域，再转发实参。两者分别服务代码复用与入口发现。

**[L400–449](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L400-L449)**　标记类型保留泛型参数。`ptx_name` 取具体函数项的引用算标识，再用主机端的[名字缓存](../cuda-host/362-type_id.rs.md)复用字符串。裸地址的数值没有写进名字。

**[L450–462](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L450-L462)**　`black_box` 包住将具体函数转为指针的表达式，使单态收集能看见这次使用。这里没有调用设备函数，随后才查询上述名字。

</details>
