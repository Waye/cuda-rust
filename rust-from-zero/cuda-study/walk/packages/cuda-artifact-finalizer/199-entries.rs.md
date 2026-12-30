# cuda-artifact-finalizer · 为什么有了合法镜像还要清点入口

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs) · 291 行 · 13 段 · 15 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

编译成功的镜像仍可能缺少要启动的内核。传入期望入口才能发现遗漏，空列表会直接跳过检查。　[L24–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L24-L41)

<details>
<summary>逐段核对原文（13 段）</summary>

## 按源码顺序

**[L1–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L1-L23)**　工具可能成功交回没有所需 kernel 的镜像。实现为 ELF64 节头、符号项、函数类型和 CUDA 入口标志定义常量。此处关心的集合比“所有可见函数”更窄。

**[L24–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L24-L41)**　require_expected_kernels 在期望为空时直接成功，连解析都不会做。非空时按输出分别求入口名，读取失败和确实少了几个名字分开报告。缓存命中时需由复用方调用。

**[L42–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L42-L57)**　对每个预期做成员查询，返回缺失者和实际数量。允许额外入口。这里没有证明签名、参数 ABI 或执行行为。

**[L58–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L58-L88)**　expected_kernels_sidecar_text 固定头部并逐名一行写出，方便文件路线与嵌入路线带上同样的期望。写端的名字检查是 debug_assert。parse_expected_kernels_sidecar 严格检查头部、空名和空白。

**[L89–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L89-L108)**　cubin_entry_names 取 ELF 节表起点和节数，遍历类型为 SYMTAB 的节，从 sh_link 找它自己的字符串表。没有符号表得到空列表，读取失败得到 None。

**[L109–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L109-L127)**　按 24 字节切符号项，拒绝残项。只接受 st_info 的函数种类且 st_other 置 0x10。随后从对应表中读取以零终止的 UTF-8 名字。仅仅全局可见不足以成为入口。

**[L128–142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L128-L142)**　ptx_entry_names 允许末尾有一个 NUL。先验 UTF-8，再交 ptx-parse 挑出 CallableKind::Entry，因此同名 .func 不会误报可启动。

**[L143–167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L143-L167)**　file_range 根据节头内偏移和长度取切片。read_u16、read_u32、read_u64 统一按小端解释。这里处理清点所需字段，完整镜像形状另查 [结构验证](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L1-L36)。

**[L168–185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L168-L185)**　cubin_with_symbols 只构造最小样本，字符串表和符号表预留空首项，给每个符号记录名字偏移与标志。它使测试无需 CUDA 工具链也能诱发“少一个入口”。

**[L186–214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L186-L214)**　在 ELF 头中填类型、机器号、节表长度和位置。符号节用索引 2 找到字符串表，数据分区放在三份节头后面。这个样本用于验证解析，不能用来执行。

**[L215–248](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L215-L248)**　有启动标记的全局函数、普通局部函数、普通全局函数三者只列第一项。空镜像仍可结构合法，缺一个或部分缺失时诊断包含实际 present 数，名单齐全则通过。

**[L249–277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L249-L277)**　PTX 样本里放 helper 和 kernel，只能把后者计入。旁文件检查两个名字和空清单往返，错头和空行必须失败。

**[L278–291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L278-L291)**　对不能读的 PTX 和 ELF，期望非空应报错。相同坏 PTX 配空期望直接成功，明确这个接口的保护范围。

</details>

<details>
<summary>按函数名查定义（15 项）</summary>

## 直接查定义

[`require_expected_kernels` L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L29-L56) · [`expected_kernels_sidecar_text` L65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L65-L73) · [`parse_expected_kernels_sidecar` L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L77-L87) · [`cubin_entry_names` L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L92-L126) · [`ptx_entry_names` L130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L130-L141) · [`file_range` L144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L144-L148) · [`read_u16` L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L150-L154) · [`read_u32` L156](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L156-L160) · [`read_u64` L162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L162-L166) · [`tests::cubin_with_symbols` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L174-L213) · [`tests::cubin_inventory_lists_only_entry_flagged_functions` L219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L219-L226) · [`tests::a_dropped_kernel_fails_the_link_even_in_a_well_formed_image` L229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L229-L247) · [`tests::ptx_inventory_requires_entries_not_device_functions` L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L250-L259) · [`tests::the_kernels_sidecar_round_trips_and_rejects_other_text` L262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L262-L276) · [`tests::an_unreadable_inventory_fails_closed_and_no_expectation_checks_nothing` L279](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L279-L290)

</details>
