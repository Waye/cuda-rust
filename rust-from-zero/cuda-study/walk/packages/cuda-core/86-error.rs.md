# cuda-core · 把驱动返回码变成能行动的错误

[逐段目录](../../README.md) · [`cuda-core/src/error.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs) · 247 行 · 9 段 · 16 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

驱动初始化失败时先看动态库的加载原因。只打印通用驱动返回码会掩盖缺库或缺符号的线索。　[L43–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L43-L77)

<details>
<summary>逐段核对原文（9 段）</summary>

这一层没有副作用，只把 `CUresult` 包成一个错误类型。它要回答三个问题：是不是 PTX 版本不受支持、驱动库到底有没有加载成功、驱动自己的错误字符串怎么说。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L1-L17)**　模块文档、`CStr` / `MaybeUninit` / `fmt` 导入。`DriverError(pub CUresult)` 是元组结构体，只保存驱动返回码，没有自己的消息字段；`Clone, Copy, PartialEq, Eq` 让它能像一个数值一样被复制比较。

**[L18–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L18-L31)**　`is_unsupported_ptx_version` 只与 `CUDA_ERROR_UNSUPPORTED_PTX_VERSION` 比较，注释解释这通常表示工具包比驱动新，PTX 需要驱动直接支持。私有 `_fmt` 把缓存的 `cuda_driver_load_error()` 传给 `fmt_with_loader_error`，从而把「加载失败」这一环境状态同时纳入格式化，而不是在 `Display` 里临时再查。

**[L32–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L32-L78)**　`fmt_with_loader_error` 先看外部传入的 `load_error`：缓存里有加载失败且返回码是 `NOT_INITIALIZED` 或 `SHARED_OBJECT_INIT_FAILED` 时，就把驱动库不可用和 `load_error` 的细节一起写进结果。注释补充了前一个码来自加载垫片：libcuda 没被加载时每个入口都会返回它，所以不能只认驱动自己的 `SHARED_OBJECT_INIT_FAILED`。否则构造 `debug_tuple("DriverError")`，追加错误码，再调 `error_string()` 追加驱动文案（查询失败时写占位字符串）；若是不支持的 PTX 版本，再补一条升级驱动或换工具包的帮助。也就是说 `Display` 会调用一次驱动查询，输出格式本身也是诊断的一部分。

**[L79–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L79-L92)**　`Display::fmt` 和 `Debug::fmt` 都直接走 `_fmt`，两个格式化 trait 得到同一段文本；`impl std::error::Error for DriverError {}` 是空的标记实现。

**[L93–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L93-L127)**　`IntoResult<T>` 只有一个方法 `result(self)`。为三种返回形状实现：单独的 `CUresult` 成功即 `Ok(())`；`(CUresult, T)` 成功才把第二项交出去；`(CUresult, MaybeUninit<T>)` **只在状态成功之后**才 `assume_init`。这是驱动出参惯用法的统一入口，也把「失败时未初始化的内存不能读」固定在类型里。

**[L128–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L128-L147)**　`error_name` 与 `error_string` 分别把返回码交给 `cuGetErrorName` / `cuGetErrorString`，用 `MaybeUninit` 接输出指针，再 `CStr::from_ptr` 变成 `&CStr`；查询本身失败就走 `IntoResult`。返回的字符串由驱动持有，调用方只借用。

**[L148–182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L148-L182)**　测试模块开头：`identifies_unsupported_ptx_version` 正反各一例；定义两个常量 `NOT_INITIALIZED`、`SHARED_OBJECT_INIT_FAILED`。`format_with` 用一个本地 `WithLoader` 实现 `Display`，把显式传入的 `load_error` 送进私有 `fmt_with_loader_error`，这样不必依赖本机驱动是否真的加载失败。

**[L183–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L183-L222)**　`loader_hint_is_attached_to_both_unavailable_driver_codes`：用 `DynLoadError::RuntimeTooOld` 合成加载失败，确认两个特殊码都同时带出「CUDA driver library unavailable」和加载器自己的「CUDA driver too old」；`INVALID_VALUE` 即使有加载失败也不得带该提示；`None` 时两个特殊码保持普通渲染。

**[L223–247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/error.rs#L223-L247)**　`display_surfaces_the_real_loader_error_when_driver_is_missing` 只在本机确实拿不到驱动时执行（`let Some(load_error) = … else { return }`），按枚举变体匹配期望细节（`LoadFailed` 为 “failed to load any of”，`RuntimeTooOld` 为 “CUDA driver too old”），验证 `Display` 走真实缓存路径也能给出可操作的提示。

</details>
