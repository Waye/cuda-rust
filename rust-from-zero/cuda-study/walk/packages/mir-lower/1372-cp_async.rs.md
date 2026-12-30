# mir-lower · 目的地址在 IR 中为何有时是共享指针，有时却是通用指针？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs) · 选读 204 / 399 行 · 6 段 · 全文件 10 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

两条路径在不同层兑现同一约束。类型化调用直接要求共享与全局指针，内联汇编从通用地址出发，在模板里转换。

[地图 19 · 异步补零](../../../map/decisions.md#step-19)　·　[L26–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs#L26-L59)　·　[下一处 · 核对中间表示](../../others/1453-cp_async.rs.md)

<details>
<summary>展开关键代码与边界（6 段）</summary>

## 选读依据

**[L26–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs#L26-L59)**　先查操作形状，依据当前后端选实现，转换成功后才移除旧操作。失败时保留原处诊断信息。

**[L182–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs#L182-L219)**　再查缓存策略、宽度、参数数量和无结果约束。动态长度在此只检查 32 位整数类型，调用者仍需保证字节数合法。

**[L229–259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs#L229-L259)**　类型化路径将目的地规范为共享空间，来源规范为全局空间。必要时在函数类型和实参中同时追加长度。

**[L271–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs#L271-L319)**　内联 PTX 使用两个通用地址，先转到各自的空间，再把共享地址收窄到 32 位。可选的 `$2` 使用寄存器，保留内存副作用。

**[L321–356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs#L321-L356)**　输入只允许通用地址或对应角色的具体空间。若已经知道空间错误就报错，不能先转成通用指针掩盖冲突。

**[L383–398](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs#L383-L398)**　等待组数采用立即数约束 `n`。这里能看出前端为何拒绝运行时的组数，也说明它和使用寄存器的源长度不同。

</details>
