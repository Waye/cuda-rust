# cutile-ir · 为什么有了支配检查还要模拟写入器？

[逐段目录](../../README.md) · [`cutile-rs/cutile-ir/src/ir/module.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs) · 选读 116 / 486 行 · 4 段 · 全文件 26 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

前者检查操作数在这个位置能否被使用。后者另查读写两端分配值编号时是否会同步前进。函数体作用域正确也可能写错结果数。

[地图 12 · 字节码验证](../../../map/optimization.md#step-12)　·　[L217–245](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L217-L245)　·　[下一处 · 对照版本](5270-requirements.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L217–245](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L217-L245)**　按函数从空的可见值集合开始检查。父作用域能为嵌套区域提供值，局部值不应从一个分支直接泄漏到相邻分支。

**[L263–309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L263-L309)**　块参数先可见，每条操作先查输入，再登记能找到的结果并检查嵌套区域。找不到结果实体时这一步仍会继续，专门的编号检查负责补查。

**[L412–433](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L412-L433)**　固定结果数由读端按操作码决定。若写端认为一条指令多产生一个值，此后所有编号都可能错一位。还要核对每个声明结果确有值记录。

**[L468–485](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L468-L485)**　进入块时保存下一个编号，退出时清掉当前块内的映射并恢复计数。兄弟块可以复用数字，不能直接复用彼此的值。

</details>
