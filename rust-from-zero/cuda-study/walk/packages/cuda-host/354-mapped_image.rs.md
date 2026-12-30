# cuda-host · 插件的内核为什么不能只在主程序里找

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs) · 选读 113 / 345 行 · 3 段 · 全文件 10 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

Linux 和 Android 的非泛型路径以锚点所在映像为准。加载插件后即使切换工作目录，仍能按原映像定位设备包。

[地图 07 · 主机传参](../../../map/compiler.md#step-07)　·　[L28–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs#L28-L83)　·　[下一处 · 绑定入口](../cuda-macros/486-launchers.rs.md)

## 选读依据

**[L28–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs#L28-L83)**　在 `/proc/self/maps` 中检查地址是否落入左闭右开的映射区间，取设备号与 inode。拒绝匿名映射。显示的文件名可能有空格或转义，因此这里只取区间去查 `map_files`。

**[L85–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs#L85-L114)**　为已打开的文件建立一个不可访问的短映射，比较两边在 procfs 中的设备号、inode 和链接目标。后一个条件区分某些文件系统中编号相同的不同映像。读元数据失败也会解除临时映射。

**[L116–142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs#L116-L142)**　从同一文件句柄校验并读取内容。找不到绝对路径、文件已经替换或身份核对失败就返回错误。[调用方](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L77-L110)不会再去主程序里试一个同名包。
