# cuda-intrinsics-gen · 为什么不把策略和宽度直接拼成指令？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/cp_async.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/cp_async.rs) · 选读 195 / 1,159 行 · 5 段 · 全文件 9 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

先按已支持的组合查找固定身份，再同时核对源声明、Rust 接口、目标和两种实现。这样可以阻止新组合借旧符号悄悄混入。

[地图 19 · 异步补零](../../../map/decisions.md#step-19)　·　[L32–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/cp_async.rs#L32-L64)　·　[下一处 · 生成导入分支](411-importer.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L32–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/cp_async.rs#L32-L64)**　四字节 ca 的完整与补零版本有不同的 ABI 编号、操作名、LLVM 符号及选择记录。补零版本的多个选择记录归到同一个可见操作。

**[L129–177](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/cp_async.rs#L129-L177)**　cg 只接纳十六字节的两种形式。没有命中的组合返回空，验证策略时立即报告不支持。

**[L178–223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/cp_async.rs#L178-L223)**　动态形式使用字节源指针与 u32 长度，完整形式使用字指针。两者均保留不安全接口，并核查原始路径和兼容路径。目录本身不声称已有运行时验证。

**[L225–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/cp_async.rs#L225-L255)**　检查方言和 LLVM 形参以及无返回值的约束，保留内存读写效果、线程作用域和 PTX 7.0、SM80 下限。无返回值的复制仍然有可见效果。

**[L306–341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/cp_async.rs#L306-L341)**　比较完整的选择记录集合。要求 LLVM NVPTX 走类型化调用，libNVVM 走内联 PTX，各自有证据配置，不能只看最后一个符号名相似。

</details>
