# cute-rs · 什么需要带到设备，什么必须留给调用者

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs) · 513 行 · 17 段 · 18 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

哪些线程负责哪些位置可以静态决定。实际指针、矩阵范围和块号要在执行时补齐，尤其是靠近边界的块。　[L1–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L1-L29)

<details>
<summary>逐段核对原文（17 段）</summary>

## 按源码顺序

**[L1–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L1-L29)**　对同一个 CTA 的一次协作复制，布局与整除条件可先固化。真实指针、矩阵范围、块号和线程号要等执行时才有。

**[L30–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L30-L50)**　`finish_async_copies` 按顺序提交当前线程的组，等待未完成组降到零，再由 NamedBarrier 同步约定参与者。单阶段先全部等完，不能据此推断多阶段流水线自动重叠。

**[L51–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L51-L78)**　GmemMatrix 公开四个字段。行距可以大于列数，LD 同时承载步长与类型级整除承诺。repr(C) 和固定字段顺序方便 [导入器按序读出](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L350-L361)。

**[L79–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L79-L108)**　SmemTile 的 base 和 capacity 是运行时数据，Layout 仅占类型位置。Copy 与 Clone 复制描述，两个描述仍可能指向同一区域，访问冲突需外部防止。

**[L109–132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L109-L132)**　from_stage_bytes 由元素和共享布局导出一槽字节数。从共享区加固定起始字节再加 slot × 槽宽，转成 T 指针，容量换算成元素。调用者保证槽号、对齐和存活。

**[L133–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L133-L171)**　SharedRow 只借用 tile 并保存起始行列，N 进入类型。zip_fold 先核对另一侧长度，允许两边采用不同物理布局，空段返回初始累加器。

**[L172–205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L172-L205)**　zip_fold_unchecked 把额外的长度证明交给外层。按逻辑顺序取另一侧第 i 项和共享区 column+i，回调参数顺序是累加器、共享值、全局值。不主动重排规约。

**[L206–236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L206-L236)**　from_raw_parts 只保存指针与容量。next_tile 将 T 指针推进当前容量，假设后面另有同样大的有效分配范围。

**[L237–270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L237-L270)**　trailing_views 先跳过 T 区，再改变指针类型，最后按 U 计算附加偏移。读写视图指向同一片区域。切换访问阶段必须同步，生命周期和合法性由 unsafe 调用者维护。

**[L271–306](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L271-L306)**　row_tile 静态检查正子块行数、相同列数和步长、零偏移及一致的 swizzle。用子块行数乘行步长计算容量与起点。文档还要求能完整分块，函数体没有检查父行数取余或实际容量。

**[L307–342](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L307-L342)**　local_tile 复用按行分块。row_view 借出逻辑行而不加载。借出期间要求有效、已初始化、异步写入完成且没有冲突写入，空段没有元素坐标要访问。

**[L343–376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L343-L376)**　get 对每个坐标单独应用 crd2idx_2d。load 用 from_fn 逐项生成寄存器块。相邻列在有重排时未必对应连续物理内存。

**[L377–415](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L377-L415)**　store_at 与 get 对称地把坐标转为真实写入位置。store 拆开寄存器数组逐项调用。即使接收者是共享借用，底层仍通过裸指针写入。

**[L416–441](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L416-L441)**　store_packed_f16x2 专为 f16。要求列步长 1，重排不改变最低位。将两项转换后一并以 u32 写入。偶数列、成对有效与最终地址对齐都要满足。

**[L442–466](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L442-L466)**　`copy_g2s` 的坐标按块计，16×8 的块在 (2,3) 从元素 (32,24) 开始。每个线程在同一路径执行，边缘通过缩短有效读取并补零处理。真实行距要兑现 LeadingDim 的承诺。

**[L467–484](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L467-L484)**　inline(never) 的函数体最终 unreachable。设备编译期由 [路径和七个类型参数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/registry.rs#L794-L809) 识别并替换，包括 impl LeadingDimMarker 推出的第七项。主机直接调用不会模拟复制。

**[L485–513](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L485-L513)**　测试在指定类型上核对 GmemMatrix 为四个 usize，SmemTile 为两个 usize。使用空地址只检查表示，没有解引用。

</details>

<details>
<summary>按函数名查定义（18 项）</summary>

## 直接查定义

[`finish_async_copies` L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L41-L49) · [`Clone for SmemTile<T, Layout>::clone` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L104-L106) · [`SmemTile<T, Layout>::from_stage_bytes` L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L118-L130) · [`SharedRow<'_, T, Layout, N>::zip_fold` L157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L157-L170) · [`SharedRow<'_, T, Layout, N>::zip_fold_unchecked` L178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L178-L203) · [`SmemTile<T, Layout>::from_raw_parts` L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L214-L220) · [`SmemTile<T, Layout>::next_tile` L229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L229-L235) · [`SmemTile<T, Layout>::trailing_views` L248](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L248-L268) · [`SmemTile<T, Layout>::row_tile` L283](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L283-L305) · [`SmemTile<T, Layout>::local_tile` L314](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L314-L319) · [`SmemTile<T, Layout>::row_view` L331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L331-L341) · [`SmemTile<T, Layout>::get` L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L354-L357) · [`SmemTile<T, Layout>::load` L369](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L369-L375) · [`SmemTile<T, Layout>::store_at` L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L386-L389) · [`SmemTile<T, Layout>::store` L400](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L400-L413) · [`SmemTile<f16, Layout>::store_packed_f16x2` L427](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L427-L439) · [`copy_g2s` L469](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L469-L483) · [`tests::runtime_carriers_are_only_the_visible_abi_fields` L492](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L492-L512)

</details>
