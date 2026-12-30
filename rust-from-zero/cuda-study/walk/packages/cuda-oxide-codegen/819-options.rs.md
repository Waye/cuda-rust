# cuda-oxide-codegen · 把环境变量值改成 0 能重新启用融合吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/options.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs) · 选读 47 / 291 行 · 3 段 · 全文件 10 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

这条环境读取路径检查变量能否作为字符串读取。影响基线实验的陷阱是把字符串 `0` 当成取消设置。

[地图 08 · 乘加舍入](../../../map/decisions.md#step-08)　·　[L121–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs#L121-L130)　·　[下一处 · 恢复显式运算](../mir-importer/1232-float_math.rs.md)

## 选读依据

**[L121–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs#L121-L130)**　后端配置把优化、收缩和自动展开列成三个禁止位，读代码时要先确定布尔值的方向。

**[L158–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs#L158-L168)**　默认值均为假。此时不会因配置本身移除自动融合许可，具体表达式能否收缩仍要看 IR。

**[L190–215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs#L190-L215)**　上面的插桩选项会解析字符串，`CUDA_OXIDE_NO_FMA` 只调用 `var(...).is_ok()`。在这条路径中可读的 `0` 仍然禁止融合，恢复默认要取消该变量。
