# cutile-compiler · 为什么调试模式仍会消掉一些检查？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/check_optimizations.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/check_optimizations.rs) · 选读 80 / 170 行 · 3 段 · 全文件 7 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

静态证明、移到主机和移到循环入口是三个独立开关。设备调试只关闭最后一种，让仍需执行的设备检查留在源码位置。

[地图 10 · 移动边界检查](../../../map/optimization.md#step-10)　·　[L17–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/check_optimizations.rs#L17-L43)　·　[下一处 · 算范围](5151-bounds.rs.md)

## 选读依据

**[L17–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/check_optimizations.rs#L17-L43)**　每次编译固定一份策略，分类和发射使用同一份配置。常规模式允许三种优化。

**[L45–79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/check_optimizations.rs#L45-L79)**　调试模式保留静态证明和启动检查。用于差分比较的禁用模式连证明也不复用，让普通访问在原位核对两端，避免两个版本共享错误假设。

**[L82–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/check_optimizations.rs#L82-L99)**　`CUTILE_FORCE_DEVICE_CHECKS=1` 优先选择参考模式，`CUTILE_DISABLE_CHECK_HOISTING=1` 只关闭循环外移。它们作用于编译时。
