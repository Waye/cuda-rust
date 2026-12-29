# Rustlantis Align · 偏移后还剩多少对齐

[逐段目录](../README.md) · [`cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs) · 114 行 · 7 段 · 9 个 Rust 函数或声明

## 按源码顺序

**[L1–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L1-L31)**　保留 Rust 项目来源和许可。类型只需要格式化与同包的 Size，便于生成器独立推断宿主描述中的布局。

**[L32–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L32-L48)**　`Align` 保存指数而非字节数，比较指数即可比较对齐强度。Debug 还原字节展示。ONE 对应指数 0，MAX 的指数是 29。

**[L49–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L49-L70)**　`from_bits` 用 Size 将位数向上取整到字节后交给 `from_bytes`。零对齐特判为一字节，非二次幂和超过上限有两种错误构造器，并标为冷路径。

**[L71–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L71-L86)**　反复去掉低零位，余数须为 1，指数还要不超过 MAX。若输入是零且没有前面的独立返回，此循环就不能结束。

**[L87–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L87-L96)**　`bytes` 左移还原值，`bits` 再乘 8。这两处没有单独容纳超出 u64 位宽的哨兵。

**[L97–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L97-L107)**　`max_for_offset` 用偏移的尾零个数推得能整除的最大二次幂。零偏移产生指数 64，适合参与取最小值，不宜直接交给按 u64 左移的 bytes。

**[L108–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L108-L114)**　`restrict_for_offset` 取已有对齐与偏移能力的最小值。基址保证 16 字节，偏移 12 后保守保证 4，偏移零则保留原始保证。和 cuTile 的视图对齐问题可以对照理解。

## 直接查定义

[`fmt::Debug for Align::fmt` L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L40-L42) · [`Align::from_bits` L50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L50-L52) · [`Align::from_bytes` L55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L55-L85) · [`Align::from_bytes::not_power_of_2` L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L62-L64) · [`Align::from_bytes::too_large` L67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L67-L69) · [`Align::bytes` L88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L88-L90) · [`Align::bits` L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L93-L95) · [`Align::max_for_offset` L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L102-L106) · [`Align::restrict_for_offset` L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/abi/src/align.rs#L111-L113)
