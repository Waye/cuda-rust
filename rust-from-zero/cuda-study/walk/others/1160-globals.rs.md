# export_test · 看到 LLVM 里出现 i64 就说明它写死了地址吗？

[逐段目录](../README.md) · [`cuda-oxide/crates/llvm-export/tests/export_test/globals.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/globals.rs) · 选读 106 / 489 行 · 4 段 · 全文件 11 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/globals.rs) · [决策实验](../../map/decisions.md)

查看整数的产生式和用到的符号。现代与旧版指针语法不同，依赖关系必须一致。

[地图 17 · 指针重定位](../../map/decisions.md#step-17)　·　[L318–345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/globals.rs#L318-L345)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L318–345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/globals.rs#L318-L345)**　先建带一个标签的紧凑引用，再建目标。前者的八字节初始值全为零，靠记录中的目标键才能找到后者。

**[L347–372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/globals.rs#L347-L372)**　两种方言都保留紧凑布局、对齐 1 和经地址空间转换的目标符号。`ptrtoint` 在这里把符号表达式装进整数槽，实际地址留给后续工具确定。

**[L416–451](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/globals.rs#L416-L451)**　双槽例同时覆盖不同目标空间和非零加数。断言要求字节寻址及两个符号出现，排除从裸整数反造地址。具体各槽读到的值另由设备实验区分。

**[L474–489](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/globals.rs#L474-L489)**　丢失目标键时要求导出报错并指出键名。用空指针代替会让本可定位的编译错误拖到执行时才暴露。

</details>
