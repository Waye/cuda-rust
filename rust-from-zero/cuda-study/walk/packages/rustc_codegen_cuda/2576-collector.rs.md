# rustc-codegen-cuda · 导出名、去重键和访问顺序为什么要分开

[逐段目录](../../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs) · 选读 473 / 4,262 行 · 8 段 · 全文件 93 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

导出名需与主机一致。去重须区分不同实例。访问顺序还要尽量不受 rustc 代码生成单元和元数据变化影响。代码分别使用导出名、修饰符号和结构排序键。

[地图 06 · 泛型入口](../../../map/compiler.md#step-06)　·　[L152–223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L152-L223)　·　[下一处 · 核对合并要求](2580-materialize.rs.md)

<details>
<summary>展开关键代码与边界（8 段）</summary>

## 选读依据

**[L152–223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L152-L223)**　从入口沿单态后继建立可达集合，运行时检查分支单独选设备侧的值。传给[导入端](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1124-L1127)的完整边表复用同一后继函数，避免两处独立猜测哪些分支可走。

**[L419–452](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L419-L452)**　普通内核保留基本名。泛型内核在具体函数项类型上调用 `tcx.type_id_hash`，在基本名后拼接 `_TID_` 与 32 位小写十六进制。类型、常量和闭包特化都走这里。

**[L676–693](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L676-L693)**　剩余未替换的类型或常量会排除该实例。定义要求单态化却没有提供泛型实参时也要拒绝，不能把模板当作可生成入口。

**[L1224–1327](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1327)**　扫描代码生成单元，排除只供主机使用的元数据函数。下游包可能有泛型实例却没有定义包的私有标记，故仅凭这种特化也要求合并 PTX。根按基本名、带实参路径、结构键和符号依次比较后再入队。

**[L1478–1527](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1478-L1527)**　同一行闭包在不同父函数特化中可以显示相同源码位置。结构键包含定义路径与父级替换信息。[闭包用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L3608-L3638)比较元数据变化前后的遍历顺序，没有要求类型后缀跨构建不变。

**[L1703–1762](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1703-L1762)**　用 rustc 修饰名去重，保留首次发现时的根与位置，再按队列取出函数。这里只决定函数处理次序，函数内的基本块遍历另见[可达块](../mir-importer/1175-body.rs.md)。

**[L1790–1838](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1790-L1838)**　只访问可达块的终结操作，死分支不会引入无法解析的调用。返回值的合并标记在[外层收集结束](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1443-L1447)时重新写入，不能只看此处初值。

**[L2640–2725](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L2640-L2725)**　可达的外部库函数可以进入设备图。`libm` 整包由调用点替换逻辑接管，`std` 仅允许特定浮点包装等例外。收集许可不保证后续所有操作都能降低。

</details>
