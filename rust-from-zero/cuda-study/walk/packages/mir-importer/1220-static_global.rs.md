# mir-importer · 表指向另一张表时，怎样避免反复创建全局对象？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs) · 选读 105 / 634 行 · 4 段 · 全文件 13 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

先把自身放进按键索引的集合，再沿每条引用追查目标与大小。名字能查到和偏移可表示是两道检查。

[地图 17 · 指针重定位](../../../map/decisions.md#step-17)　·　[L71–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs#L71-L102)　·　[下一处 · 核定去重条件](1218-promoted.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L71–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs#L71-L102)**　命中现有键就返回。新建之前检查共享类型、初始化所需的地址空间、实际分配长度和类型，嵌套共享对象不能当普通字节保存。

**[L145–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs#L145-L168)**　给同一个操作挂上类型、键、字节、重定位和对齐。用上一个操作的位置维持插入顺序，随后把新结果登记到集合。

**[L170–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs#L170-L181)**　登记完成后才沿引用递归。回到相同静态键时，查表能终止这一次物化，不能据此推断任意 Rust 循环初始化都合法。

**[L189–225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/static_global.rs#L189-L225)**　静态和提升对象走各自的建立路径，统一比较目标加数与分配大小。这里拒绝严格大于的情况，等于时仍允许表示末尾后一位。

</details>
