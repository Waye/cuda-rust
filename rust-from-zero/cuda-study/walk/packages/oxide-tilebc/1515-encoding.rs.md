# oxide-tilebc · 变长数、定宽表和两套对齐坐标

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tilebc/src/encoding.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs) · 201 行 · 9 段 · 17 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

节载荷按文件位置对齐，偏移表按内部缓冲区位置对齐。混用两个起点会使读回器从错误的字节开始解码。　[L126–165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L126-L165)

<details>
<summary>逐段核对原文（9 段）</summary>

拿 128 比较。无符号变长数写 `80 01`，有符号先 zigzag 得 256 再写 `80 02`，形状数组中的一维却是八字节小端。字段属于哪条语法决定如何解释同一个数。

## 按源码顺序

**[L1–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L1-L35)**　MAGIC 固定八字节含结尾零，预览标签占 u16 低位。Section 分配 0、1、2、3、5 给结束、字符串、函数、调试、类型。磁盘顺序由 [模块写入](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L520-L529) 另定。

**[L36–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L36-L57)**　`Writer::new` 建空 Vec，byte 与 bytes 分别追加单字节及切片。先在局部缓冲建节再装入整文件，节长度就可以放在节头。

**[L58–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L58-L78)**　`varint` 每轮取低七位，右移后仍有余量才设置最高位。零也会写一次。`signed_varint` 把符号折到最低位，−1、0、1 对应 1、0、2，短负数不必占满十个字节。

**[L79–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L79-L97)**　`le_u32` 与 `le_u64` 使用明确的小端序，避免依赖主机字节序。`le_var_size_i64` 的长度采用变长数，每项保留八字节有符号值，容纳动态维度标记。

**[L98–125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L98-L125)**　`align_to` 以当前 Writer 的长度补 0xCB，小于 2 不操作。len 用于记录位置，patch_u32 回填已预留的四字节，若偏移越界会在切片时失败。into_bytes 消耗 Writer 并转交底层分配。

**[L126–148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L126-L148)**　`write_section` 在节编号高位标明是否对齐，依次写 id、载荷长度、可选对齐值。此时补齐基准改为整个文件长度。节头与前置填充不计入载荷，函数表内部已补齐的字节则计入。

**[L149–161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L149-L161)**　`begin_offset_table` 先写项数，局部对齐到 4，逐项写零并返回首槽位置。[调用方](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L478-L504) 再用数据区起点计算相对偏移，表中没有额外的尾哨兵。

**[L162–189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L162-L189)**　变长测试跨过 127、128 边界并覆盖 0xD2、300。有符号用例分别写零、正负一和 128，和预先给出的字节序列逐一比较。

**[L190–201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L190-L201)**　对齐用例从 12 字节文件头出发，函数节的三个头字节后补一个 CB，让三个 AA 从 16 起。这里还用通用写节函数输出空结束节，最终模块写入器则直接追加单个零；末字节断言不能区分这两种形式。

</details>

<details>
<summary>按函数名查定义（17 项）</summary>

## 直接查定义

[`Writer::new` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L44-L46) · [`Writer::byte` L49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L49-L51) · [`Writer::bytes` L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L54-L56) · [`Writer::varint` L60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L60-L72) · [`Writer::signed_varint` L75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L75-L77) · [`Writer::le_u32` L80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L80-L82) · [`Writer::le_u64` L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L85-L87) · [`Writer::le_var_size_i64` L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L91-L96) · [`Writer::align_to` L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L100-L107) · [`Writer::len` L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L111-L113) · [`Writer::patch_u32` L116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L116-L118) · [`Writer::into_bytes` L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L121-L123) · [`write_section` L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L129-L147) · [`begin_offset_table` L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L152-L160) · [`tests::varints_follow_leb128` L167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L167-L178) · [`tests::signed_varints_are_zigzag` L181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L181-L188) · [`tests::aligned_sections_pad_relative_to_the_file` L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L191-L200)

</details>
