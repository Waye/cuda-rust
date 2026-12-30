# cargo-oxide · 后端文件与设备选项为什么走两条路？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs) · 选读 42 / 1,142 行 · 3 段 · 全文件 52 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

后端是 rustc 实际加载的程序，设备策略只与产生相关设备代码的包有关。两者若都做成全局参数，会扩大普通主机依赖的重编范围。

[地图 07 · 增量构建](../../../map/decisions.md#step-07)　·　[L415–428](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L415-L428)　·　[下一处 · 追溯产物](166-artifact_identity.rs.md)

## 选读依据

**[L415–428](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L415-L428)**　合并参数后先剔除旧包装层配置。只在已提供的参数覆盖了受控选项时补上相应限制，后端选择参数仍显式写入。

**[L448–460](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L448-L460)**　按完整配置名或等号边界识别由包装层管理的旧选项。前缀相同的用户自定义名字不能被一并吞掉。

**[L608–622](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L608-L622)**　后端文件内容对应的标识被加进全局 cfg，设备策略则以单独环境变量交给命令。前者使同路径替换也能反映在参数里，后者由使用设备代码的宏跟踪。
