# cute-rs · 从一个 K64 到下一个，两个输入指针各加多少？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/__compiler.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/__compiler.rs) · 选读 78 / 194 行 · 4 段 · 全文件 10 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

值切片的行内数据连续，尺度切片的下一组四个字节却位于下一个布局单元。两者各自需要自己的行基址。

[地图 15 · 量化尺度](../../../map/decisions.md#step-15)　·　[L104–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/__compiler.rs#L104-L124)　·　[下一处 · 验证片段边界](2784-gemv.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L104–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/__compiler.rs#L104-L124)**　值张量保留逻辑行与 K，尺度布局按 128 行、每块四组且每组 16 个元素向上取整。这里构造的是视图，原指针存储必须满足后续访问范围。

**[L129–143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/__compiler.rs#L129-L143)**　值行起点按批次和行号乘半个 K，尺度起点由规范布局函数单独计算。两个缓冲区不会共用一个线性下标。

**[L148–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/__compiler.rs#L148-L158)**　沿 K 每步推进 32 个值字节和 512 个尺度字节。后者是到下一块的间隔，每步实际只读其中四个字节。

**[L164–194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/__compiler.rs#L164-L194)**　窄位读取和点积到达设备编译标记，普通主机调用会进入不可达分支。主机可验证布局和量化，硬件点积还要跟到导入与导出规则。

</details>
