# 用一个伪安装目录检查目标选择

[逐段目录](../../README.md) · [`cuda-bindings/tests/toolkit_target.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs) · 218 行 · 8 段 · 12 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同时摆放顶层与多个架构目录，才能验证选中的是目标平台的头文件。只放一个文件无法观察查找优先级。　[L105–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L105-L131)

<details>
<summary>逐段核对原文（8 段）</summary>

## 按源码顺序

**[L1–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L1-L35)**　测试直接 include 构建时同一份表。CASES 同时覆盖 Linux、非 Linux、目标信息缺失和未知架构。AArch64 Linux 的两个候选顺序也是断言内容。

**[L36–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L36-L66)**　第一项测试对照实际返回值与表，下一项检查期望表中各目录的架构归属。两者合起来避免候选选到另一架构。

**[L67–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L67-L84)**　`fake_toolkit` 用标签、进程和线程编号隔离临时目录，每个指定位置只放一个空 cuda.h。能测试发现优先级，不能证明里面的工具包可用。

**[L85–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L85-L104)**　两个单目标例验证只存在 Tegra 或服务器树时都能解析。没有顶层 include 才能暴露这种重分发布局。

**[L105–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L105-L131)**　多目标例同时摆上三棵子树，精确要求 x86_64。下一例额外放置顶层 include，检查正常情况下优先它。

**[L132–164](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L132-L164)**　显式选择让候选列表缩到唯一项。None、空串和全空白都恢复默认顺序。这一部分在删除伪目录之后仍能测，因为只检查列表构造。

**[L165–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L165-L195)**　顶层和手选目录同时存在时手选生效。错误覆盖值则应完全失败，即使可用的替代头文件就在旁边。这个负例检测悄悄选错目标的回归。

**[L196–218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L196-L218)**　非 Linux 只剩顶层探测。最后跨六个 OS 和三种架构检查默认目标子目录表始终为空。显式 override 走另一分支。

</details>

<details>
<summary>按函数名查定义（12 项）</summary>

## 直接查定义

[`toolkit_target_dirs_matches_table` L37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L37-L45) · [`every_candidate_is_a_linux_directory_for_its_own_arch` L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L48-L65) · [`fake_toolkit` L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L70-L83) · [`tegra_layout_resolves_to_aarch64_linux` L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L86-L94) · [`sbsa_layout_still_resolves_to_sbsa_linux` L97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L97-L103) · [`multi_target_install_never_hands_x86_64_the_sbsa_headers` L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L106-L121) · [`top_level_include_wins_over_any_targets_tree` L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L124-L130) · [`env_override_is_the_sole_include_candidate` L133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L133-L163) · [`env_override_beats_the_top_level_include` L166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L166-L177) · [`wrong_env_override_fails_instead_of_falling_back` L180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L180-L194) · [`non_linux_probes_only_the_top_level_include` L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L197-L206) · [`non_linux_never_resolves_a_target_dir` L209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/toolkit_target.rs#L209-L218)

</details>
