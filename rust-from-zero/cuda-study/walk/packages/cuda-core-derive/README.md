# cuda-core-derive · 入口只选择派生语法和 trait 路径

[逐段目录](../../README.md) · [`cuda-core-derive/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs) · 24 行 · 3 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

派生入口只解析输入并选定 trait 路径。字段能否复制，交给展开代码中的 Rust 类型检查。　[L17–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs#L17-L24)

**接着读**　[字段检查](73-device_copy.rs.md) → [编译正反例](../cuda-core/125-device_copy_derive.rs.md)

<details>
<summary>逐段核对原文（3 段）</summary>

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs#L1-L11)**　说明拆分历史。共享主机库需要可发布的派生宏，把它从整套 Oxide 宏中解开以后，用户可以在相同路径下导入 trait 和宏。[两条同名导出](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L42-L44) 利用 Rust 的不同命名空间。

**[L12–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs#L12-L16)**　实现模块保持私有，入口用编译器原生 TokenStream，内部可以继续用 syn 和 quote。调用者不必引入这些类型。

**[L17–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs#L17-L24)**　`device_copy` 先解析输入，把绝对路径当作令牌参数传给 [生成器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L15-L69)，最后转回编译器令牌。解析处选择 unwrap，枚举之类有意拒绝的输入则由后续语义分支生成有位置的编译错误。这两种失败路径不同。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`device_copy` L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs#L20-L24)

</details>

<details>
<summary>同包文件与测试（1 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-core-derive/src/device_copy.rs](73-device_copy.rs.md)<br>cuda-core-derive · 把字段安全性检查移交给 Rust 类型检查器 | 115 | 10 | 5 |

</details>
