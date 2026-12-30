# 设备独立构建守卫 · 为什么清单和实际依赖图都要查

[逐段目录](../README.md) · [`cuda-oxide/scripts/check-device-only-build.sh`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh) · 136 行 · 8 段 · 0 个 Rust 函数或声明

从环境里去掉 CUDA 路径后再做类型检查，能发现依赖图看似干净、宏展开却仍引用主机库的情况。　[L128–136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh#L128-L136)

<details>
<summary>逐段核对原文（8 段）</summary>

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh#L1-L16)**　文件头解释 host 控制两种宏展开。CI 通常有 Toolkit，仅看默认构建可能察觉不到某条设备独立路径又依赖了 cuda.h。

**[L17–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh#L17-L37)**　过程宏特性会在同一构建图中合并。即使某个使用方关掉默认特性，其他依赖也可能把它重新打开。于是这里既看完整解析图，又在移除环境变量后做类型检查。

**[L38–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh#L38-L56)**　启用出错退出和管道失败，固定 locale 和相对工作目录。`require_tool` 检查 cargo 与 python3，前置工具不存在必须报告失败。

**[L57–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh#L57-L77)**　先验证夹具还在、仍关闭默认特性、仍同时出现两个宏。grep 只能检查文本，后面的解析图和实编译是第二道检查。

**[L78–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh#L78-L83)**　`no_cuda_env` 从子进程移除 CUDA_HOME、CUDA_TOOLKIT_PATH 和 CUDA_TOOLKIT_TARGET_DIR。脚本没有移除 Windows 上可能有的所有版本变量，因此还要看依赖图，而不能据此声称机器上没有安装 Toolkit。

**[L84–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh#L84-L101)**　`cargo metadata --locked` 要求使用仓库锁文件，不能自动修复过期输入。脚本给出了删掉包块后不加锁可能静默修复的例子。

**[L102–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh#L102-L127)**　Python 检查包总数至少为 4，避免误用只返回根包的查询，再拒绝 cuda-host、cuda-core、cuda-bindings 三个名字。数量只是最低自检，不能把注释里的一次历史输出当作固定数量。

**[L128–136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-device-only-build.sh#L128-L136)**　`cargo check --locked` 在相同环境中实际类型检查。图中没有这三个名字与宏生成的源码确实能编译是两个互补的断言。

</details>
