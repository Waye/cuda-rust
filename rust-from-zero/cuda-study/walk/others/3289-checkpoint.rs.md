# qwen3_8b_cute · 相同的模型权重类型一定有一样的数值单位吗？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/checkpoint.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/checkpoint.rs) · 选读 87 / 478 行 · 4 段 · 全文件 16 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/checkpoint.rs) · [决策实验](../../map/decisions.md)

两套构造过程都保留归一化参数，把七个投影矩阵改为打包格式。是否放大权重尺度取决于实际调用的构造路径。

[地图 15 · 量化尺度](../../map/decisions.md#step-15)　·　[L156–180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/checkpoint.rs#L156-L180)　·　[下一处 · 分开两种布局](../packages/cute-rs/2788-tensor.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L156–180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/checkpoint.rs#L156-L180)**　GPU 路径仍复制四组归一化权重，七个矩阵交给运行器量化。不能把整个层内所有存储都算作四位数。

**[L183–203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/checkpoint.rs#L183-L203)**　另一条路径逐矩阵调用主机量化构造。两者都生成相同的层类型。类型参数记录角色及宽度，当前定义没有把尺度倍率也放进类型。

**[L207–220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/checkpoint.rs#L207-L220)**　层大小是七份投影存储量，加上四组按两个字节计的归一化参数。不能用这个值解释 KV 缓存、工作区或模型加载期间的峰值。

**[L261–287](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/checkpoint.rs#L261-L287)**　两个整栈构造器一路保留各自选择，GPU 版本在层循环后同步流。核对基准路径时要从外层构造器跟进，单看同名字段不能确定数据来源。

</details>
