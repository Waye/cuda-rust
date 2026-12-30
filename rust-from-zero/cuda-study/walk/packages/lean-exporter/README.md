# lean-exporter · 如何避免“证明的是另一个程序”

[逐段目录](../../README.md) · [`cuda-oxide/crates/lean-exporter/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs) · 210 行 · 12 段 · 6 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

证明针对指定阶段的 SSA 表示。核对导出的函数和规格，才能判断证明覆盖到哪一步，后续机器码仍需另外验证。　[L1–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L1-L21)

## 优化专题

[17 · 保留断言](../../../map/optimization.md#step-17)　[配对访问](1133-program.rs.md) → [检查证明](1128-runner.rs.md)

<details>
<summary>文件与研读范围（2 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [translate/program.rs](1133-program.rs.md) | 选读 95 / 4,380 行 | 5 | 10 |
| [runner.rs](1128-runner.rs.md) | 选读 123 / 704 行 | 4 | 14 |

</details>

<details>
<summary>逐段核对原文（12 段）</summary>

## 按源码顺序

**[L1–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L1-L21)**　取 mem2reg 后的 SSA 表示。规格、标量或函数翻译、Lean 文本、执行验证器依次分层。导出一份 Lean 文本与调用验证器得到有效证明是两件事。

**[L22–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L22-L47)**　模块分为 codegen、runner、spec、ssa 和 translate，专门重导出两种验证相关入口。下面单函数导出使用解析器、属性和链表遍历。

**[L48–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L48-L69)**　`ExportError` 分开语法解析失败、超出承认子集、结构或支配关系验证失败、找不到函数。报告“不支持此操作”和报告“验证发现不满足条件”含义不同。

**[L70–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L70-L78)**　`reject` 保留问题阶段和原因。让每条拒绝路径都能定位到出错作用域。

**[L79–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L79-L98)**　`check_attributes` 实施允许列表。唯一额外放行的 builtin_given_names 仍须是正确的 GivenNamesAttr。忽略一个不了解的语义属性可能让生成的证明目标失真。

**[L99–113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L99-L113)**　`get_attribute<T>` 按名字查找并 downcast 到目标类型。缺失和类型错都拒绝，避免悄悄用一个默认契约替代。

**[L114–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L114-L124)**　`symbol_name` 通过上述泛型工具取 builtin_sym_name 标识符，得到完整字符串。查找时使用精确符号。

**[L125–146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L125-L146)**　`export_named_source` 创建并登记两种方言，接受开头的行注释，解析一个顶层操作后强制 EOF。多出来的操作不能通过只读取前缀蒙混过去。

**[L147–163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L147-L163)**　直接给 mir.func 时核对名字并单独导出。其他顶层只接受 builtin.module，随后限定一个 region，且无结果、输入和后继。

**[L164–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L164-L175)**　校验模块名字属性、唯一块、无块参数以及块属性。这里的“一块”约束模块容器，不能推出函数内部也一律只有一个基本块。

**[L176–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L176-L195)**　遍历所有直接子项。即使已选中目标，也继续排除非函数和同名函数。若提前 break，后面的重复定义将悄悄改变“证明哪一个函数”的含义。

**[L196–210](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L196-L210)**　目标不存在返回 FunctionNotFound。`export_function` 再检查传入者是不是 mir.func，先翻译再渲染。没有从这个入口启动 Lean 证明进程。

</details>

<details>
<summary>按函数名查定义（6 项）</summary>

## 直接查定义

[`reject` L72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L72-L77) · [`check_attributes` L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L81-L97) · [`get_attribute` L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L101-L112) · [`symbol_name` L116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L116-L123) · [`export_named_source` L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L129-L200) · [`export_function` L204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs#L204-L210)

</details>

<details>
<summary>同包文件与测试（1 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/lean-exporter/src/main.rs](1127-main.rs.md)<br>lean-exporter 命令行 · 出错时能否得到半份程序 | 52 | 4 | 2 |

</details>
