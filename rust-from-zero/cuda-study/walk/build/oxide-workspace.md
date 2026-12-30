# Oxide 的 Cargo 图 · 先决定哪些类型必须相同

[逐段目录](../README.md) · [`cuda-oxide/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml) · 175 行 · 11 段 · 0 个 Rust 函数或声明

同名包能否共享类型取决于 Cargo 最终解析到的包身份。先查路径、Git 来源和补丁，再看版本号。　[L103–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L103-L114)

<details>
<summary>逐段核对原文（11 段）</summary>

第一次读编译器时，先问“两个包同名同版本却不能交换类型，会在哪里出错？” 这里同时出现了路径、精确版本、注册表三种选择。对照 [独立后端的清单](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L11-L43) 就能把每种选择还原到具体的依赖图。

## 按源码顺序

**[L1–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L1-L47)**　resolver 3 的成员表把 CuTe 语义和布局、PTX、MIR、IKET、NVVM、导出器、最终链接、运行时、命令行和测试工具并列。它回答哪些包由这个工作区管理。判断实际调用顺序还需要沿每包的依赖和代码往下追。

**[L48–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L48-L60)**　2024 edition。`rustc-codegen-cuda` 自己用 `rustc_private` 和 rustc-dev，因此在物理目录内、工作区之外。普通库的 CI 和编译器插件的构建约束可以分开演进。示例、模型也各有目录。

**[L61–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L61-L74)**　Pliron、derive 和 LLVM 方言都限定同一个注册表的 `=0.20.0`。要让导入器构造的 IR 可以交给下游的 trait，版本与来源都得一致。LLVM 方言只开 std，避免把 LLVM 23 的 FFI 引入只需要建模的用户。

**[L75–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L75-L97)**　内部 crate 默认走 path。单列 printer、导出适配、方言以及转换 pass 的实际好处是格式兼容代码不必散到每个 op 里。这里还可看到 `mir-lower` 和 `mir-transforms` 是两处独立修改点。

**[L98–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L98-L102)**　`cuda-macros` 关默认特性，只有需要加载或发射的宿主开 host。反例是只想写设备内核却通过传递依赖把宿主接口又启用了。

**[L103–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L103-L114)**　`cuda-core` 与 `cuda-async` 直接指向 Git 根，不要求版本。未发布的树内工具能跟着主机包升级。新项目则用同一 Git 来源，避免同一进程里出现两份看似相同的 Context 和 Stream 类型。

**[L115–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121)**　`oxide-artifacts` 是成员，但这里让消费者从注册表解析 0.2.1，和根目录主机库一致。修改树内副本后不能假设调用方自动采用它。还要检查发布、版本更新和一致性脚本。

**[L122–137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L122-L137)**　`oxide-tile-export` 共享描述，`oxide-tilebc` 只负责字节码，CLI 不必为了写文件链接工具链。provider 通过外部头绑定，真正用 runtime 的是 CLI 生成的 crate。只遍历当前工作区依赖会漏掉这条边。

**[L138–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L138-L160)**　`bytemuck` 只保留设备可用的标记能力。`object` 显式挑读写特性，`bindgen` 属于构建期。把编译器依赖、设备可用依赖和用户程序要部署的库分开记，能避免把开发机要求照搬给部署机。

**[L161–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L161-L170)**　LLVM 导出器需要散列表和标志位，宏需要访问及修改语法树并定位 span。它们都列在统一版本表里，每个包仍需自行声明使用。

**[L171–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L171-L175)**　dev 下只给 sha2 开三级优化。命令行每次算大文件内容指纹，代价随后端大小增长。单独优化一个热点能保留其余 crate 的调试体验。

</details>
