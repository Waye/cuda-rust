# dyn_load · 为什么第一次装载失败也会被记住

[逐段目录](../../README.md) · [`cuda-bindings/src/dyn_load.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs) · 184 行 · 11 段 · 14 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

`OnceLock` 缓存整份加载结果，失败也会留下。修好库路径后，同一进程再次调用可能仍会得到原来的错误。　[L124–161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L124-L161)

<details>
<summary>逐段核对原文（11 段）</summary>

`OnceLock<Result<T, E>>` 的外层决定初始化时机，内层决定缓存内容。若第一次找不到库，此后在同一进程中仅仅修正搜索路径，并不会让这两个静态槽重新初始化。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L1-L17)**　生成器决定函数签名，手写模块只给出加载算法与稳定表面。两个类型别名隔开自动生成结构的模块路径。

**[L18–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L18-L52)**　`LoadFailed` 保存所有候选名和最后一个加载错误。`RuntimeTooOld` 保存编译与运行数值版本。fmt 把数值转换成人读的主次版本。

**[L53–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L53-L61)**　Error::source 只给加载失败串联底层错误。版本不匹配来自本包逻辑，因此没有下层 source。

**[L62–85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L62-L85)**　Linux 驱动优先系统 soname，还尝试 WSL 和显式路径。Windows 驱动用 nvcuda.dll，cuRAND 用 curand64_10.dll。两个动态库分别维护候选与状态。

**[L86–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L86-L92)**　两条编译期 assert 保护 `load_api` 末尾的 expect。若候选为空，运行中从 extern "C" 包装器进入 panic 路径后果严重，因而提前把该错误转为编译失败。

**[L93–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L93-L108)**　`GeneratedApi::open` 将两个生成类型的 unsafe new 适配到一个搜索函数。构造的安全责任仍然属于加载路径。

**[L109–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L109-L123)**　遇到第一个成功就返回，失败时不断覆盖 last_error。所以报错能列出整个候选序列，却只保留最后一次的底层原因。

**[L124–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L124-L133)**　`cached_api` 缓存成功或失败并返回静态借用。驱动和 cuRAND 各有自己的 OnceLock，主机只用驱动 API 时不用顺带要求随机库可用。

**[L134–156](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L134-L156)**　`load_and_verify_cuda_driver` 在取到版本符号且调用成功时，才拒绝运行驱动主版本较低的情况。若符号缺失或查询失败，它继续返回库对象。成功装载并不意味着每一个新 API 都可用。

**[L157–182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L157-L182)**　驱动经历额外版本检查，cuRAND 直接使用模板。四个公开查询方法都是读取同一个缓存结果的不同视图。调用可用性查询也可能是首次加载。

**[L183–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L183-L184)**　两行 include 引进所有实际转发函数。追单个符号时要把 [包装生成模板](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L479-L506) 与上方的库缓存配对。

</details>

<details>
<summary>按函数名查定义（14 项）</summary>

## 直接查定义

[`std::fmt::Display for DynLoadError::fmt` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L31-L50) · [`std::error::Error for DynLoadError::source` L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L54-L59) · [`GeneratedApi::open` L94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L94) · [`GeneratedApi for GeneratedCudaDriverApi::open` L98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L98-L100) · [`GeneratedApi for GeneratedCurandApi::open` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L104-L106) · [`load_api` L109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L109-L122) · [`cached_api` L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L124-L129) · [`load_and_verify_cuda_driver` L134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L134-L155) · [`cuda_driver` L157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L157-L161) · [`curand_api` L163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L163-L165) · [`is_cuda_driver_available` L167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L167-L169) · [`cuda_driver_load_error` L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L171-L173) · [`is_curand_available` L175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L175-L177) · [`curand_load_error` L179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L179-L181)

</details>
