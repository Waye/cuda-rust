# tilelib_relu · 如何读一份与实现进展不同步的说明

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md) · 210 行 · 10 段 · 0 个 Rust 函数或声明

先分清示例做了静态检查还是已运行设备代码。只走 dry-run 无法确认动态库加载和输出结果。　[L188–210](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L188-L210)

<details>
<summary>逐段核对原文（10 段）</summary>

本页按此快照核对文档。运行记录、失败分层和补做的 cuTile Rust 消费端在[实机实验](../tilelib-lab.md)。

## 按源码顺序

**[L1–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L1-L35)**　先看分叉图。调用者可以从 JSON 生成 C++ 原型，直接和 LTOIR 链接。也可用 Tile 接口打包，再让 Tile 编译器选择实现。仅第一条路径通过，尚不能推断第二条路径也通。

**[L36–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L36-L59)**　五个导出共享“标量输入按值、可写片段按指针、标量返回变尾指针”的规则。scale 在 Rust、Tile 和 NVVM 中有三个名字。N 在两条参数化声明上是后绑定值。

**[L60–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L60-L67)**　footprint 决定一次调用覆盖多少项。这里 mock 固定按 128 个元素跑参数化导出。若 C++ 无法表示精度，统计有跳过数，读取 SUCCESS 时要带上分母。

**[L68–110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L68-L110)**　区分生成模拟调用、打包、真正消费三个步骤。下一次 build 或 run 会清理生成物，因此先保留静态版再做 provider。命令重放时不要覆盖仓库中已有的同名程序。

**[L111–119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L111-L119)**　文档描述了从头文件生成绑定的方式。对照 [sys 构建脚本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L1-L81)，使用随库提交的绑定也有路径。本机未设置外部头文件目录，生成工程依然构建出了 DLL。

**[L120–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L120-L141)**　C++ 调用把写参数也作为实参，纯输出需传结果槽。这里给出的 PASS 和退出 0 是不同强度的证据，退出 0 也包括没有找到 nvcc。

**[L142–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L142-L157)**　明确提到用 unsafe 声明并由主机配置路径，示例本身没有 Oxide 到 cuTile Rust 的运行测试。这正是另写消费者实验要补的交界点。

**[L158–174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L158-L174)**　限制清单混合了不同时期的结论。L161 所说 provider 不可用与上文、[打包实现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L260-L297) 和实际调用均不一致。导出函数形参受宏限制，消费端另有 [指针声明测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L235-L254)。两侧能力集合要分开。

**[L175–187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L175-L187)**　本例比较用 [浮点数值不等](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L621-L627)，不能把字面上的 bit for bit 推广到正负零和 NaN。warp 例子用小整数，五轮加法结果可精确表示。

**[L188–210](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L188-L210)**　说明能力门槛和失败时留下哪些产物。Python dry-run 仅查调用方字节码，完整路径还要匹配私有预览模块、汇编器和实际库。`--library-optional` 只改变打包工具能力不足的结论。

</details>
