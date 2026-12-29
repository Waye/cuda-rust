# Qwen3 8B 预览 · 一份模型如何复用多个 CuTe 示例

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/lib.rs) · 116 行 · 6 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/lib.rs#L1-L22)**　注释给出的流水线从 4096 宽隐藏状态开始。每层两次 RMSNorm，先 QKV、QK 归一化、旋转位置和分组查询注意力，再 O 投影与残差，之后 Gate、Up、SwiGLU、Down 和第二次残差。36 层后还有最终归一化。32 个查询头对 8 个 KV 头，按此形状每四个查询头共享一组 KV。

**[L23–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/lib.rs#L23-L37)**　模块同时要求公开和私有项文档。`config`、`nvfp4`、`checkpoint`、`benchmark` 是本模型直接暴露的配置、低精度实现、权重来源和执行测量入口。注释中的 NVFP4 每 16 项使用一份缩放。

**[L38–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/lib.rs#L38-L57)**　`#[path]` 从 rope_cache_cute 借用注意力宿主逻辑和 KV 分块内核，再从 qwen_decoder_cute 引入小行数的解码投影、嵌入和逐元素操作。相对路径意味着目录重构也影响此模型。

**[L58–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/lib.rs#L58-L82)**　公开的 `attention_metadata`、`decoder`、`ffn` 承载宿主形状与参数检查。实际投影与旋转写缓存内核只在 crate 内部或私有模块可见，分开面向调用者的契约和实现。

**[L83–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/lib.rs#L83-L102)**　`model` 暴露同步组合，RMSNorm 的设备内核与宿主分派各自复用。`operator` 再把 KV 缓存、注意力输入与调度封装起来。

**[L103–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/lib.rs#L103-L116)**　归约次序规划与 FMA 链、split-K 参考内核分别复用，提示数值差异还可能由累加顺序造成。最后公开 rotary 频率及表生成。这里大量模块没有在当前目录定义，只从本地 src 文件名无法还原依赖面。
