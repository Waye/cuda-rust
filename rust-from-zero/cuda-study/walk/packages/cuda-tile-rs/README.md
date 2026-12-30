# cuda-tile-rs · 一块外借字节如何交给 MLIR

[逐段目录](../../README.md) · [`cutile-rs/cuda-tile-rs/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs) · 140 行 · 8 段 · 7 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

交给 MLIR 的字符串视图只保存指针和长度。C 结构不会替 Rust 延长借用，原始字节必须活到对方用完。　[L50–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L50-L65)

<details>
<summary>逐段核对原文（8 段）</summary>

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L1-L16)**　构建期针对一组源码生成原始 C 绑定，这层只为几种常用协议提供函数。头部还提到 pass manager，实际手写接口在本文件只有注册、字符串视图和解析几类。

**[L17–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L17-L31)**　放宽 C 风格命名和未使用项检查，`include!` 从 OUT_DIR 编入本次构建产物。读完这个文件还不能据此枚举全部 C 函数。

**[L32–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L32-L49)**　`register_all_dialects` 要有效 registry，把方言放进指定集合。`register_all_passes` 无 registry 参数，登记变换。能识别操作和能运行变换是分开的条件。

**[L50–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L50-L65)**　`string_ref` 返回起始地址和字节长度，不复制也不持有数据。Rust 输入是借用，但返回 C 结构没有携带生命周期。若把视图保存到原切片失效之后再交给 C，类型系统拦不住。

**[L66–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L66-L87)**　`module_parse` 直接把源文本的字节传给 MLIR。未装载方言和语法错误都可能返回空指针，统一映射为 None。成功后的模块仍是原始句柄，这里没有 Drop 负责清理。

**[L88–113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L88-L113)**　`operation_parse` 先分别为文本、可选来源名建 CString，缺省名为 sourceName。内嵌 NUL 会先在 Rust 侧短路，C 侧解析失败也会返回 None，错误来源被压成同一种结果。局部字符串能活过同步调用。

**[L114–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L114-L127)**　`attribute_parse` 处理像 `42 : i32` 这样的属性，先过 CString，传给长度视图的字节不含末尾终止符。返回值包装成功性，没有为 context 建立所有权关系。

**[L128–140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L128-L140)**　`type_parse` 选择 MLIR 类型入口。`i32` 与含 cuda_tile 前缀的类型所需方言不同。不能从字面字符串合法直接推出当前上下文能解析它。

</details>

<details>
<summary>按函数名查定义（7 项）</summary>

## 直接查定义

[`register_all_dialects` L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L41-L43) · [`register_all_passes` L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L46-L48) · [`string_ref` L59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L59-L64) · [`module_parse` L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L78-L86) · [`operation_parse` L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L95-L112) · [`attribute_parse` L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L118-L126) · [`type_parse` L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs#L132-L140)

</details>
