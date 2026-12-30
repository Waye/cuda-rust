# mir-lower · 数组元素的步长应当听谁的？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/types/layout.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/layout.rs) · 选读 69 / 691 行 · 3 段 · 全文件 17 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

优先沿用前端记录的完整对象尺寸，包括末尾填充。降到另一套类型后再数可见字段，可能已经丢掉原先的步长。

[地图 04 · 字段与填充](../../../map/decisions.md#step-04)　·　[L284–315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/layout.rs#L284-L315)　·　[下一处 · 建立槽表](1436-struct_layout.rs.md)

## 选读依据

**[L284–315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/layout.rs#L284-L315)**　结构体、元组和枚举优先取已有总大小，数组递归取元素存储大小并检查乘法。若没有可用的总大小就返回未知，交给具体用途继续判断。

**[L326–351](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/layout.rs#L326-L351)**　整数宽度向上取整到字节，浮点有明确尺寸。当前目标的普通地址空间指针按 8 字节处理，不能把这个数字推广给共享空间指针。

**[L352–362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/layout.rs#L352-L362)**　嵌套数组继续递归，元素步长未知或长度乘积溢出时不承诺具体值。这个分支返回的是可用于计算地址的间距。
