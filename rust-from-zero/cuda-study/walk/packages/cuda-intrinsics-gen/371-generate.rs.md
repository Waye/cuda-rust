# 生成器 · 为什么只比较 catalog 会漏掉整族新指令

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs) · 370 行 · 18 段 · 13 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [main.rs](README.md)

把磁盘上的生成文件与索引反向比对，才能发现整组漏登。只遍历索引内部永远看不到缺项。　[L85–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L85-L105)

<details>
<summary>逐段核对原文（18 段）</summary>

做个纸面反例。在 overlay 目录新写一份合法文件，却忘记把文件名放进清单。按清单读取时新旧输出完全相同，ABI 账本也没有新记录，普通快照测试会通过。这个文件用两次反向枚举把输入和输出各补了一道检查。

## 按源码顺序

**[L1–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L1-L28)**　引入解析、渲染、格式化、内容比较与写入工具。`MANAGED_GENERATED_ROOTS` 包括原始声明、设备包装、codegen、方言、导入、降低、后端及 probe 等十处扫描根。部分目录嵌套，最后还要去重。

**[L29–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L29-L39)**　`OverlayShardIndex` 只反序列化 shards，不依赖完整目录模型。默认空表能让后面给出“清单没有条目”的专门错误。

**[L40–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L40-L61)**　输入漏登记与已登记的文件丢失是两个方向。后一种可能被账本或读取错误捕获，前一种要反查文件系统。路径规则允许子目录，扫描也得递归。

**[L62–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L62-L84)**　`unindexed_overlay_shards` 先带路径信息读文件、解析 TOML，拒绝空清单。用 BTreeSet 合并列出的条目与另有专用读取器的 libdevice 数据，避免误报。

**[L85–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L85-L105)**　再递归取得磁盘集合，拒绝空扫描。求磁盘里有、索引里没有的文件并排序。排序保证诊断稳定，空扫描拒绝防止因过滤失效得到虚假的全绿。

**[L106–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L106-L139)**　`collect_overlay_toml_files` 用文件类型区分目录和普通文件，只收后缀严格为 toml 的条目；逐段转成 UTF-8 再以斜杠连接。不能转 UTF-8 的路径被跳过，这也是检查的范围限制。

**[L140–151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L140-L151)**　`run` 两种模式都会先检查漏登记，存在就报出具体列表，然后才解析目录。否则在错误输入上跑 generate 可能让过期状态看似正确。

**[L152–162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L152-L162)**　解析并格式化 catalog，计算其内容摘要，渲染所有输出并加上独立的 libdevice 输出。先收集预期路径集合，Rust 文件经 rustfmt 处理后再检查内容。

**[L163–185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L163-L185)**　check 只用 check_contents，generate 走 write_if_changed。结束后还查预期清单外的陈旧文件。检查模式见到就报错，生成模式会删除，维护现场用前者即可。

**[L186–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L186-L195)**　输出分别说明检查通过、无须写入或改动计数。看到 current 表示这一套输入和生成结果一致，不证明每个 wrapper 的语义，也没有在 GPU 上逐条执行。

**[L196–208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L196-L208)**　`stale_generated_outputs` 只扫描存在的管理根，排序去重。一个文件可能同时出现在 importer 的子目录扫描和上层扫描中，不去重会造成重复处理。

**[L209–236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L209-L236)**　`collect_stale_generated` 递归看文件字节窗口是否含生成标记，再按相对路径排除本次预期文件。它没有用 Rust AST 判定标记一定是头注释，手写代码在受管目录里保留同一字面量也需当心。

**[L237–264](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L237-L264)**　`unexpected_marker_bearing_file_is_stale` 在带进程号和时间戳的临时根造一个多出的 ll 文件，验证即使不在预期集合也能发现，结束后清理。

**[L265–292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L265-L292)**　`overlay_fixture` 把清单与磁盘文件名分开传入，能独立构造漏登记或全登记情况，也创建所需嵌套目录。

**[L293–314](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L293-L314)**　`overlay_file_missing_from_the_index_is_reported` 钉住 forgotten.toml 的相对路径，`fully_indexed_overlay_directory_reports_nothing` 验证完整集合不会误报。

**[L315–325](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L315-L325)**　`libdevice_shard_has_an_explicit_separate_reader` 验证另一个读取器管辖的文件不会被报为遗漏。

**[L326–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L326-L350)**　两个嵌套用例分别检查子目录里漏登记，以及只有嵌套文件时不应误判目录为空。

**[L351–370](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L351-L370)**　`empty_index_or_empty_directory_refuses_to_answer` 先制造空清单，再制造空目录，核对两种错误消息。检查器本身是否确实读到了两边的数据也需要测试。

</details>

<details>
<summary>按函数名查定义（13 项）</summary>

## 直接查定义

[`unindexed_overlay_shards` L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L62-L104) · [`collect_overlay_toml_files` L108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L108-L138) · [`run` L140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L140-L194) · [`stale_generated_outputs` L196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L196-L207) · [`collect_stale_generated` L209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L209-L235) · [`tests::unexpected_marker_bearing_file_is_stale` L243](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L243-L263) · [`tests::overlay_fixture` L265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L265-L291) · [`tests::overlay_file_missing_from_the_index_is_reported` L297](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L297-L306) · [`tests::fully_indexed_overlay_directory_reports_nothing` L309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L309-L313) · [`tests::libdevice_shard_has_an_explicit_separate_reader` L316](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L316-L324) · [`tests::overlay_file_in_a_subdirectory_is_still_reconciled` L330](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L330-L339) · [`tests::nested_indexed_layout_is_not_mistaken_for_an_empty_directory` L345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L345-L349) · [`tests::empty_index_or_empty_directory_refuses_to_answer` L355](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L355-L369)

</details>
