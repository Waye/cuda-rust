# provider 说明 · 谁负责选择，谁负责释放

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md) · 59 行 · 5 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L1-L12)**　静态库预装描述和 LTOIR。动态 provider 嵌入数据后供汇编器查询，具体实现选择与实际实例化留在两个回调中。

**[L13–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L13-L21)**　create 解析一次，按调用点给候选目录，当前文档描述对兼容项统一打零分，再给选中符号生成 LTOIR，最后单独释放缓冲和状态。接口支持排名不等于这里已在做性能调优。

**[L22–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L22-L44)**　两种形式共享 oxide-tilebc 的目录编码。示例为已有 LTOIR 指明 sm_120。bytecode 版本需匹配汇编器对当前预览格式的要求，和 provider ABI 版本作用不同。

**[L45–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L45-L53)**　声明不属于本库时返回无支持，允许其他实现接管。选中后还需核对符号与架构。错误、未解析调用和不支持表示的阶段不同。

**[L54–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/README.md#L54-L59)**　说明约定了配对释放、只读状态和 panic 隔离。实际验证要继续查 FFI 的每条错误路径，特别是返回后哪边持有内存。可用专门日志开关观察调用顺序。
