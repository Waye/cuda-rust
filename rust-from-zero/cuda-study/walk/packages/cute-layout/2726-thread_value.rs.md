# cute-layout · 线程编号怎样变成一个查表入口

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs) · 79 行 · 4 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

描述数据分布时，常先写出一个格子属于谁。真正在设备上搬数据的线程却只知道自己的编号。这个文件用布局运算把前者变成后者。

## 按源码顺序

**[L1–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L1-L29)**　输入各自给出坐标到线程号和坐标到局部值号的映射。示例有 2×3 个线程，每线程 2×2 个值，共 24 项。

**[L30–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L30-L46)**　在 4×6 的逻辑块里找到 T4V3，位于第 3 行第 3 列，编号从零起。最左轴变化最快，扁平格号为 15。不要把这个编号直接当行主序物理偏移。

**[L47–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L47-L69)**　返回两个量。tiler 描述逻辑块各轴，tv 提供从线程号与局部序号到扁平格号的直接映射。后续还要另查覆盖、搬运宽度和地址。

**[L70–79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L70-L79)**　`make_layout_tv` 先用 raked_product 构造格子到归属的映射，提取各模式尺寸。取右逆后用 with_shape 把输入分成线程和值两轴。运算成功仍要走 [完整性验证](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L161-L181)。
