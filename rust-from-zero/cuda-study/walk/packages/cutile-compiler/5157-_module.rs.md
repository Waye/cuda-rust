# cutile-compiler · 推断与发射怎样找到同一份函数签名？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compiler/_module.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_module.rs) · 选读 50 / 1,534 行 · 2 段 · 全文件 67 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

二者都通过 `resolve_function` 返回定义所在模块和函数体。进入内联后，模块决定函数体内的下一次名字查找。

[地图 11 · 嵌套分派](../../../map/optimization.md#step-11)　·　[L995–1017](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_module.rs#L995-L1017)　·　[下一处 · 编号表达式](5193-node_ids.rs.md)

## 选读依据

**[L995–1017](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_module.rs#L995-L1017)**　对路径先分出限定部分和最后一段，再将入口包装器使用的内部名还原为公开名。按函数这一类别解析，保留完整路径用于报错。

**[L1088–1114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_module.rs#L1088-L1114)**　没有限定的名字走作用域解析。嵌套的 super 路径若无法确定所属模块，仅在实现能唯一定位定义时继续，否则提示使用 crate 路径。
