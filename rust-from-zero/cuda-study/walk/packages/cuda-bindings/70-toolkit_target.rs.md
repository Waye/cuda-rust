# 选择 targets 子目录时为什么不按字母序搜索

[逐段目录](../../README.md) · [`cuda-bindings/toolkit_target.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs) · 92 行 · 5 段 · 3 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

交叉编译时按目标架构列出允许的目录。遍历所有子目录可能误用另一套 ABI 的头文件。　[L38–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs#L38-L52)

<details>
<summary>逐段核对原文（5 段）</summary>

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs#L1-L12)**　一份源码同时被 build.rs 与测试文件 include。普通行注释避免内层文档注释放入不合法位置。构建脚本本身没有普通测试入口。

**[L13–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs#L13-L37)**　输入来自 Cargo 目标信息。不能把包含 linux 的 target 字符串直接认作 Linux，例如 Android。AArch64 的 Rust 目标又不足以区分 Tegra 和服务器，所以这里有两个候选。

**[L38–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs#L38-L52)**　`toolkit_target_dirs` 的候选按架构白名单排列。跨架构扫目录会让字母序靠前的 sbsa-linux 遮住 x86_64-linux。

**[L53–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs#L53-L88)**　有效覆盖只查手选目录，否则先看顶层再追加表中的子目录。`trim` 在这里只用来判断是否全空白，没有自动修剪非空字符串两端的空格。

**[L89–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs#L89-L92)**　`select_include_dir` 取第一个含真实 cuda.h 文件的目录。主次版本在其调用方验证。

</details>
