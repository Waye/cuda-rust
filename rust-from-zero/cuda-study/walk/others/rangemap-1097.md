# RangeMap · 为什么可写访问需要切开区间

[逐段目录](../README.md) · [`cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs) · 333 行 · 15 段 · 12 个 Rust 函数或声明

可写查询先在区间端点切开已有段，修改才能只作用于目标范围。零长度查询不应改变分段。　[L136–162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L136-L162)

<details>
<summary>逐段核对原文（15 段）</summary>

## 按源码顺序

**[L1–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L1-L26)**　来自 Miri 的区间表，用一条非空半开区间携带整段数据，节省大面积相同状态的空间。底层是有序 Vec，调用者不应依赖具体合并程度。

**[L27–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L27-L42)**　`new` 零字节时保留空向量，正长度建立唯一覆盖全域的初值块。这两种表示给后续读取最后一段带来不同前置条件。

**[L43–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L43-L69)**　`find_offset` 在左闭右开下标窗口二分，比较命中段起点和终点收缩窗口。偏移必须在域内，进度和边界有 debug_assert，不能视为带错误值返回的通用查询。

**[L70–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L70-L78)**　`iter` 不修改边界，返回的是每个相交块的原始起点。块为 [3,9) 而查询 [5,7) 时首项报告 3。只读接口不宜借内部可变性改状态，否则会同时改变请求范围以外的位置。

**[L79–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L79-L98)**　零长度先选空切片，但后面仍取 `self.v.last().unwrap()` 验证尾界。在容量也为零的表上，读 [0,0) 会 panic，而对应可写查询会给空迭代器。这对照已在独立探针复现。

**[L99–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L99-L106)**　`iter_mut_all` 只给数据的可变引用，避免调用者破坏区间边界。`iter_all` 克隆范围并共享数据，适合观察当前分段。

**[L107–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L107-L135)**　`split_index` 在端点返回 false。内部切分时先缩短首段，克隆原数据并插入新后半段。Vec 插入会移动后续记录，复杂度还受分段数影响。

**[L136–162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L136-L162)**　`iter_mut` 对零长度直接跳过切分。非空时先二分找到起点所在段，若产生新后半段，就把起始编号加一。

**[L163–174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L163-L174)**　遍历到区间尾的同时尝试合并相邻相等数据。预算起始值为 3，成功合并按删掉的段数增加，未合并减一，归零后停止进一步比较。代码的实际条件比“遇到一个短块就停止”的注释更细。

**[L175–214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L175-L214)**　每轮先记录是否已覆盖请求尾，再移动到排除端。需要合并时扩首块范围并 splice 删除后续块，同步回调 end_idx。合并减少分段数，移动向量仍有成本。

**[L215–229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L215-L229)**　最后切开终点，保留前半段，按包含末项的切片交出可变引用。调用者拿到的条目已严格落在请求区间内。

**[L230–245](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L230-L245)**　`to_vec` 按单个偏移展开，避免把某一次恰好使用的分段形状当成逻辑内容。

**[L246–267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L246-L267)**　`basic_insert` 检查单位置写入后分成三块，并测试非空表内两次零长度可写遍历都不改变值或分段。

**[L268–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L268-L319)**　`gaps` 在两个分散位置造出五段，再批量变更符合条件的值。新写成相等的段在这次迭代后仍可分开，下一次空操作的非零长度可写迭代会合并它们。

**[L320–333](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L320-L333)**　两个越界测试都预期 panic。它们没有覆盖空表的零长度只读查询。

</details>

<details>
<summary>按函数名查定义（12 项）</summary>

## 直接查定义

[`RangeMap<T>::new` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L31-L41) · [`RangeMap<T>::find_offset` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L44-L68) · [`RangeMap<T>::iter` L75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L75-L97) · [`RangeMap<T>::iter_mut_all` L99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L99-L101) · [`RangeMap<T>::iter_all` L103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L103-L105) · [`RangeMap<T>::split_index` L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L110-L134) · [`RangeMap<T>::iter_mut` L142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L142-L227) · [`tests::to_vec` L235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L235-L244) · [`tests::basic_insert` L247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L247-L266) · [`tests::gaps` L269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L269-L318) · [`tests::out_of_range_iter_mut` L322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L322-L325) · [`tests::out_of_range_iter` L329](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/rangemap/src/lib.rs#L329-L332)

</details>
