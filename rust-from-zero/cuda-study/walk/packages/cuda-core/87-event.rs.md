# cuda-core · 计时事件的创建与同步顺序

[逐段目录](../../README.md) · [`cuda-core/src/event.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs) · 62 行 · 4 段 · 4 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

把开始和结束事件排到要测的工作两侧，等事件完成后再求时间差。主机发出调用花的时间是另一项指标。　[L44–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs#L44-L62)

<details>
<summary>逐段核对原文（4 段）</summary>

`event.rs` 只补 `runtime` 没暴露的创建与计时入口：事件本身、记录与等待在 `runtime.rs`，这里给 `Context` 加一个可带 flags 的构造，并给 `Event` 加一次取毫秒差的出口。

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs#L1-L11)**　模块文档是 “Event timing and configuration helpers”。重新导出 `runtime::Event`，同时起别名 `CudaEvent` 供旧拼法使用；下面才从 `crate` 导入 `Context`、`DriverError`、`IntoResult` 以及 `MaybeUninit` 和 `Arc`。

**[L12–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs#L12-L34)**　`Context::new_event_with_flags(self: &Arc<Self>, flags: Option<CUevent_flags>)`：`None` 默认 `CU_EVENT_DISABLE_TIMING`，只有显式传 `Some(CU_EVENT_DEFAULT)` 才启用计时查询。先 `bind_to_thread()?`，再用 `cuEventCreate` 写入 `MaybeUninit`，`.result()?` 之后才 `assume_init`。返回的 `Event { cu_event, context: self.clone() }` 持有上下文的强引用，事件不会比它所在的上下文活得更久。

**[L35–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs#L35-L43)**　两个最薄的访问器：`cu_event()` 把 `CUevent` 原样交出（句柄是 Copy 的整数），`context()` 返回 `&Arc<Context>`，不增加引用计数也不切换线程。

**[L44–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/event.rs#L44-L62)**　`Event::elapsed_ms(&self, end)` 先 `self.synchronize()?` 再 `end.synchronize()?`，然后以 `&mut ms` 接出参数调用 `cu_event_elapsed_time`，返回 `f32`。文档挑了三个前提：两个事件都必须**没有** `CU_EVENT_DISABLE_TIMING`，否则驱动返回 `INVALID_HANDLE`；`self` 必须在 `end` 之前被记录；先同步两端再查询。参数顺序决定正负，`self` 是起点。这里没有用常量缓存「默认关闭计时」这一事实，而是把条件写进注释，由调用者选对创建 flags。

</details>
