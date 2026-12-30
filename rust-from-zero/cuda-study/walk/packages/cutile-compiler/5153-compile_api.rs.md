# cutile-compiler · 没有 GPU 时能证明到哪一步

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compile_api.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs) · 333 行 · 10 段 · 19 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

显式提供目标架构和字节码版本，可以离线检查特化与 IR 生成。驱动能否装载、结果是否正确仍需设备验证。　[L166–224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L166-L224)

<details>
<summary>逐段核对原文（10 段）</summary>

KernelCompiler 复用真正的前端。只想看 IR、要写出可被某个版本读取的字节码、要在这个设备上执行，是三个要求不同的问题。最后一个超出此文件的职责。

## 按源码顺序

**[L1–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L1-L43)**　文首示例从宏生成的模块 AST 函数、模块和入口名建构编译器，指定泛型、步长和架构。第二个示例直接问持久缓存键，仍会运行前端。

**[L44–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L44-L64)**　`CheckPlacementCounts` 分别统计已证明、外提到循环前、留在访问处的检查。`CompileArtifacts` 保存模块、可选字节码版本、上述计数以及独立的主机启动条件。

**[L65–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L65-L83)**　`ir_text` 输出可读 Tile IR，`check_counts` 取计数，`launch_checks` 借用上交主机的条件。仅凭某一类计数无法推断这次启动已经满足所有约束。

**[L84–115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L84-L115)**　`bytecode` 对显式版本走固定序列化，否则走工具协商。模块生成成功后，工具不可达或版本不支持仍可能在这里报错。`module` 只借用，`into_module` 消费产物交出模块。

**[L116–165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L116-L165)**　`KernelCompiler` 以函数提供 AST，配置用持有的字符串和向量，等真正编译时才构造借用。`new` 的目标默认 sm_120，和查询在线 GPU 的流程有区别。

**[L166–224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L166-L224)**　`target` 选架构，`bytecode_version` 给离线测试固定版本。`generics`、`strides`、`spec_args` 和 `scalar_hints` 保存按名的特化条件。`grid` 是可选的编译期网格，`options` 一次替换编译设置。

**[L225–259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L225-L259)**　`l2_cache_key` 先合并实际环境、保存目标和选项，再编译并按模块解析实际要链接的库。显式指定版本时由字节和版本求键，未指定则走当前工具路线。没有读缓存、生成 cubin 或初始化 CUDA 的步骤。

**[L260–276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L260-L276)**　`compile` 与上述算键共享 `with_jit_env_overrides` 和 `compile_resolved`，避免两个入口悄悄使用不同的选项与默认库。

**[L277–310](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L277-L310)**　恢复 AST，沿依赖生成 CUDATileModules。把字符串与持有的向量转为前端需要的借用形式，组装 CUDATileFunctionCompiler。

**[L311–333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L311-L333)**　给出字节码版本时连同架构注入 TargetCapabilities。编译成功后从同一个 compiler 取检查统计与启动谓词，一并交给调用者。

</details>

<details>
<summary>按函数名查定义（19 项）</summary>

## 直接查定义

[`CompileArtifacts::ir_text` L67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L67-L69) · [`CompileArtifacts::check_counts` L73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L73-L75) · [`CompileArtifacts::launch_checks` L80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L80-L82) · [`CompileArtifacts::bytecode` L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L93-L103) · [`CompileArtifacts::module` L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L106-L108) · [`CompileArtifacts::into_module` L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L111-L113) · [`KernelCompiler<F>::new` L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L150-L164) · [`KernelCompiler<F>::target` L168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L168-L171) · [`KernelCompiler<F>::bytecode_version` L175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L175-L178) · [`KernelCompiler<F>::generics` L181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L181-L184) · [`KernelCompiler<F>::strides` L187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L187-L193) · [`KernelCompiler<F>::spec_args` L196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L196-L202) · [`KernelCompiler<F>::scalar_hints` L205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L205-L211) · [`KernelCompiler<F>::grid` L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L214-L217) · [`KernelCompiler<F>::options` L220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L220-L223) · [`KernelCompiler<F>::l2_cache_key` L234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L234-L258) · [`KernelCompiler<F>::compile` L263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L263-L265) · [`KernelCompiler<F>::with_jit_env_overrides` L269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L269-L275) · [`KernelCompiler<F>::compile_resolved` L277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L277-L332)

</details>
