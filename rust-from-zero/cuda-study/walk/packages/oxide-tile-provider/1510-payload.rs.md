# oxide-tile-provider · 从导出清单到候选目录

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider/src/payload.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs) · 312 行 · 12 段 · 14 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

已有 LTOIR 的符号通常已经固定。保留 NVVM IR 可把部分命名与代码生成决定推迟到知道调用目标之后。　[L1–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L1-L37)

<details>
<summary>逐段核对原文（12 段）</summary>

## 按源码顺序

**[L1–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L1-L37)**　`DeviceCode::Ltoir` 保留现成字节和可选目标，适合已固定符号。`NvvmIr` 保留文本与 FMA 策略，收到具体请求后仍能 [补符号](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L42-L76) 和编译。选择什么阶段存储代码直接决定后续能回答哪些请求。

**[L38–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L38-L53)**　`Payload` 保存模块名、按顺序的导出条目、目录格式版本和设备代码。声明描述与代码对象分开保存。Preview 版本在生成具体目录时用到，与 provider C ABI 版本互相独立。

**[L54–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L54-L81)**　`PayloadError` 区分 JSON 格式、空表、声明或实现重名、参数化配已完成 LTOIR、库结构错误。最后一类通过透明转换保留底层诊断。

**[L82–111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L82-L111)**　`from_parts` 反序列化整个数组，先拒绝空表，再按当前条目与全部早先条目两两比对声明名及符号。平方级检查换取简单的首错定位，正常导出集合较小时合理。

**[L112–126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L112-L126)**　若 shape 缺省且只剩 LTOIR，当场失败。随后用 `describe::library` 校验一次构造关系。这一步不会检查 LTOIR 的实际内容。手工 JSON 的空 shape 列表要区分 [先取第一项](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L61-L92) 与 is_parametric 的行为。

**[L127–136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L127-L136)**　`export_for_decl` 用调用者名字精确查找，`export_for_symbol` 用实现名字精确查找。两者都保留导出顺序线性扫描，名称域各自唯一。

**[L137–155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L137-L155)**　`export_for_requested` 接受精确命中或后续第一个字符是下划线的前缀，选择最长那一个。能处理带上下文的名字，也能避免 relu_impl 错认 relu_implementation。它没有在此解析完整的 N、检查合法形状或区分任意下划线后缀。

**[L156–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L156-L176)**　`catalog` 按导出表顺序筛选请求中的声明，克隆后重建小库，只输出实现字节码。重复请求不会复制同一描述，未命中的项不会凭空产生占位符。`symbols` 则按原顺序返回所有实现名。

**[L177–220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L177-L220)**　RELU_JSON 含普通与 warp 两个固定导出。`parametric_json` 删去指定形状，`payload` 与 `parametric_payload` 配置两种代码变体，代码内容有意采用假字节，只用来检查协议和目录。

**[L221–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L221-L255)**　两个查名测试分别覆盖精确查找与请求名反查，含本体、N256、N128_1、N64 和两个前缀失败用例。没有在这里对任意上下文后缀做语法验证。

**[L256–282](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L256-L282)**　只取 relu 与两个都取对照，检查头、长度和字符串存在性。参数化目录另查 N 和 Index 标签 D6 01。二者能证明相应字段出现，不能代替下游汇编。

**[L283–312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L283-L312)**　用重复声明、空 JSON 数组、非 JSON 文本以及参数化描述配现成字节，核对构造阶段拒绝的类别和关键诊断。

</details>

<details>
<summary>按函数名查定义（14 项）</summary>

## 直接查定义

[`Payload::from_parts` L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L85-L125) · [`Payload::export_for_decl` L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L128-L130) · [`Payload::export_for_symbol` L133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L133-L135) · [`Payload::export_for_requested` L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L145-L154) · [`Payload::catalog` L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L160-L169) · [`Payload::symbols` L172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L172-L174) · [`tests::parametric_json` L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L191-L193) · [`tests::payload` L195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L195-L206) · [`tests::parametric_payload` L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L208-L219) · [`tests::parses_and_indexes_the_descriptions` L222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L222-L231) · [`tests::requested_symbols_map_back_to_exports` L234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L234-L254) · [`tests::a_catalog_holds_only_the_asked_declarations` L257](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L257-L269) · [`tests::parametric_catalogs_carry_the_parameter` L272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L272-L281) · [`tests::duplicates_bad_json_and_ltoir_for_parametric_exports_are_refused` L284](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L284-L311)

</details>
