# cuTile · 一份已编译内核能否直接信任下一组输入

[逐段目录](../../README.md) · [`cutile-rs/cutile/tests/pipeline_preparation.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs) · 253 行 · 7 段 · 13 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

两组输入命中同一个特化键，第二个张量却从 64 行缩到 48 行。第四次分块读取会越界，启动前必须拒绝。　[L215–253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L215-L253)

<details>
<summary>逐段核对原文（7 段）</summary>

这个测试文件把“谁编译”“谁加载”“谁验证”分开。最后一例尤其有用，64×16 与 48×16 恰好可复用同一结构化键，却无法支持同样多次访问。测试须开启 experimental-tune。

## 按源码顺序

**[L1–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L1-L46)**　独立进程和共用锁隔开全局计数。double 与 triple 为一维数据提供可直接在主机验证的数值。checked_walk 用 x 的列分块数迭代，却读取 y 的行块，跨张量的关系需要额外证明。

**[L47–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L47-L81)**　GatedStore 的 get 先通知已走到取缓存，再等对方放行，最终返回未命中。其余方法不做真实持久化。DisableStore 离开作用域后停用测试存储。

**[L82–138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L82-L138)**　用不同输出得到两个相等键，确认尚未加载。先让线程 A 到达 get，B 放行后也发起准备，前台在同一条流做真正的 triple。检查后端总共只编译一次、两个 install 都看见已有结果、64 项都为 3。

**[L139–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L139-L160)**　保留 CPU 准备好的结果，跳过显式安装直接启动。此时普通路径仍可使用那份字节，后端累计只加一，事后 install 报告复用。最后检查 128 项的内容。

**[L161–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L161-L184)**　`prepare_on_cpu` 另开线程，编译前后都查询当前 CUDA 上下文，均须为空。这能观察这两个时点的绑定状态，无法单靠两次查询排除中间的临时行为。

**[L185–214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L185-L214)**　先只准备 double，检查键仍未安装，计数不动。显式 install 第一次返回 false 表示本次新装。普通启动之后仍只多一次安装，64 项均为 2。

**[L215–253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L215-L253)**　x 为 16×64，块宽 16，所以循环要读取 y 的第 0、1、2、3 行块。完整 y 为 64×16，缩短的只有 48×16。两者的特化键确实相等。先核实缓存里的主机检查非空，再要求前者通过、后者在提交前返回 launch check failed。

</details>

<details>
<summary>按函数名查定义（13 项）</summary>

## 直接查定义

[`kernels::double` L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L22-L25) · [`kernels::triple` L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L27-L30) · [`kernels::checked_walk` L32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L32-L44) · [`concurrent_preparations_and_normal_launch_share_one_backend_compile` L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L48-L137) · [`concurrent_preparations_and_normal_launch_share_one_backend_compile::JitStore for GatedStore::get` L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L57-L65) · [`concurrent_preparations_and_normal_launch_share_one_backend_compile::JitStore for GatedStore::put` L66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L66-L68) · [`concurrent_preparations_and_normal_launch_share_one_backend_compile::JitStore for GatedStore::delete` L69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L69-L71) · [`concurrent_preparations_and_normal_launch_share_one_backend_compile::JitStore for GatedStore::clear` L72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L72-L74) · [`concurrent_preparations_and_normal_launch_share_one_backend_compile::Drop for DisableStore::drop` L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L78-L80) · [`normal_launch_loads_a_retained_prepared_binary_without_install` L140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L140-L159) · [`prepare_on_cpu` L161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L161-L183) · [`prepared_binary_is_not_loaded_until_install_and_first_launch_reuses_it` L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L186-L213) · [`prepared_binary_preserves_hoisted_launch_checks_on_cache_hits` L216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L216-L253)

</details>
