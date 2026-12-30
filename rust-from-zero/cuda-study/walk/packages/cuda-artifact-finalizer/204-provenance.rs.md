# cuda-artifact-finalizer · 父子进程如何对一次编译达成一致

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs) · 597 行 · 19 段 · 27 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

组合摘要自洽只说明记录中的字段相互匹配。父子进程还得核对本次实际使用的工具。　[L135–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L135-L169)

<details>
<summary>逐段核对原文（19 段）</summary>

Cargo 决定是否重建时与后端真正调用库时可能处于不同进程。交接信息解决哪些材料预期相同的问题。打开文件后的身份和最终调用前后检查解决本次实际使用了什么的问题。

## 按源码顺序

**[L1–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L1-L32)**　摘要编码自身是 v1，产物生成规则为 v2。前者定义如何组合字段，后者由维护者在调用、输入顺序、选项和输出规则改变时更新。ToolProvenance 将可缺的两个库来源与完整 libdevice 值分开。

**[L33–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L33-L55)**　ToolFileIdentity 给文件长度、修改时间和可选的 Unix 设备号、inode、状态变更时刻命名。禁止未知序列化字段，使两端协议不一致时能及早报错。

**[L56–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L56-L90)**　capture 从打开的文件读取元数据。无法取得时间或时间早于纪元时不能构造身份。非 Unix 平台四个扩展字段全部为空。

**[L91–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L91-L105)**　matches_file 重采集再逐字段比较。has_unix_identity 要求四个可选字段全部存在。前者即使为真，也不足以单独触发上游摘要复用。

**[L106–134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L106-L134)**　PinnedToolProvenance 将一个库的内容与文件身份成对关联。MaterializerHandshakeV1 汇总两份配对信息、libdevice 摘要和组合结果，不跨进程传动态库句柄。

**[L135–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L135-L169)**　new 从三个内容摘要计算组合值。has_consistent_provenance 复算并核对协议版本。它不核对文件字段，也看不到本次实际已装入的库。调用者还需对照本地来源。

**[L170–178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L170-L178)**　recipe_digest 只代表固定规则字节，digest_bytes 用于任意一段已持有的内容。规则升级会影响所有包含它的身份计算。

**[L179–206](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L179-L206)**　with_revalidated_tool_identity 在无已知摘要时直接调用，缓存策略由外层负责。有确切身份时先检查再执行，连调用返回 Err 也会执行第二次检查。后置身份变化优先于原结果或原错误。

**[L207–226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L207-L226)**　digest_file_handle 把检查中间状态的钩子留给内部辅助函数。先要求打开的是普通文件并采集快照，再以 64 KiB 分块读取。

**[L227–259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L227-L259)**　Unix 走显式偏移读取，系统调用被打断就重试，偏移累加检查上溢。其他平台复制句柄再定位到开头顺序读取，两条分支最终都以读到的实际字节更新状态。

**[L260–300](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L260-L300)**　真正交回之前，重查同一文件的元数据，前后快照不同返回 InvalidData。FileSnapshot 在 Unix 还记录设备、inode 与状态变更时刻。这里比较可见元数据，不会把同一个路径重新打开后读另一份文件。

**[L301–335](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L301-L335)**　StableDigest 的字段编码带标记、标签长度、标签、值长度和值，最后加结束标记。长度统一为大端 u64，避免与主机指针宽度绑定。一个标签可以重复多次，加入顺序保留。

**[L336–365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L336-L365)**　common_provenance_digest 用三种材料。compiler_provenance_digest 只要求前端与 libdevice，linker_provenance_digest 只要求链接库。减少无关工具变化引起的缓存失效。

**[L366–406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L366-L406)**　测试核对不同路线和内容变化，再把同一串字符按 ab 与 c、a 与 bc 两种边界以及相反顺序传入，要求三种请求可区分。

**[L407–458](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L407-L458)**　example_file_identity 生成填满 Unix 字段的示例。序列化测试逐个检查协议字段名与完整往返，额外插入一个未声明字段必须失败。

**[L459–512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L459-L512)**　分别改动一个库摘要和版本，让未更新的组合值失效。下一个测试只在调用后改变工具身份，断言执行恰一次、身份比较两次且成功产物被丢弃。

**[L513–541](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L513-L541)**　路径替换实验先打开旧文件，再给同名路径安排新文件。老句柄与重开后的句柄读到不同版本，说明把路径缓存下来与保留原文件的意义不同。

**[L542–572](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L542-L572)**　原地更新测试让内容变化，Unix 还确认 inode 不变。再次从文件求值应反映新字节。只看 inode 不足以表达内容。

**[L573–597](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L573-L597)**　通过钩子在读取后、最终重新核对前写入更长版本，要求得到具体的 InvalidData。这个确定时序的测试不需要依靠线程碰巧交错。

</details>

<details>
<summary>按函数名查定义（27 项）</summary>

## 直接查定义

[`ToolFileIdentity::capture` L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L57-L89) · [`ToolFileIdentity::matches_file` L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L91-L93) · [`ToolFileIdentity::has_unix_identity` L98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L98-L103) · [`MaterializerHandshakeV1::new` L140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L140-L156) · [`MaterializerHandshakeV1::has_consistent_provenance` L159](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L159-L167) · [`recipe_digest` L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L171-L173) · [`digest_bytes` L175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L175-L177) · [`with_revalidated_tool_identity` L187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L187-L205) · [`digest_file_handle` L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L208-L210) · [`digest_file_handle_with_post_read` L212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L212-L269) · [`FileSnapshot::capture` L284](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L284-L298) · [`StableDigest::new` L307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L307-L311) · [`StableDigest::field` L313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L313-L322) · [`StableDigest::finish` L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L324-L327) · [`length_prefix` L330](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L330-L334) · [`common_provenance_digest` L336](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L336-L347) · [`compiler_provenance_digest` L349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L349-L356) · [`linker_provenance_digest` L358](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L358-L364) · [`tests::provenance_is_route_specific_and_content_sensitive` L375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L375-L387) · [`tests::stable_digest_distinguishes_field_boundaries_and_order` L390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L390-L405) · [`tests::example_file_identity` L407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L407-L417) · [`tests::materializer_handshake_serializes_with_named_fields` L420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L420-L457) · [`tests::materializer_handshake_rejects_changed_fields_and_versions` L460](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L460-L479) · [`tests::post_call_tool_change_rejects_the_operation_result` L482](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L482-L511) · [`tests::tool_digest_stays_bound_to_open_file_after_path_replacement` L514](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L514-L540) · [`tests::tool_digest_changes_after_in_place_content_change` L543](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L543-L571) · [`tests::metadata_change_between_read_and_validation_rejects_digest` L574](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L574-L596)

</details>
