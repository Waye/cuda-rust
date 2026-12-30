# mir-lower · 为什么不能直接把整表导成字节数组？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/memory/device_global.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/device_global.rs) · 选读 90 / 482 行 · 3 段 · 全文件 6 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

字面字节和符号地址需要不同的 LLVM 常量表达式。显式分段既给符号留出位置，又要保证布局与 rustc 一致。

[地图 17 · 指针重定位](../../../map/decisions.md#step-17)　·　[L377–410](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/device_global.rs#L377-L410)　·　[下一处 · 核对导出常量](../../others/1160-globals.rs.md)

## 选读依据

**[L377–410](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/device_global.rs#L377-L410)**　再解码并排序，拒绝空记录集、非八字节槽、非 1 或 4 的目标地址空间以及空目标键，防止后续依赖未验证的中间表示。

**[L412–439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/device_global.rs#L412-L439)**　源位置不是宽度倍数或整个对象的对齐不够时启用紧凑布局。游标之间的空档填字节数组，槽本身填 64 位整数，重叠或越界当场停止。

**[L441–468](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/device_global.rs#L441-L468)**　追加尾部字节，再核算降级后结构的确切总长度。即使各槽起点正确，隐含的尾部填充也可能改变数组步长。
