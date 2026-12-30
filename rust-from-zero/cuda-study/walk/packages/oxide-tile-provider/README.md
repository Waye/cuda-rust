# oxide-tile-provider · 什么时候才决定提供哪份设备代码

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs) · 128 行 · 7 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

静态库提前带上实现。provider 则先把候选交给汇编器，等确定调用点后再提供匹配代码。　[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L1-L16)

**接着读**　[选择候选](1510-payload.rs.md) → [回调与释放](1507-ffi.rs.md)

<details>
<summary>逐段核对原文（7 段）</summary>

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L1-L16)**　静态 tilelib 预装实现描述与 LTOIR。provider 形式把描述和候选设备代码嵌进运行在汇编器进程里的动态库，允许对方先选择实现再请求实例。这里说的运行时是提供编译回调的这一侧。

**[L17–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L17-L42)**　图列出 create、provide_impls、filter_and_rank、instantiate。用户可用 cargo oxide 生成共享库，也可在 cdylib 中嵌入描述和 IR。日志开关把各阶段回调送到标准错误。

**[L43–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L43-L56)**　内部分为 codegen、error、ffi、module、view。向外提供 entry、sys、字节码版本、Payload 和设备代码变体。unsafe 函数内部仍要求显式 unsafe 块。

**[L57–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L57-L74)**　`define_provider!` 的 bytecode_version 针对汇编器接受的格式，和 [C ABI 版本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L27-L35) 不是同一件事。NVVM IR 路径保留按架构和参数实例化的余地，已经完成的 LTOIR 只给静态导出。

**[L75–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L75-L90)**　第一种模式拷贝 NVVM IR 字符串与 FMA 配置，构造 DeviceCode::NvvmIr。保留数值策略是为了将来实际编译时能使用它。

**[L91–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L91-L104)**　第二种模式拷贝 LTOIR 字节，连同目标架构一起保存。两种模式都进入内部 @entry 规则，减少生成的 ABI 外壳分叉。

**[L105–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L105-L128)**　公共 C 符号禁止改名，接收版本和可写实例指针。通过闭包把 Payload::from_parts 延迟到公共 entry 里处理。此处的 unsafe 前提包含对端提供可写地址，宏不能验证外部指针寿命。

</details>

<details>
<summary>同包文件与测试（7 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/oxide-tile-provider/README.md](1504-README.md.md)<br>oxide-tile-provider · 汇编器怎样按需索取实现 | 59 | 7 | 0 |
| [cuda-oxide/crates/oxide-tile-provider/src/codegen.rs](1505-codegen.rs.md)<br>oxide-tile-provider · 将调用点专用的名字接到共享实现上 | 188 | 9 | 7 |
| [cuda-oxide/crates/oxide-tile-provider/src/error.rs](1506-error.rs.md)<br>oxide-tile-provider · 用一块所有权对象承接跨语言错误 | 162 | 7 | 6 |
| [cuda-oxide/crates/oxide-tile-provider/src/ffi.rs](1507-ffi.rs.md)<br>oxide-tile-provider · 三次回调与四类释放责任 | 1059 | 31 | 28 |
| [cuda-oxide/crates/oxide-tile-provider/src/module.rs](1509-module.rs.md)<br>oxide-tile-provider · 一份代码缓冲为什么要带两张名字表 | 176 | 9 | 3 |
| [cuda-oxide/crates/oxide-tile-provider/src/payload.rs](1510-payload.rs.md)<br>oxide-tile-provider · 从导出清单到候选目录 | 312 | 12 | 14 |
| [cuda-oxide/crates/oxide-tile-provider/src/view.rs](1511-view.rs.md)<br>oxide-tile-provider · 何时必须复制外部调用信息 | 302 | 10 | 12 |

</details>
