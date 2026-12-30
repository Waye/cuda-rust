# cuda-artifact-finalizer · 为何把编译和链接从驱动装载中分开

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs) · 633 行 · 23 段 · 19 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

先完成设备编译和链接，再把可装载的结果交给驱动。资源报告是附加信息，缺失日志时不能推断溢出量为零。　[L240–264](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L240-L264)

**接着读**　[编译](202-nvvm.rs.md) → [链接](201-link.rs.md) → [核对入口](199-entries.rs.md)

<details>
<summary>逐段核对原文（23 段）</summary>

构建时想把 NVVM IR 固化为 cubin，运行时也可能拿到同样的 IR。把相同策略放进不依赖 CUDA Driver 的库，可以在两处复用同一条编译与链接链。工具仍需安装，生成成功与能否在当前 GPU 上加载是两件需要分开测的事。

## 按源码顺序

**[L1–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L1-L41)**　八个内部模块把资源诊断、入口、链接、NVVM 编译、选项、来源、独立汇编和镜像验证拆开。外部可以只用 PtxAssembler，也可以用完整的 Finalizer。

**[L42–79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L42-L79)**　FinalizerError 保留底层 libNVVM 与 nvJitLink 的错误来源。独立 ptxas 又区分找不到文件、候选身份或版本不符、真正汇编失败，给不同排查路径。

**[L80–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L80-L112)**　找不到 libdevice 与读取具体文件失败分开。工具能打开仍可能不支持这里的 NVVM IR 2.0 或预期 LLVM 方言，单有一个 CUDA 安装目录不足以接受输入。

**[L113–137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L113-L137)**　输入名字的内部 NUL、空内容、PTX 内嵌 NUL、完全没有模块是输入问题。返回损坏 cubin 或空 PTX 则发生在输出一侧。

**[L138–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L138-L160)**　MissingKernels 给出实际入口数和缺失名单。UnreadableEntryInventory 表示连清点都做不到。二者都不能用“链接工具返回成功”来消除。

**[L161–173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L161-L173)**　工具身份变化意味着输出无法归属到既有构建条件，握手内部不一致则在更早阶段被拒绝。这里区分本地文件与上游传入的摘要提示。

**[L174–189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L174-L189)**　Finalizer 持有 NvvmCompiler 与 LtoLinker。discover 分别发现编译器、libdevice 和链接器。独立 PTX 汇编器没有进入这个结构，避免所有调用都需要全部工具。

**[L190–208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L190-L208)**　discover_with_handshake 先验提示本身一致，再让两个组件使用已知文件身份。新打开文件仍须在本进程核对。最终语义摘要与预期是否一致由调用者确认。

**[L209–218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L209-L218)**　materializer_handshake 需要两端都能提供带文件身份的来源，缺一项就返回 None。另附本次使用的 libdevice 摘要。

**[L219–239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L219-L239)**　`materialize_nvvm_ir` 先编到内存 LTOIR，按模块名追加 .ltoir 得到一项 NamedInput，要求链接输出 Cubin，并一路带着期望内核名单。

**[L240–264](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L240-L264)**　materialize_nvvm_ir_with_report 沿同一条编译链，最后改走带诊断的链接。为兼容部分工具，报告是尽力提供，日志缺失不能解释成零溢出。

**[L265–304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L265-L304)**　link_ltoir 与 link_ltoir_with_report 是可跳过 IR 编译的两条入口，接受有序输入与期望输出种类。compiler 和 linker 还分别向调用方借出已有组件。

**[L305–323](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L305-L323)**　provenance 把两份库摘要与 libdevice 摘要组成同一来源。任一动态库来源未知时 provenance_digest 不生成完整摘要，避免把缺省值当作已知身份。

**[L324–343](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L324-L343)**　nvvm_ir_artifact_digest 复用已发现的来源，交出构建前就可求值的调用。这里同时传原模块名和后续链接时看到的模块名。

**[L344–378](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L344-L378)**　nvvm_ir_artifact_digest_with_provenance 先求编译计划摘要，再以该值代替尚未生成的 LTOIR 参与链接计划。最后加生成规则、路线和两阶段计划。能在编译前算出是缓存判等的关键。

**[L379–398](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L379-L398)**　ltoir_artifact_digest_with_provenance 只用链接阶段的实际依赖。validate_name 单查内部 NUL，防止诊断名进 C API 后被提前截断。

