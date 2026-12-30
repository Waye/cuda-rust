# cutile-compiler · 十一项怎样按顺序数出来？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/kernel_entry_generator.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/kernel_entry_generator.rs) · 选读 107 / 916 行 · 4 段 · 全文件 25 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

对秩 r 的张量，入口先准备 1 + 2r 项。可写参数另有 2r 项分区信息。这里的公式针对该生成器的张量分支，不适用于普通标量或其他编程模型。

[地图 03 · 张量与指针](../../../map/decisions.md#step-03)　·　[L177–202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/kernel_entry_generator.rs#L177-L202)　·　[下一处 · 构建视图](../cutile/5337-_tileir.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L177–202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/kernel_entry_generator.rs#L177-L202)**　先推入地址，再按轴成组放入维度和步长。可写时加上分区维度和步长。秩为一时得到 5、3、3，顺序必须与主机侧一致。

**[L205–217](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/kernel_entry_generator.rs#L205-L217)**　构造动态元素列表时只取标记为 −1 的位置。生成形参和取动态值是两步，有参数槽不表示视图计算一定使用它。

**[L274–306](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/kernel_entry_generator.rs#L274-L306)**　可写视图的完整张量尺寸先用动态量表达，不能把一次写回的片宽当成整块分配长度。动态值再附加非负和特化允许的整除信息。

**[L351–385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/kernel_entry_generator.rs#L351-L385)**　步长的静态描述和动态实参重新组成数组，建立初始令牌。已知地址对齐时才能附加整除假设，随后用指针、形状、步长和令牌构建张量。

</details>
