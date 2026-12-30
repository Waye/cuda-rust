# oxide-tile-provider-sys · 未知枚举值为什么不能直接塞进 Rust enum

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs) · 62 行 · 6 段 · 3 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

用整数新类型接收 C 枚举，可以先保存未知编号再判断是否支持。直接构造只有已知变体的 Rust 枚举会破坏值域约束。　[L17–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L17-L20)

<details>
<summary>逐段核对原文（6 段）</summary>

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L1-L16)**　Tile 汇编器加载共享对象，按固定符号拿到回调表，先询问哪些实现可用，再取设备代码。sys 只约定 ABI，回调行为另见 [运行层](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L1-L25)。

**[L17–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L17-L20)**　头文件中的 C 枚举按整数 newtype 表示。即使对端发来本版本不知道的编号，Rust 也能先合法持有这个整数，再由运行层作为协议错误处理。

**[L21–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L21-L26)**　放宽生成代码的命名等 lint，从 OUT_DIR 编入绑定。缺外部头文件时不能只用 lib.rs 推断已构建成功。

**[L27–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L27-L36)**　`ABI_VERSION` 取生成绑定中的三段常量，`ENTRY_SYMBOL` 存无末尾 NUL 的 Rust 字符串。C 端查找名字与版本是不同的协商项。

**[L37–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L37-L54)**　第一个测试钉住预发布 0.0.1。第二个按带 NUL 的 CStr 读生成值，再和 Rust 字符串比，防止两个地方定义的入口名字漂移。

**[L55–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L55-L62)**　第三个测试抽查成功、未解析调用、LTO IR 输出和排名枚举的整数约定。这些断言不验证结构体所有偏移、对端编译器兼容性或真实加载。

</details>

<details>
<summary>按函数名查定义（3 项）</summary>

## 直接查定义

[`tests::the_abi_version_is_the_pre_release_one` L42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L42-L47) · [`tests::the_entry_symbol_matches_the_header` L50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L50-L53) · [`tests::enums_are_newtypes_with_the_documented_values` L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L56-L61)

</details>

<details>
<summary>同包文件与测试（4 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/oxide-tile-provider-sys/README.md](1498-README.md.md)<br>oxide-tile-provider-sys · 谁拥有回调接口 | 45 | 5 | 0 |
| [cuda-oxide/crates/oxide-tile-provider-sys/build.rs](1499-build.rs.md)<br>oxide-tile-provider-sys · 何时重跑 bindgen | 171 | 9 | 4 |
| [cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs](1500-bindings.rs.md)<br>oxide-tile-provider-sys · 读生成绑定要盯住所有权、标签与回调时序 | 1442 | 35 | 34 |
| [cuda-oxide/crates/oxide-tile-provider-sys/upstream.lock](1502-upstream.lock.md)<br>oxide-tile-provider-sys · 绑定版本与实际工具版本分开记 | 15 | 2 | 0 |

</details>
