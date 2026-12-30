# cuda-async · 哪种错误还能按驱动返回码分支

[逐段目录](../../README.md) · [`cuda-async/src/error.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs) · 82 行 · 6 段 · 5 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

`DeviceError::Driver` 保留驱动错误，仍可按返回码处理。把错误格式化成字符串后便失去了这种区分。　[L1–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L1-L38)

<details>
<summary>逐段核对原文（6 段）</summary>

同一条失败消息既可能来自 CUDA，也可能是主机在提交前拒绝了参数。沿 `?` 看错误如何进入 `DeviceError`，再决定调用者能否保留原始信息、需要何时构造字符串。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L1-L17)**　`thiserror` 为枚举生成显示和错误实现。`Driver(#[from] DriverError)` 允许 `?` 保留[底层返回码](../cuda-core/86-error.rs.md)，上层可以继续匹配它。`Context` 将设备序号与消息分字段存放，定位多设备错误时不用解析显示文本。整体可克隆、可判等。

**[L18–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L18-L34)**　`KernelCache`、`Scheduling`、`Launch` 和 `Internal` 用不同变体区分失败阶段，变体内部只有一段文字。匹配 `Launch` 能识别类别，却不能只靠类型分出形状、签名或别的参数问题。`Anyhow` 直接显示保存的字符串，不另加前缀。

**[L35–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L35-L40)**　`From<anyhow::Error>` 立即按 `Debug` 格式把错误转成 `String`。这样能满足枚举的 `Clone + Eq`，代价是原错误对象已经离开，不能再沿它的类型链向下转换。驱动错误直接走 `Driver` 分支能保留更多结构。

**[L41–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L41-L54)**　`kernel_launch_assert_with` 接受 `FnOnce() -> String`。条件为真时直接返回 `Ok(())`，条件为假时才调用一次闭包并返回 `Err(Launch(...))`。把 `format!` 放在闭包体内才能省掉成功路径的格式化，预先构造好再移入闭包就晚了。

**[L55–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L55-L63)**　`kernel_launch_assert` 借入 `&str`，只在失败时复制为自有消息，适合字面量。若写成 `&format!(...)`，调用前就已分配临时字符串。两个入口都允许调用方用 `?` 短路，不会像 `assert!` 那样在条件失败时直接展开栈。

**[L64–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L64-L82)**　`device_assert` 把真假判断变成带设备号的 `Result`，`device_error` 只构造一个 `DeviceError`，便于 `map_err` 或 `ok_or` 接入。对照[池归属检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L445-L455)与[设备表锁中毒](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L106-L115)，前者主动判条件，后者给已有失败补上下文。

</details>

<details>
<summary>按函数名查定义（5 项）</summary>

## 直接查定义

[`From<anyhow::Error> for DeviceError::from` L36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L36-L38) · [`kernel_launch_assert_with` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L44-L53) · [`kernel_launch_assert` L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L56-L62) · [`device_assert` L65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L65-L74) · [`device_error` L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/error.rs#L77-L82)

</details>
