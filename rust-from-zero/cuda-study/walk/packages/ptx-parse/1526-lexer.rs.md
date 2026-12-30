# ptx-parse · 先把每个字节分配给词法单元

[逐段目录](../../README.md) · [`cuda-oxide/crates/ptx-parse/src/lexer.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs) · 280 行 · 9 段 · 13 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

词法层保留空白、注释和未知字符。数字、寄存器与操作码可以同属一类，具体语义留到解析阶段判断。　[L1–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L1-L36)

<details>
<summary>逐段核对原文（9 段）</summary>

## 按源码顺序

**[L1–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L1-L36)**　`TokenKind` 只分空白、两类注释、字符串、预处理、Word、符号与未知。指令头、数字和寄存器都能是 Word。`is_trivia` 只排除空白和两种注释。

**[L37–72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L37-L72)**　`Token` 存类型及两个 u32 偏移。`new` 依赖 lex 的长度门槛，`span` 暴露 usize 范围，`text` 再从调用者交来的同一份源串切片。

**[L73–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L73-L96)**　`lex` 先拒绝大于 u32::MAX 字节的文档。合并连续 ASCII 空白，行注释读到换行之前。写在双斜线之后的 PTX 仍在原文里，但已经成了注释，见[设备对照](../../schedule-lab.md)。

**[L97–142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L97-L142)**　块注释按字符宽度推进，找不到终止符就报开头偏移。字符串遇转义跳过下一个完整字符，裸换行或 EOF 前没有引号也报开头。

**[L143–165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L143-L165)**　行首条件成立时把 # 开头的逻辑行封为单元。其余 Word 连读，双冒号优先作为单个符号。普通可打印 ASCII 单独成标点，其他按完整字符归 Unknown。

**[L166–185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L166-L185)**　调试断言检查首尾覆盖和邻接连续。`is_word_byte` 额外吸收下划线、美元、百分号和点，保住 `%tid.x` 与多段操作码。

**[L186–213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L186-L213)**　`is_preprocessor_start` 检查 # 前的本行前缀。`preprocessor_end` 同时适配 LF 与 CRLF 的反斜线续行，不让宏内的括号参与作用域计数。

**[L214–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L214-L242)**　测试重拼含引号、注释和 λ 的输入，逐对核查无空隙、两边都是字符边界，另把 Token 尺寸限制在 12 字节。

**[L243–280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L243-L280)**　续行宏只产生一个预处理 token。两个未闭合反例核对具体偏移，最后区分 `L0:` 和 `wait::ld` 的冒号。

</details>

<details>
<summary>按函数名查定义（13 项）</summary>

## 直接查定义

[`TokenKind::is_trivia` L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L29-L34) · [`Token::new` L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L46-L58) · [`Token::kind` L60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L60-L62) · [`Token::span` L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L64-L66) · [`Token::text` L68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L68-L70) · [`lex` L73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L73-L180) · [`is_word_byte` L182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L182-L184) · [`is_preprocessor_start` L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L186-L193) · [`preprocessor_end` L195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L195-L212) · [`tests::partitions_every_source_byte_without_normalizing` L219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L219-L241) · [`tests::keeps_preprocessor_logical_lines_opaque` L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L244-L253) · [`tests::reports_the_start_of_unterminated_regions` L256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L256-L265) · [`tests::distinguishes_double_colons_from_label_terminators` L268](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L268-L279)

</details>
