# DSL 入口检查 · 看清验证函数实际拒绝什么

[逐段目录](../../README.md) · [`cutile-rs/cutile-macro/src/validate_dsl_syntax.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs) · 176 行 · 10 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

宏展开时只能按看得见的语法识别输入。即使 Rust 可以解析某个类型别名，DSL 验证器仍可能拒绝它。　[L157–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L157-L176)

<details>
<summary>逐段核对原文（10 段）</summary>

## 按源码顺序

**[L1–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L1-L28)**　头注释列出标量、Tensor 引用和裸指针，禁止所有权转移、任意引用等。把这张清单当作待验证的预期。实现还单独支持 MappedPartitionMut。

**[L29–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L29-L59)**　正负代码块演示分区输出、只读输入、按值移动和 Vec 引用。标记 ignore，因此可执行的证据要看底部单测。

**[L60–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L60-L66)**　检查复用编译器的签名、类型名和指针工具。使用宏错误 trait 把诊断挂在具体类型上。

**[L67–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L67-L101)**　函数注释提到其他类型假设是标量，实际 match 最后的通配分支会拒绝输入。还应区分“路径类型通过这一关”和“整个 DSL 支持这个类型”。

**[L102–109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L102-L109)**　`validate_entry_point_parameters` 从 ItemFn 取输入签名，忽略返回类型，按顺序迭代。传播第一个错误。这里没有验证整个函数体。

**[L110–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L110-L127)**　引用必须能解析出名字。MappedPartitionMut 被引用会收到按值传递的提示。其余需要 Tensor，报错还说明同模块别名与导入别名的差别。需结合 [调用前的处理](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L650-L677) 理解名字从何而来。

**[L128–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L128-L139)**　路径类型里按值 Tensor 明确拒绝，MappedPartitionMut 放行。其他路径也能通过当前分支，因此这一步没有穷举所有合法标量。

**[L140–145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L140-L145)**　裸指针按 token 字符串交给 get_ptr_type 判断。这一分支没有检查 `item.sig.unsafety`。只能说明指针类型可识别，不能单独用这里证明 safe 函数可以或不可以带裸指针。

**[L146–156](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L146-L156)**　其余语法形式一律在原类型位置报错。迭代到末尾才返回 Ok。

**[L157–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L157-L176)**　单测构造 `&ImportedTensorAlias`，断言拒绝并同时提及本模块定义和不支持导入别名。它锁定的是诊断建议，没有测试别名成功路径。末行 TODO 也明确完整模块验证仍是另一层工作。

</details>
