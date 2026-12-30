# rustc-codegen-cuda · 泛型实例为何可能阻止提前生成 cubin

[逐段目录](../../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs) · 选读 84 / 425 行 · 3 段 · 全文件 19 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

严格预生成只能处理当前产物能独立完成的情况。实例还分散在多个 PTX 包时，单独固定其中一份会遗漏运行时才合并的入口。

[地图 06 · 泛型入口](../../../map/compiler.md#step-06)　·　[L123–172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L123-L172)　·　[下一处 · 诊断入口缺失](../cuda-host/355-entry_registry.rs.md)

## 选读依据

**[L123–172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L123-L172)**　未请求时返回空。请求时先核对工具来源记录和代码生成指纹，避免把某次探测到的工具与另一次构建的输入混用。

**[L174–191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L174-L191)**　[后端收集结束](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L744-L760)立即检查是否需要合并 PTX，再查是否还有外部设备符号。任何一个成立都会拒绝严格预生成。未请求该模式时两种情况仍可继续。

**[L396–411](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L396-L411)**　测试直接构造两类无法独立完成的输入，验证各自的错误分支，并证明没有开启严格模式时两者可以并存。这项判定无须启动外部工具。
