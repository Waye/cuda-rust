# 底层指令与 ABI 身份 · 源码批注

[回到正文](../atlas/intrinsics.md) · [所有章节](../atlas/README.md)

按文件和定义行排序。第一个链接定位定义，后文解释它要保持的条件、失效情况或设计代价。

## `cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs`

- [`run` · L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L16-L54)　先校验当前目录能完整解析，再拿 Git 基准逐本比对。已有账本不能消失，新引入的版本也不能一开始就放入墓碑。仅看当前提交无法检查这些随时间变化的约束。

- [`validate_ledger_shape` · L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L64-L135)　固定前缀与四位数字使字符串字典序和编号顺序一致。严格递增一次检查顺序与唯一性，文件名还必须和文件内容里的 ABI 版本一致。

- [`validate_history` · L215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L215-L275)　先验证旧前缀，再接纳更大的新编号。撤销有效条目需要保留 tombstone，使旧程序无法因为编号复用而静默执行另一条操作。

- [`ensure_identity_unchanged` · L277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L277-L305)　catalog ID、operation key 和原始 Rust 签名共同确定身份。指令含义改变与参数类型改变分别有自己的报错，不会被‘编号没改’掩盖。

- [`tests::exact_entries_may_be_preserved_and_higher_ids_appended` · L334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L334-L338)　这是合法演化的正例。保留所有旧条目后追加新 ID 必须成功，否则兼容性检查会阻止无害扩展。

- [`tests::active_entry_may_be_tombstoned_without_identity_changes` · L341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L341-L346)　保留操作身份同时把 active 变为 tombstone，证明删除能力和回收编号被刻意区别对待。

- [`tests::identity_changes_and_tombstone_resurrection_are_rejected` · L349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L349-L368)　用改 operation key 和重新启用墓碑构造两类反例。前者改变语义，后者改变编号的历史含义。

- [`tests::raw_rust_safety_arguments_and_result_are_immutable` · L371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L371-L406)　单独改变安全标记、参数列表和返回值，分别要求在原始 Rust 签名检查上失败。即使底层寄存器不变，unsafe 的变化也影响调用方义务。

- [`tests::entries_cannot_be_removed_reordered_or_backfilled` · L409](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L409-L419)　删旧项、交换旧项和插入较小 ID 都会破坏追加式历史。把这三类编辑与允许追加的测试配对阅读，能确定账本真正维护的约束。

## `cuda-oxide/crates/cuda-intrinsics-gen/src/coverage.rs`

