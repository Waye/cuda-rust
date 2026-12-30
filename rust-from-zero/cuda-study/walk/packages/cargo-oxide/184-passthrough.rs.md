# cargo-oxide · 让参数透传也能保留正确的缓存范围

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs) · 391 行 · 14 段 · 15 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [main.rs](README.md)

透传参数也会改变设备代码。把实际工具及其内容摘要纳入构建指纹，才能识别同一路径下换过的编译器。　[L215–254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L215-L254)

<details>
<summary>逐段核对原文（14 段）</summary>

## 按源码顺序

**[L1–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L1-L47)**　`DeviceDebug` 把开关压成三态，行号可保留优化，完整模式要照顾设备帧与调试用 MIR。`from_flags` 优先 Full，再看 lineinfo。

**[L48–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L48-L62)**　`env_value` 在 Off 时给 None，避免没有显式开关却覆盖调用者已有的 CUDA_OXIDE_DEBUG。主动请求其余两个值才导出 line 或 full。

**[L63–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L63-L98)**　`CargoPassthroughOptions` 借用 CLI 已经持有的路径、名称和 cfg 数组。Build 与 Test 的 `as_str` 仅决定子命令，`codegen_profile` 决定谁能设置优化档。

**[L99–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L99-L106)**　Build 请求 release 风格配置并单独控制 debug_assertions，Test 尊重 Cargo 选定的 profile。两个子命令看似只是换一个字符串，编译策略并不一样。

**[L107–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L107-L131)**　`normalize_device_codegen_crates` 逗号分隔、去空白、连字符转下划线、拒绝空项和非法字符，保留首次出现顺序去重。Cargo 包名和 Rust crate 名在这里对齐。

**[L132–167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L132-L167)**　`project_config_env` 查项目 env，`configured_device_codegen_crates` 收集显式值、进程环境和配置。`resolve_device_codegen_crates` 显式优先，非显式时先按存在性选环境或配置再滤空白。空白继承值能遮住项目默认。

**[L168–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L168-L181)**　`inherited_process_env` 用有序表，名称必须能转 Rust 字符串，值保留编码字节。后面的筛选与测试可以用构造的表复现，无需让每个单测都改进程环境。

**[L182–214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L182-L214)**　`inherited_process_env_with_cutlass_compiler_identity` 额外记录所选编译库的身份。`augment_env_with_cutlass_compiler_identity` 仅在有效后端选择匹配时进一步读文件，避免普通路径依赖这份工具。

**[L215–254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L215-L254)**　显式指定库时将文件摘要或无法取得摘要的原因写入指纹输入。未指定路径时才尝试受管理工具，路径和摘要同时填。`selector_is_cutlass_mlir` 取 UTF-8、去边缘空白后精确比较。

**[L255–277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L255-L277)**　`cargo_passthrough_command` 读取环境中的提前生成请求，委托能直接传值的版本。单元测试须隔离这个输入，以免测试二进制被误当成发现工具的辅助程序重新启动。

**[L278–302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L278-L302)**　`cargo_passthrough_command_with_env` 先解析目标、固化方案、设备拥有者名单，再计算指纹。由含设备宏的 crate 跟踪身份，避免把每个策略变更都注入所有主机依赖的 rustflags。

**[L303–317](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L303-L317)**　按命令构造 cargo、可选 features 和 profile 参数。自定义 profile 的配置放在用户参数之前，因此后续显式 --config 还能覆盖。切到工作区根目录执行。

**[L318–339](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L318-L339)**　项目配置先给默认值，再应用公共设备环境与代码生成配置，最后设 target dir、owner 与输出策略。返回 Command 供调用者打印和启动。

**[L340–391](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L340-L391)**　`codegen_cargo_passthrough` 保留原文件和增量构建内容。组命令失败用退出码 2，启动前打印 cargo 后面的实际参数。子进程失败尽量沿用它的状态码，否则退到 1。

</details>

<details>
<summary>按函数名查定义（15 项）</summary>

## 直接查定义

[`DeviceDebug::from_flags` L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L40-L46) · [`DeviceDebug::env_value` L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L54-L60) · [`CargoPassthroughSubcommand::as_str` L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L92-L97) · [`CargoPassthroughSubcommand::codegen_profile` L99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L99-L104) · [`normalize_device_codegen_crates` L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L107-L130) · [`project_config_env` L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L132-L138) · [`configured_device_codegen_crates` L140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L140-L150) · [`resolve_device_codegen_crates` L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L152-L166) · [`inherited_process_env` L172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L172-L180) · [`inherited_process_env_with_cutlass_compiler_identity` L188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L188-L200) · [`augment_env_with_cutlass_compiler_identity` L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L202-L249) · [`selector_is_cutlass_mlir` L251](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L251-L253) · [`cargo_passthrough_command` L255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L255-L268) · [`cargo_passthrough_command_with_env` L278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L278-L338) · [`codegen_cargo_passthrough` L345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/passthrough.rs#L345-L391)

</details>
