# lean-exporter · 先通过的内核会先删断言吗？

[逐段目录](../../README.md) · [`cuda-oxide/crates/lean-exporter/src/runner.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs) · 选读 123 / 704 行 · 4 段 · 全文件 14 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

运行器先准备所有带验证属性的内核，再核查各组证明。整组成功后才统一修改 IR，避免部分成功时已经改掉前面的函数。

[地图 17 · 保留断言](../../../map/optimization.md#step-17)　·　[L111–136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L111-L136)　·　[下一处 · 拆失败块](../mir-lower/1407-control_flow.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L111–136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L111-L136)**　缓存键包含工具链声明、按顺序读取的库路径及内容和完整的 Lean 源码。优先读编译产物，缺少入口产物时改查源文件。库清单为空时放弃生成键。

**[L546–564](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L546-L564)**　只挑选带验证属性的 MIR 函数。没有匹配项时直接成功返回，因此单看返回成功不能知道有多少个内核获得证明。

**[L591–633](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L591-L633)**　仅导出模式在运行证明之前返回。正常模式逐个内核检查，单个内核可并行验证多个分片。任一检查失败就提前返回，不执行后面的删除循环。

**[L635–669](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L635-L669)**　只对已准备的程序逐条擦除记录中的操作，并打印前提和证明目标。输出数值是否符合算法意图需要另做对照。

</details>
