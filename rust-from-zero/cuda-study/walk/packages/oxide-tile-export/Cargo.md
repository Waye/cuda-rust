# oxide-tile-export · 为设备函数建立中间契约

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-export/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml) · 17 行 · 3 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml#L1-L10)**　描述 Rust 设备函数如何导给 Tile 库。它是宏、编译后端和打包工具之间能共同理解的表示。

**[L11–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml#L11-L15)**　serde、serde_json 和 thiserror 足以建模与解码。没有依赖过程宏，也没依赖 Tile 编译器或驱动，避免让契约的消费者依赖其所有生产者。

**[L16–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml#L16-L17)**　对公开项拒绝缺少文档。跨阶段被消费的字段要有稳定含义，即便大多由工具生成。
