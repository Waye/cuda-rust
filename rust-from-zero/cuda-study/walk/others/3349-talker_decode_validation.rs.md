# qwen_decoder_cute · 如何验证没有偷偷推进长度或覆盖历史？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/talker_decode_validation.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/talker_decode_validation.rs) · 选读 89 / 393 行 · 4 段 · 全文件 15 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/talker_decode_validation.rs) · [决策实验](../../map/decisions.md)

分别构造入参错误和设备保护值错误。前者应允许再次调用，后者应保持已发布前缀并拒绝重试。验证条件不同。

[地图 11 · 缓存发布](../../map/decisions.md#step-11)　·　[L150–164](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/talker_decode_validation.rs#L150-L164)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L150–164](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/talker_decode_validation.rs#L150-L164)**　在调用之前保存长度。拒绝输入以后同时要求返回错误、长度没变、状态可用。只检查返回错误漏掉了后两个条件。

**[L245–267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/talker_decode_validation.rs#L245-L267)**　每步拿独立同步执行作参照，比较输出与缓存，再跨越一次新追加重查先前保留的输出，捕捉暂存区复用造成的别名问题。

**[L295–312](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/talker_decode_validation.rs#L295-L312)**　给一行、16 个头、一片的局部区末尾首个保护值写入异常内容。测试要求返回失败、长度停留在 1、设备状态带位 2，且流已经排空。

**[L313–345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/talker_decode_validation.rs#L313-L345)**　逐层逐位核对已发布前缀和未涉及的后缀，刻意跳过本次可能写过的一个槽。再试必须仍失败且整个缓存快照不再变化。这正是没有承诺物理回滚的证据。

</details>
