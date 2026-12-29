# 静态测试库 · 具体线程如何读写片段

[逐段目录](../../README.md) · [`cutile-rs/cutile/tests/gpu/tilelib/test_lib.cu`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/test_lib.cu) · 45 行 · 4 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/test_lib.cu#L1-L17)**　入口都用 C 链接、设备函数和禁止内联标记。add_one 与 add_two 读写各自局部槽 0，固定增量来自目录选择。

**[L18–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/test_lib.cu#L18-L27)**　offset_ids 用当前 lane 的局部 base 加 threadIdx.x 模 32。add_scalar 则对每 lane 的 x 加一个广播来的 s。两种布局在代码中都是指针，需要回看目录。

**[L28–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/test_lib.cu#L28-L36)**　twice 对输入单值乘二。lane_ids 不需要输入，直接从线程编号推导输出。两者都通过 out 写回。

**[L37–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/test_lib.cu#L37-L45)**　store_to 写的是全局 dst[lane]，load_from 读的是 src[lane]。与局部槽 0 对照，能看到谁提供大块基址、谁选择块内偏移。
