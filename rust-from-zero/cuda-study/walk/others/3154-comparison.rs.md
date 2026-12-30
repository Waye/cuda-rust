# fmha_prefill_sm120a_cute · 同一条命令为何在开始计时前就失败？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/comparison.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/comparison.rs) · 选读 137 / 278 行 · 4 段 · 全文件 9 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/comparison.rs) · [决策实验](../../map/decisions.md)

默认比较依赖另一个 Python 进程。区分选择解释器、找到环境、调用两个实现和实际输出核验，能缩小失败范围。

[地图 21 · 预填充时序](../../map/decisions.md#step-21)　·　[L44–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/comparison.rs#L44-L82)　·　[下一处 · 检查编译平台](../packages/cargo-oxide/193-cutlass_toolchain.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L44–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/comparison.rs#L44-L82)**　显式参数优先于环境变量，再查本地和共享虚拟环境。最后按名字调用 `python3` 运行准备脚本。Windows 上这个名字可能只是商店入口。

**[L116–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/comparison.rs#L116-L139)**　比较前检查共享脚本与工作负载相应的参考文件。缺少这些资产时，可以在具备设备编译器的环境单独执行 Rust 路径。

**[L141–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/comparison.rs#L141-L186)**　把当前二进制路径、形状、设备号、输入缩放、计时参数和因果选择传给子进程。非零退出要向调用者报告，不能发布成功比较。

**[L250–277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/comparison.rs#L250-L277)**　测试利用临时文件检查解释器优先级和准备脚本的回传路径。它需要真实可运行的 `python3`，即使该项测试不需要 CUDA Python 包。

</details>
