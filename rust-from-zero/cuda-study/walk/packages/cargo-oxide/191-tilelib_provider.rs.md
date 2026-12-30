# cargo-oxide · 为何 provider 不在 CLI 的直接依赖里

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs) · 219 行 · 13 段 · 5 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [main.rs](README.md)

provider 需要按调用方的工作区和运行库单独构建。命令行工具能够运行，并不保证随后就能找到合适的动态库。　[L100–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L100-L123)

<details>
<summary>逐段核对原文（13 段）</summary>

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L1-L15)**　这里创建新的 cdylib 工程。先拿到 Rust 实现和描述的副本，再由宿主编译动态库。执行设备代码时无需携带用于生成它的整套 Rust 编译器。

**[L16–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L16-L32)**　目录分为生成清单、工具链选择、宏调用和两份嵌入文件，便于重放构建。最终给汇编器的是共享对象。

**[L33–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L33-L44)**　ProviderBuild 同时保留生成工程位置和共享对象路径。摘要标记用于外层测试识别阶段完成。

**[L45–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L45-L54)**　provider_package_name 加连字符后缀。provider_lib_name 将连字符替成下划线再加后缀，区分 Cargo 包名和链接目标名。

**[L55–79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L55-L79)**　provider_manifest 单独声明 workspace，标明 cdylib 和 publish=false。Runtime 是新工程的路径依赖。[外层注释](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L129-L134) 与生成清单证实这条关系。

**[L80–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L80-L99)**　provider_lib_source 用 include_str! 把导出描述和 NVVM IR 编进库。模板记录汇编器预览版本以及浮点乘加策略，编译端和晚期实例化端需保持一致。

**[L100–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L100-L123)**　build_provider 先确认请求来自工作区，并且找得到 runtime 包。独立项目未必携带运行库源码，无法直接生成同一条路径依赖。

**[L124–143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L124-L143)**　从示例的 Cargo 元数据定位 target，按 stem 创建隔离的目录和 src。把 .ll 和描述复制过去，让外层清理产物后已有动态库仍可复用自己的内容。

**[L144–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L144-L154)**　强制读取 .options，解析编译策略再取 FMA 开关。此处不会像 [示例校验器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L263-L270) 那样在文件不存在时兜底。

**[L155–167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L155-L167)**　写三份脚手架文件。再次运行会覆盖生成文本，改动应在生成逻辑或独立实验目录里进行。

**[L168–187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L168-L187)**　对普通主机 crate 发起 release 构建，清除外层 RUSTFLAGS、目标三元组等。避免用设备后端再编译宿主的回调动态库。

**[L188–205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L188-L205)**　根据详细模式选择继承输出还是捕获失败诊断。Cargo 进程非零与文件名解析失败有不同信息。

**[L206–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L206-L219)**　构建退出成功后还硬编码查找 lib<name>.so。Windows MSVC 的 cdylib 通常生成 <name>.dll。判断失败原因要分别查看 Cargo 状态、磁盘实际产物以及汇编器能否使用该产物。

</details>
