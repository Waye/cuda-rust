# mir-importer · 静态对象能否先把所有缺失字节补零？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/rvalue/statics.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/statics.rs) · 选读 193 / 753 行 · 5 段 · 全文件 21 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

指针的加数要先从原分配读取。扁平字节、对齐要求、重定位清单是三个独立输入。

[地图 17 · 指针重定位](../../../map/decisions.md#step-17)　·　[L357–381](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/statics.rs#L357-L381)　·　[下一处 · 登记依赖目标](1220-static_global.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L357–381](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/statics.rs#L357-L381)**　版本号和条数之后依次写源偏移、宽度、目标地址空间、目标加数与带长度的键。目标键不依赖当次进程的主机地址。

**[L390–443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/statics.rs#L390-L443)**　静态初始化另走分配路径，有重定位时只接受八字节指针。按源偏移排序后，一个游标就能拦截重叠、加法溢出和越过源对象末端的槽。

**[L444–498](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/statics.rs#L444-L498)**　先读原始加数，再按来源解析静态对象或常量分配，后者指向地址空间 1。保存符号和身份后，才把普通字节里的空位填零。

**[L616–649](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/statics.rs#L616-L649)**　提升外层指针要求唯一的后备分配，读取它自己的位置与目标偏移。不能把指针占的八字节当成后备对象的长短。

**[L650–674](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/statics.rs#L650-L674)**　先获得目标对象的完整初始化信息，随后按起点和期望大小投影子范围。外层引用指向内部时尤其需要保留这一步。

</details>
