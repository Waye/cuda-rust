# reserved-oxide-symbols · 读名字先问消费者在找什么

[逐段目录](../../README.md) · [`cuda-oxide/crates/reserved-oxide-symbols/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/README.md) · 71 行 · 4 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/README.md#L1-L19)**　内部包给宏、收集、转换、导出共用，不承诺外部稳定。固定片段用于降低偶然撞名，名字仍能从字面构造。

**[L20–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/README.md#L20-L43)**　表列 kernel、device、设备声明、实例化、常量、Tile 元数据、局部令牌、锚和合并标记等。对照 [实际常量](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L142-L150) 还要加上显式 device 导出前缀。参数有效性属于编译器属性。

**[L44–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/README.md#L44-L49)**　当前前缀特意包含旧前缀，粗搜可找出两代，判版本要看最后一段从何开始。

**[L50–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/README.md#L50-L71)**　生产侧用 builders，消费侧用谓词和剥名前缀函数，底层常量只给确有需要的地方。宏入口的保留名检查与固定片段共同减少意外重名。