- [`compute` · L178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/coverage.rs#L178-L235)　以 pinned 的 imported 与 catalog 两份 JSON 计算名字集合。明确排除且未生成的记录单列，因此这里统计的是目录收录情况，不能转换成 GPU 测试覆盖率。

## `cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs`

- [`unindexed_overlay_shards` · L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L62-L104)　对照分片清单和递归找到的 TOML。只遍历清单发现不了忘记登记的新文件。反过来，两个集合异常为空时也不应给出干净的对账结果。libdevice 数学指令走单独入口。

- [`run` · L140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L140-L194)　同一份 catalog 文本与摘要传给所有渲染器，Rust 文件统一格式化后再比较。check 分支同时发现应存在但不同的文件与不应存在的遗留文件。先校验未登记分片，避免整次生成貌似成功却遗漏一组指令。

- [`stale_generated_outputs` · L196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L196-L207)　用本次输出全集作参照寻找遗留文件，解决删除一项定义后旧产物仍可被下一次编译包含的问题。删除操作在外层生成模式才会发生。

## `cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs`

- [`try_main` · L47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs#L47-L129)　先取出可能出现在任意位置的仓库路径，再按子命令分派。generate 与 check 共用同一函数，布尔量隔开写盘和验收，避免两条路线逐渐产生不同的派生文件。

## `cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs`

- [`bind_generated_abi_ids` · L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L48-L77)　仅为缺少显式编号的记录回填 ID。按 catalog ID 取 active 条目后，还比较 operation_key 和 raw_rust_signature，阻止名字相同但语义或类型已变的操作继承旧编号。

- [`validate_abi_ledger` · L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L79-L165)　账本校验独立于最终打印器，在多个下游拿到编号前先核对版本与条目。这样格式正确但身份冲突的输入在源头失败。

- [`raw_rust_signature` · L197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L197-L203)　把策略缩减成原始 ABI 真正要固定的调用接口，包括 Rust 安全性、入参和返回值。文档及公开路径的变动和这个身份的变动由此可以分开。

- [`canonical_rust_path` · L229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L229-L231)　将 ABI 世代放进命名空间，将条目标识放在函数名位置。导入器可分清版本未知和本版本编号未知，用户仍可使用可读别名。

## `cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs`

- [`resolve` · L72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L72-L140)　逐条联结策略、上游声明和以 profile 加 ID 索引的证据。正向要求选定后端的证据存在，反向检查孤立证据。于是不能只改一条 JSON 把缺乏后端支持的操作加入目录。

- [`validate_candidate_target` · L681](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L681-L724)　硬件与 PTX 版本是两道独立条件。先规范目标描述，再按特定 MMA 规则或一般规则计算 PTX 下限，最后仍检查硬件集合，防止把版本足够误当成硬件必然支持。

## `cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs`

- [`i0070` · L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs#L18-L22)　一个 u32 承载两个 bf16 通道。占位函数保住 Rust 签名，目录中的向量化浮点语义才说明两半分别取绝对值。直接在主机调用会触发 unreachable!。

- [`i0343` · L14133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs#L14133-L14137)　分配的是 tensor memory 列，结果地址写入共享内存指针。除指针合法外，整个 warp 必须统一参与，且内核的 CTA 组模式须一致。目录列举的架构不包括本机探测的 sm_120a。

- [`i0001` · L18765](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs#L18765-L18769)　没有输入参数也能产生不同线程的结果，因为它读取特殊寄存器 %tid.x。返回值局限于当前块，只有再结合块编号和块宽才能构成常见的一维全局索引。

## `cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs`

- [`tests::public_abs_bf16x2_reexports_abi_i0070` · L1192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs#L1192-L1196)　两个变量都先按 fn(u32) -> u32 做类型检查，随后比较函数地址。该测试可以验证此构建的入口对应关系，不会验证 packed 数值结果。

- [`tests::public_tcgen05_alloc_reexports_abi_i0343` · L7254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs#L7254-L7258)　两个指针都标注成 unsafe fn，测试只比较其地址。这个测试在不支持该条硬件指令的机器上也能通过，不构成实际执行证据。

- [`tests::public_thread_idx_x_reexports_abi_i0001` · L9011](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs#L9011-L9015)　公共 thread_idx_x 名字和 i0001 在相同类型下指向同一地址。这一断言不读取任何实际线程的寄存器。

## `cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs`

- [`classify_raw_intrinsic` · L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L77-L98)　从真实定义沿父节点恢复规范路径，避免用用户 import 的别名做语义识别。先过滤 crate 名称可以让普通函数绕开整张指令表。

- [`classify_raw_intrinsic_path` · L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L100-L115)　已知编号、错误 ABI 世代、未知编号和非指令库分开。前三类属于指令协议，最后一类留给普通函数路径。

- [`require_supported_raw_intrinsic` · L117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L117-L137)　把四类身份收敛为 Some、None 和有位置的错误。未知编号不能回落为普通调用，否则可能把本应替换掉的占位函数编入内核。

- [`try_dispatch_generated_intrinsic` · L5689](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L5689-L6288)　按指令家族尝试生成对应操作。Option 允许未命中时继续分派，Result 则保留已命中但参数不合法的错误。两种失败的后续动作不同。

## `cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/sreg.rs`

- [`try_dispatch` · L38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/sreg.rs#L38-L808)　特殊寄存器读操作的多个名字进入同一匹配分支。i0001 先检查零实参，发出带 v1:i0001 标记的 ReadPtxSregTidXOp，并携带目标值和基本块信息。
