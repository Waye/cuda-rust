# qwen_decoder_cute · 为什么第 65 个 token 才要重做局部计算的准备？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/decoder_execution.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/decoder_execution.rs) · 选读 107 / 805 行 · 4 段 · 全文件 16 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/decoder_execution.rs) · [决策实验](../../map/decisions.md)

局部注意力每 64 个键一片。常驻路径只在片数发生变化时重备对应网格和临时区，合并网格仍由行数和头数决定。

[地图 11 · 缓存发布](../../map/decisions.md#step-11)　·　[L70–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/decoder_execution.rs#L70-L86)　·　[下一处 · 确定提交时机](3348-talker_decode.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L70–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/decoder_execution.rs#L70-L86)**　显式完成会取出流并返回同步错误。提前退出或展开时，析构函数尝试排空流，只能尽力清理，无法向正常调用者交付同步结果。

**[L160–196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/decoder_execution.rs#L160-L196)**　只接受一行或两行，键前缀要能表示为正 u32。行数乘 16 个查询头再乘片数，检查局部网格上限，最后计算带保护区的容量。单行 64 到 65 个键使局部块从 16 变成 32，合并块仍为 16。

**[L257–283](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/decoder_execution.rs#L257-L283)**　先检查流与缓冲区的上下文身份。片数不变直接复用，否则先申请带哨兵的临时区、准备启动，再替换旧字段。准备中途失败不会只换掉其中一项。

**[L779–804](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/decoder_execution.rs#L779-L804)**　测试覆盖 64、65、128、129 以及非法行数和超大键前缀。每块 130 个 f32，结尾另有 8 个保护值，单行两片需要 4168 个 f32。

</details>
