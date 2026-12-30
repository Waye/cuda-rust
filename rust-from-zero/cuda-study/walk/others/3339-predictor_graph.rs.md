# qwen_decoder_cute · 为什么同一张图能预测下一帧，却不能随便换输入形状？

[逐段目录](../README.md) · [`cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs) · 选读 186 / 597 行 · 7 段 · 全文件 13 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs) · [决策实验](../../map/decisions.md)

预测器把五层、十五个待生成码和两种行数编入计划。输入值可以变，图中引用的存储、操作顺序和网格由计划持有。

[地图 14 · 图重放](../../map/decisions.md#step-14)　·　[L96–134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L96-L134)　·　[下一处 · 保留设备错误](3340-predictor_graph_kernel.rs.md)

<details>
<summary>展开关键代码与边界（7 段）</summary>

## 选读依据

**[L96–134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L96-L134)**　结束捕获时先取得原始图，再创建可执行对象。显式结束后解除清理标志。未正常退出的捕获仍要尝试重新绑定上下文、结束捕获并销毁临时图，防止流一直留在捕获中。

**[L294–321](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L294-L321)**　单独建流并等待上下文就绪。两行预填充与一行解码各有暂存，每步位置表提前上传，每层预留 16 行 KV。这样后续重放不必动态扩容。

**[L341–357](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L341-L357)**　预热与捕获都走同一个提交函数。先确认预热完成，捕获时即使提交返回错误也先尝试结束捕获。省去可选捕获步骤就能保留逐次提交路径作对照。

**[L361–374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L361-L374)**　两个输入都要求同上下文、恰好一行且宽度 2048。被标为不可用的计划要求重建，不能靠换一个合法输入来清除错误。

**[L410–461](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L410-L461)**　同步后把调用者两份输入填入内部地址，随后启动图或逐次提交。最终结果复制到调用者拥有的缓冲区。这些复制在重放区域之外，计时只包住图会漏掉它们。

**[L465–484](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L465-L484)**　等待提交完成，检查状态、回读码并核对数量后才恢复可用。同步返回允许调用者释放本次输入，同时保留属于本次的输出。

**[L497–512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/predictor_graph.rs#L497-L512)**　每帧首先清状态，第一步从两行开始，后续改用反馈行。键数固定从 2 增至 16，始终在单个 64 键分片内。同一仓库的 Talker 缓存随步数增长，达到下个分片边界时还要重做准备。

</details>
