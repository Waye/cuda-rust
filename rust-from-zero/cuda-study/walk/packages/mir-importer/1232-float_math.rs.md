# mir-importer · 主机数学库中的汇编如何变成设备可识别的运算？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/float_math.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/float_math.rs) · 选读 118 / 952 行 · 4 段 · 全文件 19 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

导入器只识别一组已知模板，把它们还原成带类型的数学操作。模板名称和输入输出关系都得匹配。

[地图 08 · 乘加舍入](../../../map/decisions.md#step-08)　·　[L235–264](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/float_math.rs#L235-L264)　·　[下一处 · 标记普通乘加](../mir-lower/1403-arithmetic.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L235–264](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/float_math.rs#L235-L264)**　根据写回位置翻译返回类型，以内部占位函数名发出调用，保留参数、目标块和前一操作。后续阶段仍有明确的运算身份可供分派。

**[L274–292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/float_math.rs#L274-L292)**　先处理模板开头的空白以及已知的调试文本表示，再按实参数量分类。只能处理能认出的表示，改写成等价文本也可能错过。

**[L305–321](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/float_math.rs#L305-L321)**　三参数的 `fmadd` 按输出宽度选择类型。x86 的单精度与双精度模板还要匹配各自后缀。其他拼法返回未识别。

**[L339–390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/float_math.rs#L339-L390)**　首个操作数要同时有输入与写回位置，其余都必须只有输入。只接受 FP32 或 FP64 结果。匹配后沿用占位调用流程，避免把主机寄存器语法带到设备上。

</details>
