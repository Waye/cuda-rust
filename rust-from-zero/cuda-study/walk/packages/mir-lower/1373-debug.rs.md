# mir-lower · 什么时候才能去掉单元值和成功边？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/intrinsics/debug.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/debug.rs) · 选读 66 / 147 行 · 3 段 · 全文件 2 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

LLVM 降级明确声明设备函数不返回，才能删除失败调用之后同一基本块的内容，收束为一条终止路径。

[地图 17 · 保留断言](../../../map/optimization.md#step-17)　·　[L36–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/debug.rs#L36-L60)

## 选读依据

**[L36–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/debug.rs#L36-L60)**　把五个参数还原为指针、指针、i32、指针、i64。函数类型返回 void，但 void 只说明没有返回值，单凭这一点仍不能删除后续操作。

**[L67–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/debug.rs#L67-L86)**　先收集同块后续操作，再为 __assertfail 取得或创建声明并写上 noreturn 属性。声明和实际调用需要传递同一个承诺。

**[L88–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/debug.rs#L88-L108)**　调用点也标记 noreturn。后续操作按逆序擦除，先删除使用者再删除定义，最后发出调用和 unreachable，移走原操作。
