# cuda-macros · 如何测试一次展开产生的两份输出

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs) · 390 行 · 15 段 · 19 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

展开测试需要分别读取生成的包装函数和内嵌描述。只检查一段文字出现过，无法确认两个消费者看到同一签名。　[L25–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L25-L41)

<details>
<summary>逐段核对原文（15 段）</summary>

## 按源码顺序

**[L1–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L1-L24)**　单测直接依赖过程宏私有入口和描述类型。`expand` 在解析后把展开文本去掉空格，`expand_err` 反过来要求失败。适合查固定片段，无法验证生成后所有名字都能在真实 crate 中解析。

**[L25–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L25-L41)**　`embedded_desc` 按保留符号找到元数据函数，定位首个字符串，用 syn 反转义，再用描述层解 JSON。它能区分生成的 C 包装看起来正确、内部元数据却错的情况。依赖当前输出的字面量结构。

**[L42–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L42-L76)**　ReLU 测试同时保留原函数、查找 unsafe C 包装和尾指针，读回默认声明、符号、大小、同步、架构及两项访问方式，并执行共享验证。

**[L77–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L77-L107)**　`scale` 显式重命名两层符号，启用 warp 与两个架构，检查包装内由指针恢复可变引用。第一个参数既提供输入又带回输出，无需新增尾槽。

**[L108–148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L108-L148)**　只改声明名的情况下默认实现变成 double_impl。紧随的窗口测试查 const/mut 指针、数组强转和描述中两个 F=4 的参数，可变性不改变窗口大小。

**[L149–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L149-L177)**　`mix` 检验带占位生命周期的共享引用、按值 half 和可变引用共存。三者 F 都是 1，只有 half 记为传值。

**[L178–204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L178-L204)**　两次破坏同一规则。只读引用和按值标量与四项窗口相配都被拒绝。这里的错误和是否可修改输入无关，同一张映射需要统一的调用次数。

**[L205–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L205-L222)**　形状 64、F=4 时开启 warp 被拒绝，128 通过，取消同步后 64 通过。最后一个正例本身能整除 F，没有测试 66。后者能通过宏，在 [生成映射](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L195) 时才失败。

**[L223–244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L223-L244)**　验证 core 与绝对 std 路径得到相同 F64。用户已经用了 f_out 时，宏追加的结果改叫 f_out_，再检查描述合法。

**[L245–259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L245-L259)**　类型参数、显式生命周期参数、self 与 async 分别失败。语法测试把它们单独隔离，真实编译器可能先在其他地方拒绝同一份函数。

**[L260–281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L260-L281)**　省略形状得到 None 并判为参数化，零在展开阶段被拒绝，符号常量和重复键在解析时被拒绝。这条用例能校正 [过时的字段注释](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L35-L36)。

**[L282–322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L282-L322)**　检查拼错属性、把 arch 写成单串、把 name 写成标识符。随后覆盖 cta、带连字符的符号、保留前缀和空架构项，区分语法限制和已解析后的值域限制。

**[L323–363](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L323-L363)**　七个不合规入参要求错误列出替代写法和元素集合。另用元组模式、符号数组长度区分参数命名和静态窗口。引用、元组、布尔返回都触发标量限制。

**[L364–374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L364-L374)**　丢掉两个只读参数的 sink 缺少可见结果。显式返回单元同时写回引用则可通过。

**[L375–390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L375-L390)**　固定标量形状 100 与 96 对照前置 warp 检查。最后用带保留前缀的原函数名触发冲突，补上前文仅覆盖显式名字的缺口。

</details>

<details>
<summary>按函数名查定义（19 项）</summary>

## 直接查定义

[`expand` L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L13-L16) · [`expand_err` L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L18-L23) · [`embedded_desc` L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L27-L40) · [`scalar_in_and_returned_out_follow_the_table` L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L43-L75) · [`name_symbol_sync_and_arch_override_the_defaults` L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L78-L106) · [`symbol_defaults_to_the_declaration_name` L109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L109-L117) · [`array_parameters_carry_their_footprint` L120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L120-L147) · [`scalar_references_and_halves_carry_footprint_one` L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L150-L176) · [`mixed_footprints_are_rejected_at_the_differing_parameter` L179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L179-L203) · [`warp_sync_with_a_footprint_needs_whole_warps_of_footprints` L206](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L206-L221) · [`primitive_module_paths_are_element_types` L224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L224-L233) · [`the_out_parameter_avoids_a_user_parameter_of_the_same_name` L236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L236-L243) · [`generics_self_and_async_are_rejected` L246](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L246-L258) · [`shape_is_optional_positive_and_literal` L261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L261-L280) · [`unknown_and_malformed_arguments_are_rejected` L283](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L283-L321) · [`unsupported_parameter_and_return_types_say_what_is_accepted` L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L324-L362) · [`an_export_needs_an_output` L365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L365-L373) · [`warp_sync_needs_a_multiple_of_32` L376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L376-L384) · [`reserved_function_names_are_rejected` L387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/tile_export.rs#L387-L390)

</details>
