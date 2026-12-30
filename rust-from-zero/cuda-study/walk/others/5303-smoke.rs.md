# tests · 编译烟测通过，能推出路由结果正确吗？

[逐段目录](../README.md) · [`cutile-rs/cutile-kernels/tests/smoke.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tests/smoke.rs) · 选读 85 / 1,079 行 · 3 段 · 全文件 18 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tests/smoke.rs) · [决策实验](../../map/decisions.md)

烟测覆盖目标和字节码的组合，设备实验另外检查数值、行号与真实容量。

[地图 18 · 专家分组](../../map/decisions.md#step-18)　·　[L119–145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tests/smoke.rs#L119-L145)

## 选读依据

**[L119–145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tests/smoke.rs#L119-L145)**　设目标、泛型、步长、版本和网格后构造 IR，校验非空、可序列化和 TileIR 魔数。这里没有提交任何实际词元给 GPU。

**[L750–788](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tests/smoke.rs#L750-L788)**　两种目标和两种版本覆盖两种路由入口。直方图的专家维度使用 8，无法单靠它检验 192 个专家所需的补齐和掩码。

**[L846–864](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tests/smoke.rs#L846-L864)**　合并阶段固定每词元四个位置及一组 16 行的内存跨度。若更改组宽，端到端检查应覆盖位置编码和合并端的反解。
