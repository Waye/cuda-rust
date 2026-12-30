# cutile-compiler · 启动校验器应当在什么时候取出

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compiler/_function.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs) · 选读 49 / 1,504 行 · 2 段 · 全文件 42 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

编译过程会积累要在启动时检查的条件。调用端必须等编译完成再取得校验器，同时保存 IR 与校验结果。

[地图 08 · cuTile 缓存](../../../map/compiler.md#step-08)　·　[L1008–1041](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1008-L1041)　·　[下一处 · 检查能力](../cutile-ir/5257-capabilities.rs.md)

## 选读依据

**[L1008–1041](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1008-L1041)**　创建模块，按需检查生产者字段，再发射全局量和入口。有目标能力时对整个模块检查，连编译器新合成的操作也包括在内。

**[L1043–1057](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1043-L1057)**　绑定能力时，架构必须与编译器选定的设备一致。[实际调用点](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L833-L862)先绑定、再编译，最后才取得校验器。若过早复制，后移到启动阶段的约束会缺失。
