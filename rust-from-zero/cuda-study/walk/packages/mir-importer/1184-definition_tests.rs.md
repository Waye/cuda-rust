# mir-importer · 怎样避免一个永远用不到别名的假测试？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/cute/identity/definition_tests.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity/definition_tests.rs) · 选读 61 / 164 行 · 2 段 · 全文件 1 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

测试单独构造库和调用者，要求诊断名确实经过重导出，再检查真实路径。这能发现无意中改回诊断名的实现。

[地图 04 · 识别真实定义](../../../map/optimization.md#step-04)　·　[L21–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity/definition_tests.rs#L21-L51)　·　[下一处 · 查注册表](1189-registry.rs.md)

## 选读依据

**[L21–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity/definition_tests.rs#L21-L51)**　同时给模块和结构体取别名，再加一个叫 `cute_rs` 的子模块。消费者从别名调用函数，还访问同名子模块。

**[L135–164](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity/definition_tests.rs#L135-L164)**　五条记录覆盖一个类型、两个函数及其父模块。至少一项必须显示别名，但实际定义中重复的 `cute_rs::cute_rs` 也必须保留。
