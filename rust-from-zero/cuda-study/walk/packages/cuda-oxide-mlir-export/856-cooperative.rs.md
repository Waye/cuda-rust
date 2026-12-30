# cuda-oxide-mlir-export · 从九个操作数生成统一的部分读取

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs) · 137 行 · 9 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

边缘块可能只有部分字节有效。异步复制指令同时需要目标宽度和实际可读字节数，不能把整笔复制都当作有效。　[L119–137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L119-L137)

<details>
<summary>逐段核对原文（9 段）</summary>

这是一个重要的支持范围差异。[方言能给多种标量求宽度](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L109-L132)，[主机计划允许多种元素宽度](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L320-L342)，本路径只接受两字节载体。4 B 的主机实验不能证明这里可以生成 f32 内核。

## 按源码顺序

**[L1–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L1-L29)**　该路径需要部分读、剩余目标补零的语义。直接跳过操作会残留旧共享数据。因此改用 NVVM 的源字节数操作数，提交、等待和屏障留在调用点。

**[L30–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L30-L51)**　CopyTranslation::translate 包装并验证源操作。f16 保持浮点类型，其他能以两字节传输的载体走 i16，避免把 BF16 位模式当 f16 做数值转换。

**[L52–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L52-L66)**　消费元素属性，确认剩余输入结构符合九操作数协议。由 atom、四张布局、固定元素宽度 2 重建计划，接着选择 global 1 和 shared 3 地址空间。

**[L67–73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L67-L73)**　对传入的线程号先取余再扩到 64 位，将 TV 的线程模式变成动态格号部分。取余无法补出缺席线程，调用者依然必须满足参与契约。

**[L74–89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L74-L89)**　块坐标乘块大小求原点。用原始块编号与总尺寸整除后的上界比较，再结合后面的实际坐标判断。最后一个部分块可能有效，不能只靠整块数直接丢掉。

**[L90–101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L90-L101)**　编译期步进每线程值索引，按每组 atom/2 个元素处理。值模式可以静态求数，线程模式保留动态计算，两者相加得格子。行取余，列取商。

**[L102–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L102-L112)**　目标用组合字节图和 i8 GEP。源端把块内坐标加上块起点，检查行列并同时要求块号有效。取剩余列数与一组元素数的较小者，无效时 select 为零。

**[L113–118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L113-L118)**　有效元素数乘 2 转 i32。源偏移按元素算，GEP 前选择有效偏移或零。和 [主机先分支的参考模型](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L292-L321) 相比，这里可以先产生整数运算再选择，真正形成指针时使用选择结果。

**[L119–137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L119-L137)**　发出 nvvm.cp.async.shared.global，第三个参数决定实际读取字节数，size 仍是固定目标宽度。16 B 选 cg，其他选 ca。循环内没有生成按容量检查、commit、wait 或块屏障。

</details>
