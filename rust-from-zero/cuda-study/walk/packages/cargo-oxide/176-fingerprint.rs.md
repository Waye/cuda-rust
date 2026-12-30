# cargo-oxide · 为什么不直接保存所有环境变量？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs) · 选读 131 / 473 行 · 4 段 · 全文件 14 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

编译器实际收到的选项才影响这条路径。先把不同来源收敛为最终配置，再按确定顺序记录，避免环境遍历次序制造无效差异。

[地图 07 · 增量构建](../../../map/decisions.md#step-07)　·　[L46–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs#L46-L80)　·　[下一处 · 区分失效范围](172-codegen_env.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L46–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs#L46-L80)**　继承环境优先于相同名字的配置值。先剔除上一次的结果和将由当前命令重新生成的控制信息，避免旧的派生值反过来参与本次判定。

**[L82–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs#L82-L114)**　禁用乘加融合、设备调试、交付中间码、架构与设备包筛选等都在这里合并。相同的 Rust 文件在这些设置下可能需要生成不同产物。

**[L120–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs#L120-L139)**　键和值分别附带长度，按有序表写入。消费者可以把整份设备编译配置作为一项依赖，避免每层重新解释命令行。

**[L248–290](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs#L248-L290)**　标准构建沿用转发命令的基础设置，再区分自己的协议版本和自动探测到的架构。没有显式指定目标也可能因换机器而得到不同结果。

</details>
