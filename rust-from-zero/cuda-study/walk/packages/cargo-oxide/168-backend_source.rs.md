# cargo-oxide · 有好几个 Oxide 包时后端从哪来？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/backend_source.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend_source.rs) · 选读 96 / 781 行 · 4 段 · 全文件 33 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

取 Cargo 实际解析的包，再据清单位置和 Git 提交还原源码目录。包在清单里写的是分支名还是版本号，不能单独回答实际选中的来源。

[地图 07 · 增量构建](../../../map/decisions.md#step-07)　·　[L154–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend_source.rs#L154-L186)　·　[下一处 · 判断可复用](167-backend.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L154–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend_source.rs#L154-L186)**　只检查已知设备栈包。路径依赖没有 Git 来源字段，有来源时要能抽出 Git 提交。这条路径依赖完整的后端源码树，普通注册表包无法直接提供。

**[L187–214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend_source.rs#L187-L214)**　相同来源只保留一次。零个来源返回未选中，一个可继续，多个不同来源明确报错。依赖图里包多并不等于后端来源多。

**[L221–249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend_source.rs#L221-L249)**　Git 来源从末尾片段取精确提交。目录向上走时同时核对工作区与后端清单，遇到仓库边界或包展开边界就停止，避免误选外层工程。

**[L306–311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend_source.rs#L306-L311)**　只从程序参数分隔符之前传递锁定和离线约束，避免运行程序自己的 `--offline` 改变元数据解析。

</details>
