# cuda-core · 头文件里找到多播名字，谁会用这个开关

[逐段目录](../../README.md) · [`cuda-core/build.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs) · 145 行 · 10 段 · 6 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

`cuda-core` 在头文件里搜索 `cuMulticastCreate`，据此决定是否编译多播测试。能否在目标设备使用多播，还要查驱动入口和硬件能力。　[L53–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L53-L67)

<details>
<summary>逐段核对原文（10 段）</summary>

把「构建脚本找到了哪个头文件」「哪个编译单元受条件约束」「设备是否支持多播」分开。假设只有 `/opt/cuda` 一棵安装树，先预测这份脚本和 [cuda-bindings 的选择器](../cuda-bindings/64-build.rs.md)会不会选中同一份 `cuda.h`。

## 按源码顺序

**[L1–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L1-L22)**　文件头把动机追溯到 CUDA 12.1 新增多播声明的时期。按注释，旧头文件应让 VMM 的多播部分退出编译。沿 `cuda_has_multicast` 追到快照中的实际使用点，只有 [NVLink 集成测试的文件级条件](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/nvlink_multicast.rs#L6-L23)。[VMM 的创建函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L392-L409)仍直接引用 `cuMulticastCreate`，不能据此声称这版主机库能用 12.0 构建。

**[L23–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L23-L32)**　`TOOLKIT_ENV_VARS` 是有序切片，`CUDA_TOOLKIT_PATH` 优先于 `CUDA_HOME`。`CUDA_TOOLKIT_TARGET_DIR` 另选根目录里面的一棵目标子树。前两项回答工具包装在哪里，后一项解决同一安装下有多套头文件的问题。

**[L33–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L33-L52)**　`cfg(windows)` 按运行构建脚本的主机选择默认根。Windows 依次试 13.3、13.2，其他平台还试 `/usr/local/cuda-13` 和 `/usr/local/cuda`。自动发现的版本下限是 `13000`。与[绑定脚本的默认表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L223-L242)逐项对照，后者还试 `/opt/cuda`。只有该目录有效且未指定环境变量时，绑定可能找到工具包，这里仍会漏掉。

**[L53–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L53-L59)**　`rustc-check-cfg` 先向编译器登记条件名，尚未开启条件。对三个输入输出 `rerun-if-env-changed`，使换根、换目标都能触发重探。此时没有记录某个实际文件的依赖。

**[L60–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L60-L68)**　没找到头文件就提前返回。找到了才发 `rerun-if-changed`，读取成功且文本包含 `cuMulticastCreate` 才发 `rustc-cfg`。注释中出现同一个词也会命中，脚本既没预处理头文件，也没加载驱动。用[临时头文件对照](../../checks.md#multicast-probe)可以单独验证文本匹配。运行时还要看[设备属性查询](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L319-L341)。

**[L69–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L69-L91)**　`toolkit_target_dirs` 读 Cargo 的目标架构和系统，交叉编译时它们可以与主机不同。Linux x86_64 只有一个名字，Linux aarch64 则先试服务器的 `sbsa-linux`，再试 Tegra 的 `aarch64-linux`。未知架构或其他系统返回空表。与[绑定包的候选表](../cuda-bindings/70-toolkit_target.rs.md)靠人工同步。

**[L92–111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L92-L111)**　显式目标名经 `trim` 判空，有内容就只拼一条 `targets/<dir>/include`，拼接仍用原字符串。此路径错了也不会悄悄退回主机头文件。未指定或全空白时，先试根下 `include`，再追加前一段算出的候选。

**[L112–119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L112-L119)**　`find_cuda_header_in` 遇到第一份满足 `is_file` 的 `cuda.h` 就停。选择发生在读内容之前。若根下有一份过旧的头、目标子树另有新版，后续版本检查失败时不会继续在同一根下找第二份。

**[L120–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L120-L131)**　`cuda_version_from_header` 逐行按空白拆词，匹配 `#define CUDA_VERSION 数字`，取首个可解析为 `u32` 的值。读失败或没有合适行都得到 `None`。带括号的表达式不由这里求值，源码里的条件宏也没有被展开。

**[L132–145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L132-L145)**　`find_cuda_header` 对第一个能读成字符串的显式根立即返回搜索结果，即使结果是 `None`，也不再试第二个变量或默认表。这条路径本身不查版本。默认路径才逐根应用下限。真正的绑定生成还会[拒绝空的显式路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L144-L173)并[对选定版本做硬检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L245-L277)。因此手动指定旧版也绕不过整个工作区的版本要求。

</details>

<details>
<summary>按函数名查定义（6 项）</summary>

## 直接查定义

[`main` L53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L53-L67) · [`toolkit_target_dirs` L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L79-L90) · [`include_candidates` L98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L98-L110) · [`find_cuda_header_in` L113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L113-L118) · [`cuda_version_from_header` L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L121-L130) · [`find_cuda_header` L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L135-L145)

</details>
