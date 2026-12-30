# cuda-artifact-finalizer · 设备链接怎样把编译、验收和报告分离

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs) · 579 行 · 19 段 · 24 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

复用链接结果前要确认实际使用了哪份工具。LTOIR 链接和 PTX 汇编依赖的工具不同，产物摘要也要分开算。　[L261–292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L261-L292)

<details>
<summary>逐段核对原文（19 段）</summary>

建议把本文件和 [核对期望入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L24-L56)、[提取诊断](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/diagnostics.rs#L42-L76) 并排读。链接器完成只是中间状态。失败恢复能撤掉诊断开关，但不能降低对可执行结果的要求。

## 按源码顺序

**[L1–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L1-L37)**　LoadedLinkerTool 对应一份已加载的库与可选内容摘要。进程级 OnceLock 放成品，另一个锁只保护首次加载。LinkReport 把镜像、原始日志和结构化资源列表放在一起。

**[L38–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L38-L57)**　LtoLinker 只持工具的 Arc。调用 discover 不需要先装入 libNVVM 或 Driver。只有 LTOIR 或 PTX 的程序可以跳过生成 IR 的工具。

**[L58–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L58-L83)**　pinned_tool_provenance 提供给其他进程的提示还需要从原文件采集身份。nvjitlink_digest 查询前检查文件是否未变，无法确认便返回 None。provenance_digest 再加入链接路线及算法版本。

**[L84–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L84-L114)**　link_ltoir 使用正常选项，最后只拿 image。with_report 路径要拿到新的工具日志，cubin 路线会绕过厂商 JIT 缓存。注释在 13.3 上观察到 -v 改变了注记段，机器码相同，整个文件可以不同。

**[L115–143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L115-L143)**　link_ltoir_with_report 与普通版共用 link_ltoir_impl。先核对非空有序输入和各名字，再明确 InputType::Ltoir。是否收集报告独立于是否要求入口。

**[L144–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L144-L169)**　link_ptx_to_cubin 只接受一份 PTX。先用 logical_ptx 做与缓存计算相同的规范检查，但仍把原始输入交给底层统一补终止符。输出固定 cubin，不隐式打开 LTO。

**[L170–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L170-L207)**　link_inputs 在一次工具身份检查范围内完成普通链接或降级。仅当请求报告且底层报未识别选项时，关闭报告再试一次。错误码本身没有指出是哪个选项，重试仍会保留所有语义配置。

**[L208–233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L208-L233)**　run_link 按输入种类构建参数，诊断参数最后附加。先持有字符串，再取字符串视图传给 Linker。逐个 add，不排序，不按名字去重。

**[L234–260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L234-L260)**　按输出类型调用不同的完成方法。cubin 查结构，PTX 先查非空，然后两种格式都交给期望内核检查。通过之后才从日志提取资源数据。未请求解析时仍可能有底层日志。

**[L261–292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L261-L292)**　artifact_digest 针对 LTOIR 使用实装链接库摘要。ptx_artifact_digest 先校验与规范化输入，借 Result 区分格式错误和本次无法可靠产出缓存身份。前一个辅助函数没有执行输入合法性验证。

**[L293–312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L293-L312)**　current_linker_tool_digest 先核对库状态，再回传原摘要。validate_inputs 区分零输入、名字中间带 NUL 与数据长度为零。

**[L313–331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L313-L331)**　logical_ptx 复用 nvjitlink-sys 的文本规则，把中间 NUL 转成这里的错误，并额外拒绝去掉终止符后的空文本。这个入口也被独立汇编器复用。

**[L332–362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L332-L362)**　load_linker_tool 先读缓存，再加锁重查，避免并发首次打开两次。打开失败不会污染成功槽。计算摘要后又查一次已打开文件，状态变了就放弃摘要。已有实例直接复用，后一次握手不会替换进程内的库。

**[L363–389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L363-L389)**　ltoir_artifact_digest_parts 将规则、路线、输出种类、按原顺序出现的每一对名字和字节、语义选项、工具摘要串起来。期望入口名单是验收条件，调用缓存时仍需检查。

**[L390–407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L390-L407)**　ptx_artifact_digest_parts 换成单个规范化 PTX 与独立的选项列表，使用另一条路线名。相同源字节交给独立 ptxas 还会再换路线。

**[L408–470](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L408-L470)**　LTOIR 用例逐项改变输入次序、诊断名、目标、调试、库身份、输出类型与收缩选择。即使两个对象今天恰好生成相同代码，这些请求仍应可区分。

**[L471–517](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L471-L517)**　零模块、空载荷、坏名字对应三种错误。PTX 另单独改变名字、内容、收缩和链接库，验证其各自进入请求身份。

**[L518–538](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L518-L538)**　对有无一个终止符的 PTX 应得到相同正文。中间 NUL、双结尾与只含 NUL 三例区分截断风险和空输入。

**[L539–579](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L539-L579)**　实机用例提供一条带 acquire 与 GPU 作用域的全局读，编到 sm_80，要求 acquire_load 作为入口留存并检验镜像。只覆盖编译与入口，未测试并发可见性。

</details>

<details>
<summary>按函数名查定义（24 项）</summary>

## 直接查定义

[`LtoLinker::discover` L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L46-L48) · [`LtoLinker::discover_with_expected` L50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L50-L56) · [`LtoLinker::pinned_tool_provenance` L58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L58-L65) · [`LtoLinker::nvjitlink_digest` L68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L68-L76) · [`LtoLinker::provenance_digest` L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L79-L82) · [`LtoLinker::link_ltoir` L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L86-L96) · [`LtoLinker::link_ltoir_with_report` L115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L115-L123) · [`LtoLinker::link_ltoir_impl` L125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L125-L142) · [`LtoLinker::link_ptx_to_cubin` L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L146-L168) · [`LtoLinker::link_inputs` L170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L170-L206) · [`LtoLinker::run_link` L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L208-L259) · [`LtoLinker::artifact_digest` L262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L262-L272) · [`LtoLinker::ptx_artifact_digest` L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L275-L290) · [`current_linker_tool_digest` L293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L293-L296) · [`validate_inputs` L298](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L298-L311) · [`logical_ptx` L318](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L318-L330) · [`load_linker_tool` L332](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L332-L361) · [`ltoir_artifact_digest_parts` L363](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L363-L388) · [`ptx_artifact_digest_parts` L390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L390-L406) · [`tests::link_digest_preserves_input_order_names_output_and_policy` L413](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L413-L469) · [`tests::input_validation_rejects_zero_inputs_empty_data_and_nul_names` L472](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L472-L485) · [`tests::ptx_digest_covers_name_bytes_policy_and_linker_identity` L488](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L488-L516) · [`tests::ptx_normalization_ignores_one_terminator_and_rejects_interior_nuls` L519](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L519-L536) · [`live_tests::live_ptx_pipeline_compiles_acquire_load_to_cubin` L567](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L567-L578)

</details>
