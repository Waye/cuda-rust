# cutile-compiler · 如何避免检查一次从未发生的访问？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compiler/checks/placement.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs) · 选读 327 / 655 行 · 8 段 · 全文件 4 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

先确认访问是否一定执行，再找操作数都可见的循环入口。不能证明每次都访问时保留原位判断，外移后还要处理迭代次数为零的情况。

[地图 10 · 移动边界检查](../../../map/optimization.md#step-10)　·　[L103–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L103-L135)

<details>
<summary>展开关键代码与边界（8 段）</summary>

## 选读依据

**[L103–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L103-L135)**　禁用外移、访问位于条件块、循环带 continue，都会阻止这次移动。动态轴长也是依赖项，必须能在新位置取得。

**[L146–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L146-L175)**　只从最内层计数器提取单变量形式。依赖它的动态下标要求单位步长，不能默认最后一次执行正好落在上界减一。

**[L195–230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L195-L230)**　有静态范围时要求极值能装入 i32。没有范围证明时，直接使用计数器仍可按边界替代，乘上比例再加偏移却可能回绕，因此拒绝这种替代。

**[L232–253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L232-L253)**　继续往外移时，内层必须确定非空、直接嵌套，外层不能提前跳过，所依赖的值还须在目标入口前就已定义。

**[L342–389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L342-L389)**　外移目标可能为空时记下上下界。另行判断下标非负性。只查上界会让 −1 通过，范围未知时要生成下界检查。

**[L390–424](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L390-L424)**　禁止设备检查的配置会同时拒绝原位检查和循环入口检查。移动只减少动态执行次数，检查仍占设备资源。

**[L482–545](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L482-L545)**　非负轴长和正分片宽下，块数按商加 `min(余数, 1)` 计算。轴长是 i32 最大值、分片宽 32 时结果为 67,108,864，避免先给轴长加 31 造成回绕。

**[L572–630](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L572-L630)**　合并非负与上界检查，再把循环为空作为另一个通过条件。这里的“空”由循环上下界决定，与视图的轴长是否为零是两件事。

</details>
