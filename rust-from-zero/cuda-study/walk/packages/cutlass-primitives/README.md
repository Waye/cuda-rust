# cutlass-primitives · 能编译的寄存器预算仍可能等不到

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs) · 168 行 · 9 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

合法的寄存器数量只满足指令编码要求。若另一组线程没有及时释放寄存器，申请者仍可能一直等待。　[L120–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L120-L144)

<details>
<summary>逐段核对原文（9 段）</summary>

## 按源码顺序

**[L1–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L1-L20)**　开头明确把物理格式与指令选择交给 Rust 类型，把选举、同步、指令次序和异步完成留给使用者。构造 2×8 的零累加片段并读回四个寄存器只是操作载体，尚未发出 MMA。

**[L21–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L21-L35)**　使用重导出的内核宏仍要直接依赖 cuda-device，生成代码使用绝对路径。no_std 库按 host 开关引入 std 和主机模块。

**[L36–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L36-L54)**　重导集群、模块、内核与发射契约宏。异步搬运、屏障、转换、内存、MMA、TMA 等各自放在独立模块。

**[L55–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L55-L60)**　许多可调用 API 选择写极薄的转发函数。若 Rust 输出的路径变成重导出别名，编译器可能找不到原始 intrinsic。包装内部显式调用原路径，保留识别点。

**[L61–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L61-L74)**　`index_1d` 和 `__unroll_config` 恰好需要出现在使用者的函数或循环位置，以便宏附加生命周期或导入器识别提示。因此这里选择保留原身份，连重写要用的 `__internal` 也重导出。

**[L75–100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L75-L100)**　`coordinate!` 批量生成内联函数，把 blockDim、blockIdx、gridDim、threadIdx 的 xyz 十二个读取转给 cuda_device::thread。不替用户选择线程与数据的映射。

**[L101–119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L101-L119)**　用内部 sealed trait 约束公开 ValidRegisterCount。`register_counts!` 只为 24 到 256 的 8 的倍数给 unit 类型做实现，非法常量不会等到 GPU 上才报错。

**[L120–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L120-L144)**　`setmaxnreg_inc<N>` 既要有合法立即数，又要求组内一致、旧上限不大于 N、调整间同步和别组及时释放资源。16 过小，33 不是 8 的倍数。合法的 32 也可能因为资源协议错误而一直等待。

**[L145–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L145-L168)**　`setmaxnreg_dec<N>` 反向要求旧上限至少为 N，之后程序遵守新上限。264 在可用集合外，32 虽合法却仍需 unsafe。这两个反例分别检验数值约束与调用者责任。

</details>

<details>
<summary>按函数名查定义（2 项）</summary>

## 直接查定义

[`thread::setmaxnreg_inc` L138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L138-L143) · [`thread::setmaxnreg_dec` L162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs#L162-L167)

</details>
