# cuda-core · 从可执行文件里取回嵌入的模块

[逐段目录](../../README.md) · [`cuda-core/src/embedded.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs) · 281 行 · 7 段 · 19 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

先从二进制中找出设备包，再筛选能直接装载的载荷。若存在多个模块，按名字取比默认取第一个更明确。　[L92–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L92-L105)

<details>
<summary>逐段核对原文（7 段）</summary>

`EmbeddedModule` 本身不分配也不解析产物：bundle 的格式与查找是 `oxide_artifacts` 的事，这里只负责把「当前可执行文件里有哪些模块能加载」接到 `Context::load_module_from_image`。`loadable_payload` 是这段接线的关键——有 cubin 就用 cubin，否则退到 PTX。

## 按源码顺序

**[L1–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L1-L21)**　模块文档 “Loading CUDA modules from embedded device artifact bundles.” 导入 `Context`、`DriverError`、`Module`、`ArtifactError`，并公开重导出 `oxide_artifacts` 的几个类型（`ArtifactCompileOptions`、`ArtifactDebugPolicy`、`ArtifactPayloadKind`、`OwnedArtifactBundle`、`COMPILE_OPTIONS_TARGET_MARKER`）。`EmbeddedModule` 只有一个字段 `bundle: OwnedArtifactBundle`，派生 `Clone, Debug, PartialEq, Eq`。

**[L22–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L22-L52)**　`EmbeddedModule::new(bundle)` 只接受 `loadable_payload(&bundle).is_some()` 的 bundle，否则返回 `None`——构造成功就保证一定有可加载内容。`name` / `target` / `bundle` 是只读借出；`payload(kind)` 直接转发 `bundle.payload`；`load(ctx)` 先 `loadable_payload(...).expect(...)`（这个 expect 依赖构造器建立的不变量），再 `ctx.load_module_from_image(image)`，错误映射成 `EmbeddedModuleError::Driver`。

**[L53–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L53-L91)**　入口链：`artifact_bundles_from_current_exe` 调 `std::env::current_exe()` 后转交按路径版本；`artifact_bundles_from_binary_path(path)` 一次 `std::fs::read` 读整份文件为字节，再交给 `oxide_artifacts::read_artifact_bundles_from_object_bytes`，分别对应 `Io` 与 `Artifacts` 两种错误。`embedded_modules_from_current_exe` 对每个 bundle 调 `EmbeddedModule::new` 并滤掉不可加载的。`load_embedded_module(ctx, name)` 线性查找同名模块，找不到报 `ModuleNotFound { name }`；`load_first_embedded_module` 取第一个，否则 `NoModules`。

**[L92–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L92-L105)**　`load_first_embedded_module` 先 `embedded_modules_from_current_exe()?`，`into_iter().next()` 取第一个并 `load`。下面的 `loadable_payload` 决定优先级：先 `ArtifactPayloadKind::Cubin`，`or_else` 才找 `Ptx`——cubin 是针对具体 GPU 的目标码，PTX 由驱动再 JIT；对同一份 bundle 两者都有时选择 cubin。

**[L106–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L106-L150)**　`EmbeddedModuleError` 的六个变体带着不同上下文：`CurrentExe { source }`、`Io { path, source }`、`Artifacts(ArtifactError)`、`ModuleNotFound { name }`、`NoModules`、`Driver(DriverError)`。`Display` 为每一种写一句人话；`Error::source` 对 `CurrentExe` / `Io` / `Artifacts` / `Driver` 返回底层错误，对两个表示「找不到」的变体返回 `None`，因为那不是被包裹的失败原因。

**[L151–214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L151-L214)**　三个跨平台单测：`embedded_module_filters_unloadable_bundles` 用空 `payloads` 得到 `None`；`embedded_module_accepts_ptx_payload` 与 `..._cubin_payload` 分别放进 `"ptx"` / `"cubin"` 字节，确认 `new` 接受并且 `name`、`payload(kind)` 返回对应切片。`OwnedArtifactBundle` 与 `OwnedArtifactPayload` 直接手写构造，不需要真的编译产物。

**[L215–281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L215-L281)**　仅 `linux/x86_64` 的端到端测试：用 `ArtifactBundleSpec::new("linked", "sm_90")` 加一个 PTX payload，`build_artifact_blob` 得 blob；再用 `build_host_object_for_target` 生成宿主目标文件——这里显式传了链接锚点符号（注释说明生产构建的后端总会有这个符号）。随后把一句 `fn main() {}` 和目标文件交给 `rustc -C link-arg=…` 链接成可执行文件，失败就 panic 并带上 stdout/stderr。最后 `artifact_bundles_from_binary_path` 读回，断言只有一份、名字 `linked`、payload 是 `"ptx"`；临时目录由 `unique_temp_dir` 用进程号加纳秒命名，最后清掉。

</details>
