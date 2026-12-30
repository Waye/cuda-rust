# cuda-oxide-codegen · 为什么在转换成 LLVM 之前就选后端

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs) · 选读 316 / 2,234 行 · 7 段 · 全文件 62 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

同一内建函数在 llc 和 libNVVM 下可能要用不同签名。先基于有类型的 MIR 做选择，降级后再用实际出现的数学库符号检查预测。

[地图 05 · 后端选择](../../../map/compiler.md#step-05)　·　[L494–554](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L494-L554)　·　[下一处 · 选目标方言](728-export.rs.md)

<details>
<summary>展开关键代码与边界（7 段）</summary>

## 选读依据

**[L494–554](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L494-L554)**　找到 `libdevice.10.bc` 还要有合适的 `llvm-link`。为所选后端收集生成式内建函数的需求，按该调用约定降级。若 `__nv_*` 使用情况与预测不同就拒绝继续。

**[L578–650](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L578-L650)**　NVVM 路径先用通用导出配置预览一次，识别功能下限，再取具体目标、选择方言并修改模块。最终文本必须重新生成，复用预览会漏掉改写。

**[L655–668](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L655-L668)**　要求单独可用的 PTX 时，先检查数学库能否链接，再拒绝其他无法解决的外部符号。[缺工具的诊断](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1305-L1322)区分找不到位码与缺少匹配的链接器。

**[L696–749](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L696-L749)**　清除旧产物，按选好的配置真正导出。若输出 NVVM IR，返回目标和种类，让消费者继续构建。PTX 分支则把公共符号与可选的位码路径交给下游。

**[L774–816](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L774-L816)**　对单独交付的 PTX 再解析一次成品，避免工具都成功却遗留 `__nv_*` 声明。允许后续链接的策略可以保留这些符号。

**[L1125–1178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1125-L1178)**　先看严格依赖，如正弦和浮点余数。舍入与符号操作只在已经选择 NVVM 后才计入额外依赖。浮点最小最大值展开成比较与选择，两边都无须引入数学库。

**[L1264–1280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1264-L1280)**　单独交付 PTX 的策略锁定格式。允许后续链接时，显式要求 NVVM IR 优先，否则只有严格依赖且无法提前链接才转过去。

</details>
