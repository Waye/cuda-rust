# cutile-macro · 同一段 DSL 为什么需要两种表示

[逐段目录](../../README.md) · [`cutile-rs/cutile-macro/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs) · 134 行 · 8 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

同一段 DSL 有两个读者。rustc 检查展开后的 Rust，JIT 则需要保留的原始定义，才能按实际形状特化。　[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L1-L10)

**接着读**　[找回原始定义](../cutile-compiler/5198-registry.rs.md) → [JIT 编译](../cutile-compiler/README.md)

<details>
<summary>逐段核对原文（8 段）</summary>

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L1-L10)**　宏的任务可以从两个读者倒推。rustc 需要能检查的宿主 Rust，JIT 希望保留用户写的泛型与形状。若只留展开后的 Rust，后者会失去原始抽象。

**[L11–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L11-L29)**　阅读图把验证、按属性分发、rank 具体化、shadow 分派和 launcher 生成列在一起。它描述每类项的去向，不代表所有项都挨个执行图中的所有步骤。

**[L30–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L30-L38)**　带数组常量泛型 CGA 的结构体和实现可以按秩生成不同版本。可变秩操作和 trait 则走擦除 CGA 的影子 trait 加多个 impl，让调用点仍走 Rust 的 trait 选择。代价是展开量随支持的秩和项数增加。

**[L39–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L39-L43)**　文档中的思路是保留展开前文本，运行时重解析。具体入口见 [生成构造器的代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1219-L1279)。要区分旧注释中的 `_module_asts` 与当前的单模块构造器。

**[L44–72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L44-L72)**　vector_add 以可变张量指定输出 tile，以只读张量给两个输入。按输出形状读取两个 tile 后存回。宿主侧生成调用器，JIT 仍要看见原来的 T、N 及 load、store。

**[L73–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L73-L87)**　真正对外开放的是 proc macro 函数。_module、错误、launcher、rank、shadow、验证模块都私有。想改生成行为要沿这些分工找源码。

**[L88–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L88-L130)**　文档把旧式 AST builder 名称、统一调用器、类型元数据放在一起。核实生成名称时以 [当前实现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1219-L1279) 和 [注册项类型](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/registry.rs#L33-L54) 为准。`tile_rust_crate` 标注包内使用场景。

**[L131–134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L131-L134)**　`module(attr, input)` 将属性和模块两段 TokenStream 完整交给 `_module::module`。本函数不做 GPU 编译、不加载驱动，行为要继续跟踪实际生成器。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`module` L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L132-L134)

</details>

<details>
<summary>同包文件与测试（2 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cutile-rs/cutile-macro/src/error.rs](5327-error.rs.md)<br>宏诊断 · 在用户写错的位置报错 | 76 | 5 | 8 |
| [cutile-rs/cutile-macro/src/validate_dsl_syntax.rs](5332-validate_dsl_syntax.rs.md)<br>DSL 入口检查 · 看清验证函数实际拒绝什么 | 176 | 10 | 2 |

</details>
