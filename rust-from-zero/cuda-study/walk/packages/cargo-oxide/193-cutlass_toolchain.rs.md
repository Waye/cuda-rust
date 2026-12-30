# cargo-oxide · 能发射 SM120 指令，为什么还不能用原例做端到端计时？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs) · 选读 65 / 1,134 行 · 5 段 · 全文件 50 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

设备能力、主机构建工具和对照所需的 Python 包要分开判断。仓库托管的 CUTLASS 工具包按主机系统和架构选择。

[地图 21 · 预填充时序](../../../map/decisions.md#step-21)　·　[L89–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L89-L102)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L89–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L89-L102)**　当前官方条目只有 Linux 的 x86_64 与 aarch64。Windows 上驱动可以加载 PTX，这个选择函数仍不会给出托管编译器。

**[L120–140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L120-L140)**　明确安装时先要求支持的主机平台。已有目录无效时保留现场并返回错误，避免下次把半成品当成可用环境。

**[L199–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L199-L207)**　自动查找允许没有条目或没有托管根目录，返回空选项。这个返回值只描述托管路径，不排除由用户显式配置其他可用工具。

**[L243–252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L243-L252)**　显式安装失败时错误携带当前系统和架构。在设备上运行普通 CUDA 程序不能检验此处的工具链条件。

**[L1084–1094](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L1084-L1094)**　现有测试核对两个 Linux 平台的名称，并以 macOS 作反例。Windows 的分支结论来自选择函数本身。

</details>
