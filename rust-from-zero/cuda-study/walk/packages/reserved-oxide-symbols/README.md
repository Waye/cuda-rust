# reserved-oxide-symbols · 把字符串约定做成编译器接口

[逐段目录](../../README.md) · [`cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs) · 1137 行 · 29 段 · 47 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

生成方和识别方共用保留符号规则。改名字时应同时检查构造、分类和反向提取，避免载荷仍在却找不到入口。　[L1–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L1-L45)

<details>
<summary>逐段核对原文（29 段）</summary>

跟一条 `device(export)` 走。宏给名字加上“显式导出”的身份，收集时即使有 kernel 也保留这个根，最终导出层再去掉实现用的前缀。另看 `tile_export_meta_symbol`，它只给后端读描述，不能误编译成 GPU 函数。

## 按源码顺序

**[L1–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L1-L45)**　内部命名契约分原始常量、构造器、谓词和提取器。不同阶段共享约定但有不同查询目的。文档的“互斥”主要由前缀彼此不包含来测试，多段任意字符串仍可出现多个前缀。

**[L46–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L46-L74)**　`no_std` 加 alloc，只需要分配字符串。CODEGEN_FINGERPRINT_ENV 供 Cargo 跟踪设备设置，MATERIALIZE_CUBIN_ENV 控制提前生成，PROVENANCE 和 HANDSHAKE 分别传内容依据与加速提示。

**[L75–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L75-L92)**　NO_SHORT_PTR_ENV 决定是否在所有地址空间都保留长指针，DEVICE_CODEGEN_CRATE_ENV 限定可能含设备代码的 crate。RESERVED_ROOT 是源码名字保护使用的公共起点。

**[L93–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L93-L112)**　MIR 与 LLVM 中 Grid Constant 指针的目标类型和对齐分别有两套属性前缀。固定后缀用于避免普通名字误撞，不携带版本协商或访问权限。

**[L113–132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L113-L132)**　KERNEL_PREFIX 在旧名字前加 codegen_v1 标志。旧后端仍能查到内层旧前缀，新后端能识别缺少缓存协议的旧宏。PTX 入口最终取 base。

**[L133–162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L133-L162)**　普通 DEVICE、显式 DEVICE_EXPORT、旧版 DEVICE 和 DEVICE_EXTERN 分别标注辅助实现、导出根、旧协议和待外部解析的符号。最后一种在 LLVM 声明处要恢复对方实际提供的名字。

**[L163–180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L163-L180)**　INSTANTIATE_PREFIX 表示迫使闭包实例化的辅助函数，CONSTANT_PREFIX 供常量发射和主机查全局变量共用。后者的 base 可包含模块和源位置信息。

**[L181–200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L181-L200)**　TILE_EXPORT_META_PREFIX 标记主机端返回 JSON 的函数，后端读常量后写到伴随文件。KERNEL_SCOPE_LOCAL 只是线程索引的隐藏局部绑定，见 [导出协议](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L6-L23)。

**[L201–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L201-L219)**　ARTIFACT_ANCHOR_PREFIX 解决静态归档只因未定义符号按需取成员的问题。宏引用锚，后端在 .oxart 定义锚。二者必须给出同名，见[真实 MSVC 链接结果](../../link-lab.md)。

**[L220–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L220-L235)**　泛型 kernel 的实例可能在下游包，PTX_MERGE_REQUIRED_PREFIX 提醒收集器当前情形需合并设备包。参数有效性前缀属于物理参数的属性键。

**[L236–291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L236-L291)**　`kernel_symbol`、`device_symbol`、`device_export_symbol` 与 `device_extern_symbol` 分别把相应前缀加到 base，名字本身不在这里验证。

**[L292–328](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L292-L328)**　`instantiate_symbol`、`constant_symbol` 与 `tile_export_meta_symbol` 用相同构造形式，目标则是单态化、查常量和编译时提取描述三个阶段。

**[L329–340](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L329-L340)**　`ptx_merge_required_marker` 额外规整字符，`kernel_reference_param_validity_key` 拼物理下标。组件属性键与目标文件中的符号不可混用。

**[L341–395](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L341-L395)**　`artifact_anchor_symbol` 的旧名字只有包名和版本。`artifact_anchor_symbol_v2` 再附 crate target 及可选 bin 名，用 nonbin 区分同名库。可以保留多版本、同包多目标的独立引用。

**[L396–404](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L396-L404)**　`push_symbol_sanitized` 把所有非 ASCII 字母数字的字符变下划线。这种映射有损，`a-b` 和 `a_b` 都得到 `a_b`，不要用于无损反查包名。

**[L405–438](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L405-L438)**　`is_kernel_symbol` 用 contains 发现潜在新旧根。`is_current_kernel_symbol`、`is_legacy_kernel_symbol` 只查路径末段的开头。它们分别回答“有没有痕迹”和“当前项属哪一代”。

**[L439–483](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L439-L483)**　`is_device_symbol` 粗搜普通、显式导出与旧形式。`is_current_device_symbol` 查当前两个前缀，`is_exported_device_symbol` 只查最后一段，排除导出函数里嵌套的闭包。legacy 判断也只查末段。

**[L484–509](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L484-L509)**　`is_device_extern_symbol` 搜外部声明。`is_ptx_merge_required_marker` 要最后一段起首符合且尾巴非空。`kernel_reference_param_validity_index_text` 刻意保留非法或空尾巴，让 LLVM 导出能指出元数据损坏。

**[L510–554](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L510-L554)**　实例化与常量检测使用 contains，支持限定路径。Tile 元数据检测复用严格末段提取，避免把名字像标记的父模块中的全部孩子误判。

**[L555–608](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L555-L608)**　`kernel_base_name` 优先完整当前前缀，再回退旧版。`device_base_name` 依次找显式、普通、旧版。返回在原串借用的后缀，前面有 crate 和模块也可剥掉，末尾嵌套组件仍会留在结果中。

**[L609–657](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L609-L657)**　`device_extern_base_name` 专门剥外部声明。`display_name` 按外部、kernel、设备、常量、Tile 元数据和实例化的顺序输出带种类的短名。普通主机函数没有显示映射。

**[L658–713](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L658-L713)**　`instantiate_base_name` 和 `constant_base_name` 从完整路径找标记后截取。`tile_export_meta_base_name` 更严格，仅接受最后一段的正确开头和非空实现名。

**[L714–770](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L714-L770)**　`hash_value_is_pinned` 固定多个拼写。局部令牌的名字也要锁住，改动后原来刻意构造的卫生性冲突测试可能悄悄不再产生冲突。

**[L771–830](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L771-L830)**　`all_prefixes_share_reserved_root` 联合检查各类名字都在宏防护范围内。互斥测试比较三种设备前缀是否相含，再核对导出路径和嵌套闭包的区别。

**[L831–886](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L831-L886)**　元数据与普通设备、常量、kernel 的正反例并列，检查父模块、空 base、前有杂字符等。合并标记同样要求末段并检查清洗产物。

**[L887–932](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L887-L932)**　有效性属性测试包括零、usize 最大值和空、非法、带尾巴等输入。构造再提取测试为六组生成名核对普通 base 的往返。

**[L933–987](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L933-L987)**　两代协议分开判定，去前缀后取回同名。旧消费者按旧前缀也能读新名字。额外覆盖 base 含版本样式、父模块名有当前前缀但末段是旧项两个反例。

**[L988–1075](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L988-L1075)**　限定路径提取、设备声明排除、显示名归类三组测试检查消费者常走的分支。另造六个缺少固定片段的近似名，确保粗搜不会接收。

**[L1076–1137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L1076-L1137)**　归档锚测试涵盖非法字符、版本差异、crate target、同名库与二进制、旧格式和扩展版本信息。最后两条验证保留根及 no_std 的 String 分配路径。

</details>

<details>
<summary>按函数名查定义（47 项）</summary>

## 直接查定义

[`kernel_symbol` L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L249-L251) · [`device_symbol` L262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L262-L264) · [`device_export_symbol` L275](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L275-L277) · [`device_extern_symbol` L288](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L288-L290) · [`instantiate_symbol` L301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L301-L303) · [`constant_symbol` L311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L311-L313) · [`tile_export_meta_symbol` L325](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L325-L327) · [`ptx_merge_required_marker` L330](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L330-L334) · [`kernel_reference_param_validity_key` L337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L337-L339) · [`artifact_anchor_symbol` L359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L359-L365) · [`artifact_anchor_symbol_v2` L373](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L373-L394) · [`push_symbol_sanitized` L398](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L398-L403) · [`is_kernel_symbol` L420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L420-L422) · [`is_current_kernel_symbol` L425](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L425-L429) · [`is_legacy_kernel_symbol` L432](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L432-L437) · [`is_device_symbol` L450](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L450-L454) · [`is_current_device_symbol` L458](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L458-L462) · [`is_exported_device_symbol` L469](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L469-L473) · [`is_legacy_device_symbol` L477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L477-L482) · [`is_device_extern_symbol` L490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L490-L492) · [`is_ptx_merge_required_marker` L495](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L495-L500) · [`kernel_reference_param_validity_index_text` L506](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L506-L508) · [`is_instantiate_symbol` L516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L516-L518) · [`is_constant_symbol` L531](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L531-L533) · [`is_tile_export_meta_symbol` L551](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L551-L553) · [`kernel_base_name` L573](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L573-L580) · [`device_base_name` L596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L596-L607) · [`device_extern_base_name` L619](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L619-L622) · [`display_name` L642](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L642-L656) · [`instantiate_base_name` L667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L667-L670) · [`constant_base_name` L686](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L686-L689) · [`tile_export_meta_base_name` L707](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L707-L712) · [`tests::hash_value_is_pinned` L727](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L727-L769) · [`tests::all_prefixes_share_reserved_root` L777](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L777-L798) · [`tests::device_and_device_extern_are_mutually_exclusive_substrings` L804](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L804-L829) · [`tests::tile_export_meta_symbols_are_neither_kernels_nor_device_functions` L837](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L837-L869) · [`tests::ptx_merge_markers_are_per_kernel_and_sanitized` L872](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L872-L885) · [`tests::reference_validity_keys_preserve_parameter_indices_and_malformed_suffixes` L888](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L888-L911) · [`tests::build_then_extract_round_trips` L916](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L916-L931) · [`tests::current_and_legacy_codegen_roots_are_distinguished_and_strip_identically` L934](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L934-L986) · [`tests::extracts_base_from_fqdn` L992](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L992-L1005) · [`tests::device_predicate_excludes_extern` L1010](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L1010-L1015) · [`tests::display_name_categorizes_correctly` L1022](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L1022-L1048) · [`tests::user_names_with_old_prefix_are_not_matched` L1053](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L1053-L1074) · [`tests::artifact_anchor_symbol_is_sanitized_and_reserved` L1079](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L1079-L1117) · [`tests::reserved_root_smoke` L1123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L1123-L1128) · [`tests::to_string_works_in_no_std` L1133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L1133-L1136)

</details>

<details>
<summary>同包文件与测试（1 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/reserved-oxide-symbols/README.md](1536-README.md.md)<br>reserved-oxide-symbols · 读名字先问消费者在找什么 | 71 | 4 | 0 |

</details>
