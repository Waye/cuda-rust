# dialect-cute · 布局如何穿过 IR 文本边界

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs) · 124 行 · 5 段 · 5 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs#L1-L34)**　CuteComposedLayoutAttr 持有完整的 ComposedLayout。采用带引号的单一文本负载，重排参数、固定偏移、单位、外层布局按约定顺序写入。

**[L35–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs#L35-L52)**　Display 以三个位域开头，再打印偏移、单位与外层图。impl_printable_for_display 让 IR 打印机制使用相同实现。

**[L53–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs#L53-L76)**　parse_composed_layout 限制拆分为四段。偏移是 i64，单位只接受 elements 或 bytes，外层复用 Layout 的解析。重排需要恰好三项，前两个无符号，移动量有符号。

**[L77–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs#L77-L97)**　Swizzle::try_new 和 ComposedLayout::new 继续验证可表示性，最后统一映成 ParseLayoutError。Parsable 先得到引号内字符串，再交给上述纯函数。

**[L98–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs#L98-L124)**　CuteLayoutAttr 只保存普通 Layout。写入与解析都复用普通布局表示，因此缺少重排、单位等字段是结构上的选择。
