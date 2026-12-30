# 同签名同参数类型的两个泛型内核如何区分

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-host/src/type_id.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs) · 190 行 · 13 段 · 16 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

标识取自具体函数项，连同类型和常量实参一起区分实例。只比较函数签名会把不同内核混在一起。　[L18–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L18-L29)

<details>
<summary>逐段核对原文（13 段）</summary>

试着把 `kernel::<4>` 和 `kernel::<8>` 都强制转成 `fn()`。指针类型里已经找不到长度。保留 function item 类型，才能让类型标识同时包含定义位置和实例参数。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L1-L17)**　目标是匹配后端的 type_id_hash。文档解释两端都先处理区域信息，再使用编译器的类型标识。这个约定受固定工具链约束，不能拿去当跨版本永久 ID。

**[L18–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L18-L29)**　宏传具体的函数项，把 const 参数与类型参数的编码交给 rustc。代价是需要内部 intrinsic，另拆为通用库仍会遇到 feature gate。

**[L30–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L30-L40)**　名称驻留表的键是静态基本名和 u128。OnceLock 延迟初始化，Mutex 保护多线程插入，结果是可返还给长期使用者的静态字符串。

**[L41–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L41-L60)**　`type_id_u128<T: ?Sized>` 常量求值获取内部 TypeId 再转成 u128。布局和后端匹配是这里依赖的实现条件。可接受短借用没有取消调用方对异步存活时间的责任。

**[L61–72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L61-L72)**　`type_id_u128_of_val` 从引用推断 T，不读取值内容。两个不同数值但同类型的普通实参不应各有一套 PTX 符号，函数项自身的 const 实例却要区分。

**[L73–95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L73-L95)**　`__intern_generic_kernel_name` 命中直接借已有字符串，缺失才格式化固定 32 位十六进制后缀并 Box::leak。按不同特化常驻分配，重复发射不再每次泄漏。中毒锁取回内部值继续使用，命中仍有锁开销。

**[L96–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L96-L112)**　两个用例在同次构建内对比基本类型差异和同型重复一致。测试不承诺跨工具链、跨构建仍保持相同数字。

**[L113–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L113-L124)**　`static_borrow_collides_with_free_borrow` 借内部 free 函数说明不同自由生命周期在符号选择上合并。不能把 ID 相同当成借用能活一样久的证据。

**[L125–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L125-L135)**　两个相同表达式的闭包字面量各有定义身份，内部 id 辅助函数保留推断出的具体类型。这个区别能防止签名相同的两个闭包误用同一实现。

**[L136–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L136-L153)**　`const_item` 只改 N。0 对 1、4 对 8 应区分，相同 4 再算应一致。没有任何函数体差异可依赖。

**[L154–167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L154-L167)**　`mixed_item` 分别固定类型改常量、固定常量改类型，证明两种信息都影响这个例子的键。

**[L168–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L168-L177)**　`primitive_item` 再把 bool、char、u8 分别扰动，避免只处理数字长度的特例恰好通过。

**[L178–190](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L178-L190)**　驻留测试既比较名字文本，也用 ptr::eq 核对同特化复用内存。对另一个基本名和另一常量分别设反例。

</details>

<details>
<summary>按函数名查定义（16 项）</summary>

## 直接查定义

[`type_id_u128` L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L56-L59) · [`type_id_u128_of_val` L69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L69-L71) · [`__intern_generic_kernel_name` L80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L80-L94) · [`tests::distinct_types_hash_distinctly` L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L101-L104) · [`tests::same_type_hashes_stably` L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L107-L111) · [`tests::static_borrow_collides_with_free_borrow` L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L114-L123) · [`tests::static_borrow_collides_with_free_borrow::free` L119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L119-L121) · [`tests::distinct_closure_literals_hash_distinctly` L126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L126-L134) · [`tests::distinct_closure_literals_hash_distinctly::id` L130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L130-L132) · [`tests::function_item_hash_includes_const_arguments` L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L137-L152) · [`tests::function_item_hash_includes_const_arguments::const_item` L138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L138) · [`tests::function_item_hash_includes_mixed_type_and_const_arguments` L155](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L155-L166) · [`tests::function_item_hash_includes_mixed_type_and_const_arguments::mixed_item` L156](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L156) · [`tests::function_item_hash_handles_all_stable_const_parameter_kinds` L169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L169-L176) · [`tests::function_item_hash_handles_all_stable_const_parameter_kinds::primitive_item` L170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L170) · [`tests::generic_kernel_names_are_allocated_once_per_specialization` L179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L179-L189)

</details>