**[L399–426](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L399-L426)**　live_tests 的最小 IR 把 kernel 放入 @llvm.used，且带 kernel 注解与版本。前者关系到 LTO 是否保留定义，后者声明入口语义。仅看头部或输出非空都可能误判。

**[L427–479](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L427-L479)**　需要真实工具的测试默认忽略。这里固定 sm_86，对三组收缩与调试选择先生成 LTOIR，再分别链接 cubin 与 PTX。既要求合法镜像，也显式检查 kernel 和 .entry kernel。

**[L480–512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L480-L512)**　反例仅删除 @llvm.used。针对相同的期望 kernel，两种输出都应触发 MissingKernels 且 present 为 0。它能检验错误是否穿透至调用者。

**[L513–548](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L513-L548)**　spilling_kernel_nvvm_ir 生成一组并行存活的加载值，多轮在相邻位置之间乘加，最后全部存回。让值的活跃期重叠，便于制造寄存器压力。

**[L549–573](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L549-L573)**　生成器给该内核写保留列表、入口和 maxnreg。缺了可达性约束，即使数学表达式复杂，也可能没有实际函数留下。

**[L574–605](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L574-L605)**　取 64 个值、4 轮、寄存器上限 32，使用 with_report。除镜像有效外显式要求得到日志和指定入口对应的资源行。这是对诊断通道的测试。

**[L606–633](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L606-L633)**　解析到的寄存器数必须落在 1 到 32，有 spill，栈、溢出写、溢出读的大小分别落在合理区间。这些数字来自工具的静态报告，无法直接代表一次运行实际传了多少字节。

</details>

<details>
<summary>按函数名查定义（19 项）</summary>

## 直接查定义

[`Finalizer::discover` L183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L183-L188) · [`Finalizer::discover_with_handshake` L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L197-L207) · [`Finalizer::materializer_handshake` L211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L211-L217) · [`Finalizer::materialize_nvvm_ir` L221](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L238) · [`Finalizer::materialize_nvvm_ir_with_report` L246](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L246-L263) · [`Finalizer::link_ltoir` L267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L267-L276) · [`Finalizer::link_ltoir_with_report` L284](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L284-L293) · [`Finalizer::compiler` L296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L296-L298) · [`Finalizer::linker` L301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L301-L303) · [`Finalizer::provenance` L306](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L306-L312) · [`Finalizer::provenance_digest` L315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L315-L322) · [`Finalizer::nvvm_ir_artifact_digest` L325](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L325-L341) · [`nvvm_ir_artifact_digest_with_provenance` L348](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L348-L377) · [`ltoir_artifact_digest_with_provenance` L380](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L380-L387) · [`validate_name` L389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L389-L397) · [`live_tests::live_pipeline_accepts_toolkit_cubins_and_emits_ptx_for_both_fma_policies` L429](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L429-L478) · [`live_tests::live_link_fails_when_nvjitlink_drops_an_expected_kernel` L485](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L485-L511) · [`live_tests::spilling_kernel_nvvm_ir` L516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L516-L572) · [`live_tests::live_link_report_parses_ptxas_resource_usage_for_a_spilling_kernel` L576](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L576-L632)

</details>

<details>
<summary>同包文件与测试（8 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs](198-diagnostics.rs.md)<br>cuda-artifact-finalizer · 从两种编译日志取同一种资源报告 | 223 | 9 | 10 |
| [cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs](199-entries.rs.md)<br>cuda-artifact-finalizer · 为什么有了合法镜像还要清点入口 | 291 | 13 | 15 |
| [cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs](201-link.rs.md)<br>cuda-artifact-finalizer · 设备链接怎样把编译、验收和报告分离 | 579 | 19 | 24 |
| [cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs](202-nvvm.rs.md)<br>cuda-artifact-finalizer · 编译器究竟固定了哪些输入 | 458 | 16 | 19 |
| [cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs](203-options.rs.md)<br>cuda-artifact-finalizer · 同一个编译选择如何送达三套工具 | 362 | 11 | 19 |
| [cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs](204-provenance.rs.md)<br>cuda-artifact-finalizer · 父子进程如何对一次编译达成一致 | 597 | 19 | 27 |
| [cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs](205-ptx.rs.md)<br>cuda-artifact-finalizer · 同样的 PTX 交给独立进程时多了什么 | 840 | 28 | 35 |
| [cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs](206-validation.rs.md)<br>cuda-artifact-finalizer · cubin 验证到底保证了什么 | 305 | 12 | 11 |

</details>
