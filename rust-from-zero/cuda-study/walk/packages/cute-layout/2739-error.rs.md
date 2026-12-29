# cute-layout · 让一次失败可以还原成一个反例

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs) · 266 行 · 7 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs#L1-L26)**　ValidationError 的数量错误分成输入无效和主机枚举成本过高两种。后者表明这个检查不能执行，未证明布局错误。

**[L27–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs#L27-L44)**　ThreadOutOfRange 带原坐标、结果和人数。DuplicateThread 直接记下对应同一个编号的两处坐标。两个错误分别说明值域和单射性失败。

**[L45–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs#L45-L91)**　TV 的秩、单轴长度、乘积各有诊断。之后才报告具体任务越界、两个 owner 冲突或格子无人负责。看见 DuplicateCell 可重放两组 (thread,value)。

**[L92–110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs#L92-L110)**　AtomDoesNotDivide 区分人数和值数。AtomSize 表示一组切开了元素，AtomNeedsByteLayout 提示物理连续性需要字节映射。

**[L111–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs#L111-L147)**　基址保证不足与实际组起点失配分列。AtomNotContiguous 保留首个断点处组内字节、预期值和实值，ArithmeticOverflow 保留运算上下文。

**[L148–211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs#L148-L211)**　Display 依变体翻译数量、线程、TV 形状与归属。InvalidCount 的统一文案偏向正数校验，阅读 TMA 等调用点时还应看传入的 name，它也承载其他限制。

**[L212–266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/error.rs#L212-L266)**　事务错误文案把需求与实际保证分列，连续性错误给出可检查的单个字节。最后实现 core::error::Error，供 no_std 侧复用。
