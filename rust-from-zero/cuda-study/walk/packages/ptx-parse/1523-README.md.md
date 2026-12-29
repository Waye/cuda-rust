# ptx-parse · 为什么同时保留原文和结构

[逐段目录](../../README.md) · [`cuda-oxide/crates/ptx-parse/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/README.md) · 92 行 · 5 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/README.md#L1-L20)**　用 `&str` 借输入，用数组持有结构索引。把空白、注释、暂时不识别的语法都保留下来，修改后能对照某个字节来自哪里。

**[L21–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/README.md#L21-L45)**　不必等每版 ISA 出新操作码就修改 tokenizer。判断操作码能做什么交给消费者。规范发射用 dialect-ptx，局部改字节用这里的 EditScript。

**[L46–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/README.md#L46-L64)**　六种语句分类、作用域及多种索引服务不同查询。Unknown 和可恢复诊断能继续往下走，无法可靠确定后续偏移才让 ParseError 阻断整份文档。

**[L65–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/README.md#L65-L78)**　插入、删除、替换都按原偏移排队。`apply_with_map` 记录双向影射，左右偏好解决相同边界落在哪一侧。局部改写后还能找回原行。

**[L79–92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/README.md#L79-L92)**　编译器、宿主、生成器、CLI、方言、调度分析都要读 PTX。共同依赖字节索引，避免各处另写正则表达式。末尾声明许可证。
