# cuda-artifact-finalizer · 编译器究竟固定了哪些输入

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs) · 458 行 · 16 段 · 19 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

相同的 IR 在换过 libNVVM 或 libdevice 后可能生成不同代码。工具身份不明时不提供可复用的产物摘要。　[L148–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L148-L170)

<details>
<summary>逐段核对原文（16 段）</summary>

上一层只看见 NVVM IR、目标和选项。本层还要指定采用的 libNVVM 和 libdevice 内容，约束两份模块的顺序与指针方言。Rust 的 Arc 让重复编译复用只读材料，每个编译请求再新建 Program。

## 按源码顺序

**[L1–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L1-L31)**　进程槽存 LoadedNvvmTool，它包含库与可选摘要。NvvmCompiler 另外持有 libdevice 的共享字节和必有的摘要。持有原字节让下一次编译看到的恰是当初计算摘要的内容。

**[L32–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L32-L62)**　默认 discover 进入通常的工具搜索。discover_in_toolkit 为处在指定工具链内的宿主保留另一条入口，两种材料都从指定根目录选择，避开全局工具槽。这条路径不提供库摘要，不能得到完整的缓存来源。

**[L63–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L63-L80)**　discover_with_expected 每次都查找和读取 libdevice 后再申请工具。库可以已固定，libdevice 却是这次读取的内容，切换进程环境时要分别确认它们。

**[L81–111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L81-L111)**　pinned_tool_provenance 需要现成摘要和可确认的打开文件。libnvvm_digest 在读取时再检查文件，libdevice_digest 只读已保存的值。provenance_digest 组合本阶段真正使用的两种材料。

**[L112–137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L112-L137)**　compile_nvvm_ir_to_ltoir 先验名字和非空，在工具身份前后检查包围下校验方言。每次创建新 Program，先加入 libdevice.10.bc，再加用户模块。

**[L138–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L138-L147)**　这里直接以 compile 判断能否接受。源码注明同一安装的 verify 入口可能拒绝 compile 能处理的原子加载与存储。把可选验证无条件当成前置关卡会缩小实际支持范围。

**[L148–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L148-L170)**　artifact_digest 收集模块名、字节、选项与两份工具材料，未知库身份时不提供值。current_nvvm_tool_digest 只在保留的库文件未变时返回缓存的内容摘要。

**[L171–203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L171-L203)**　validate_nvvm_frontend 先要求 IR 版本精确为 2.0。有 LLVM 查询结果时按目标区分必须为 7 和必须不为 7。没有这一可选查询时，就把剩余合法性留给真实编译。

**[L204–234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L204-L234)**　load_nvvm_tool 用锁内外两次读取固定首个成功加载的实例，锁中毒时取回保护器继续。加载失败可以重试。得到摘要后再次核对打开文件，发生变化便不提供可复用身份。

**[L235–256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L235-L256)**　loaded_tool_digest 仅从真实文件句柄读，未知文件或读取失败只在 CUDA_OXIDE_VERBOSE 下给原因。调用者可以继续编译，不能再用它建立可靠的工具缓存。

**[L257–276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L257-L276)**　loaded_tool_digest_with_expected 只有完整 Unix 身份且与本地打开文件匹配，才借用上游已经计算的值。Windows 即使路径、长度和修改时间相同，也会重新读文件。report_changed_tool 同样通过可选诊断提示。

**[L277–296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L277-L296)**　nvvm_ir_artifact_digest_parts 明写模块顺序，把调用将使用的选项逐个加入。顺序变化或翻译规则变化都可能改变下游结果。

**[L297–332](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L297-L332)**　一个现代指针输入有设备作用域 acquire 原子读，另一个故意把整数和指针混做 add 操作数。这两个例子把“可接受的低层指令”和“类型错误”分开。

**[L333–385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L333-L385)**　改名、改 IR、改开关、替换任一工具材料、换架构或完整调试，都分别与同一基线作比较。

**[L386–432](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L386-L432)**　测试用固定的假上游值观察是否真的发生复用。匹配时还要区分 Unix 与其他平台，另一文件或缺任一组 Unix 身份信息时按本地内容求值。

**[L433–458](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L433-L458)**　实机用例要求原子读编出非空 LTOIR，坏 IR 的失败点恰好是 nvvmCompileProgram。这不保证 LTO 后原子操作还在，需要下一层的反汇编或执行证据。

</details>

<details>
<summary>按函数名查定义（19 项）</summary>

## 直接查定义

[`NvvmCompiler::discover` L34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L34-L36) · [`NvvmCompiler::discover_in_toolkit` L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L43-L61) · [`NvvmCompiler::discover_with_expected` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L63-L79) · [`NvvmCompiler::pinned_tool_provenance` L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L81-L88) · [`NvvmCompiler::libnvvm_digest` L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L91-L99) · [`NvvmCompiler::libdevice_digest` L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L102-L104) · [`NvvmCompiler::provenance_digest` L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L107-L110) · [`NvvmCompiler::compile_nvvm_ir_to_ltoir` L113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L113-L146) · [`NvvmCompiler::artifact_digest` L149](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L149-L163) · [`current_nvvm_tool_digest` L166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L166-L169) · [`validate_nvvm_frontend` L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L171-L202) · [`load_nvvm_tool` L204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L204-L233) · [`loaded_tool_digest` L235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L235-L255) · [`loaded_tool_digest_with_expected` L257](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L257-L267) · [`report_changed_tool` L269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L269-L275) · [`nvvm_ir_artifact_digest_parts` L277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L277-L295) · [`tests::nvvm_digest_covers_module_name_bytes_options_and_libdevice` L334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L334-L384) · [`tests::expected_digest_is_reused_only_for_the_matching_descriptor_identity` L387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L387-L431) · [`tests::live_compile_accepts_atomic_load_and_rejects_malformed_ir` L435](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L435-L457)

</details>
