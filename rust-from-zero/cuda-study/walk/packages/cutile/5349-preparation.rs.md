# cutile · 编译完成到加载成功之间还有什么

[逐段目录](../../README.md) · [`cutile-rs/cutile/src/tile_kernel/preparation.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs) · 223 行 · 9 段 · 10 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

后台准备得到的是二进制和对应的环境信息。前台安装还要匹配当前设备环境，再把函数放进可复用的槽。　[L158–194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L158-L194)

<details>
<summary>逐段核对原文（9 段）</summary>

前台先解决哪些代码适用于当前设备，CPU 工作者编译，前台再装载。PreparedKernel 拥有一份可复用的宿主字节和校验器。它没有替调用者做正确性检查或性能测试。

## 按源码顺序

**[L1–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L1-L24)**　`compile_shared` 通过 OnceLock 初始化进程内编译注册表，按完整 TileFunctionKey 共享同一次构建。普通启动也能使用这条路径，跟是否已把模块装进 GPU 是两层状态。

**[L25–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L25-L61)**　`KernelCompileJob` 保存具体特化、工具能力和合并选项。`into_compile_job` 在前台查询设备，核对工具指纹和目标名，取得环境覆盖。请求可转移依赖 AST 提供者也允许跨线程。

**[L62–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L62-L101)**　`key` 提供只读身份。`compile` 先查取消与环境，竞争同键的编译资格。胜出者才重建 AST、编译模块、传入架构、步长、提示、网格和同一份库快照。

**[L102–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L102-L120)**　结束还要再查取消和环境，确实链接了库时比较快照。构造 PreparedKernel 后连共享到结果的调用者也再检查一次。一个等待者取消不要求终止其他调用者的工作。

**[L121–140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L121-L140)**　job 的 `check_environment` 委托公共检查。准备好的对象保存键、共享二进制、库快照与最终选项。最后一个持有人放弃尚未安装的结果时，无须触及 CUDA。

**[L141–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L141-L157)**　`key` 与 `disk_cache_hit` 分别报告身份、第二阶段来源。PreparedKernel 的 `check_environment` 还检查被链接的库在间隔期内有没有变化。

**[L158–194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L158-L194)**　`install` 由前台取 L1 槽。进入初始化闭包才令 reused 变为 false，加载时给出实际设备、内核名与取消控制。成功前再次检查库变化与取消，登记这次编译。

**[L195–206](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L195-L206)**　出错时先释放局部槽，再仅移除仍空且没有其他使用者的缓存项，允许以后重试。最末再次检查取消，成功返回的是是否已由别的调用者填充过 L1。

**[L207–223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L207-L223)**　公共 `check_environment` 校对 bytecode 设置、汇编器身份和重新应用环境后的设置。比较前暂时去掉链接库，库的具体内容由快照单独核对。

</details>

<details>
<summary>按函数名查定义（10 项）</summary>

## 直接查定义

[`compile_shared` L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L13-L23) · [`Specialization<F>::into_compile_job` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L44-L59) · [`KernelCompileJob<F>::key` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L63-L65) · [`KernelCompileJob<F>::compile` L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L79-L119) · [`KernelCompileJob<F>::check_environment` L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L121-L124) · [`PreparedKernel::key` L142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L142-L144) · [`PreparedKernel::disk_cache_hit` L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L146-L148) · [`PreparedKernel::check_environment` L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L150-L156) · [`PreparedKernel::install` L167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L167-L204) · [`check_environment` L207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L207-L223)

</details>
