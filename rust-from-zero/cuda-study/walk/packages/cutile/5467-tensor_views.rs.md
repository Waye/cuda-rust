# cuTile · 用真数据区分视图、共享和复制

[逐段目录](../../README.md) · [`cutile-rs/cutile/tests/tensor_views.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs) · 407 行 · 11 段 · 23 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

截取矩阵的前两列时，行距仍可能是原来的 4。只按新形状连续读取会错过行间空隙。　[L199–251](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L199-L251)

<details>
<summary>逐段核对原文（11 段）</summary>

从最简单的地址相等，一直读到切片后的指针对齐和宽块加载。越靠后，测试越关心元数据真的被传给哪份设备代码。最后一组虽有 CPU-only 注释，仍要查看初始化和最终有没有启动 kernel。

## 按源码顺序

**[L1–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L1-L61)**　六个小入口围绕 load_tile_like 与 store。同一路径分别覆盖一维、二维、两个元素、偏移、非连续步长和 32×32 宽块。输入动态维数，输出的分区决定读取形状。

**[L62–100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L62-L100)**　`arc_views_are_zero_copy` 三次换形，用设备指针相同、步长改变、回读值不变证明视图成立。再用 dup 的指针不同作对照。

**[L101–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L101-L122)**　不同元素数的 reshape 都要失败。`shared_storage_blocks_mutable_partition` 在另一个视图仍然存活时即便能 unwrap 外层 Arc，也不能获得底层独占写分区，用 catch_unwind 检查拒绝。

**[L123–156](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L123-L156)**　一份长度四的存储分别以 4 和 2×2 形状送入对应入口。按原顺序回读相同的四个元素，覆盖改变秩与实际封送。

**[L157–198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L157-L198)**　两个长度四的一维切片，起点为 4 与 2。它们形状相同，主机回读必须是两段不同数据。仅检查 shape 抓不到遗漏偏移。

**[L199–251](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L199-L251)**　从 4×4 取第 1、2 行的前两列，步长仍为 4、1，结果应为 4、5、8、9。取前两行的最后两列则为 2、3、6、7。两种视图都是 2×2，内存中每行之间有洞。

**[L252–278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L252-L278)**　`slice_chained` 先选行再选列。在 [1..3] 后再取列 1..3，第一项移动到偏移 5。看回读的 5、6、9、10 能同时检查偏移累加和父步长。

**[L279–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L279-L319)**　偏移一个 f32 后测得的对齐提示是 4。重排成 4×8 时要求保持此提示。第二例用 128×128 数据和 32×32 分块重做同一偏移，验证真实加载及全部 16,384 项结果。

**[L320–349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L320-L349)**　分别拒绝越界尾部、逆序、二维越界，以及把有间隔的 4×2 视图直接变成连续 8 项。最后一个例子的元素数是正确的，问题来自布局。

**[L350–387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L350-L387)**　全范围、单元素与省掉末轴切片分别检查 shape 或 strides。断言针对主机元数据，构造张量时仍调用 arange 与 sync。

**[L388–407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L388-L407)**　`slice_chained_accumulates_offset` 最后一个用例实际发起 passthrough_1d_2，再把结果搬回主机。两次偏移 2 和 3 的和是 5，因此只该读到 5、6。

</details>

<details>
<summary>按函数名查定义（23 项）</summary>

## 直接查定义

[`tensor_views_module::passthrough_1d` L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L19-L22) · [`tensor_views_module::passthrough_2d` L25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L25-L28) · [`tensor_views_module::passthrough_1d_2` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L31-L34) · [`tensor_views_module::copy_4` L39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L39-L42) · [`tensor_views_module::copy_2x2` L47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L47-L50) · [`tensor_views_module::copy_32x32` L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L56-L59) · [`arc_views_are_zero_copy` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L63-L99) · [`invalid_view_shape_is_rejected` L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L102-L108) · [`shared_storage_blocks_mutable_partition` L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L111-L121) · [`arc_views_work_with_different_rank_kernels` L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L124-L155) · [`slice_1d_offset` L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L160-L178) · [`slice_1d_middle` L181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L181-L197) · [`slice_2d_rows_only` L200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L200-L223) · [`slice_2d_columns_non_contiguous` L226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L226-L250) · [`slice_chained` L253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L253-L277) · [`view_of_offset_slice_keeps_measured_alignment` L280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L280-L296) · [`view_of_offset_slice_launches_with_wide_tiles` L299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L299-L318) · [`slice_out_of_bounds_rejected` L322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L322-L332) · [`slice_preserves_view_reshape_rejection` L335](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L335-L348) · [`slice_full_range_is_identity` L356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L356-L364) · [`slice_single_element` L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L367-L374) · [`slice_2d_partial_axes` L377](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L377-L386) · [`slice_chained_accumulates_offset` L389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L389-L407)

</details>
