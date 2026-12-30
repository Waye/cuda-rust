# cargo-oxide · 交付物旁边的 identity 文件记录了什么？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs) · 选读 120 / 365 行 · 5 段 · 全文件 16 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

版式中分列实际输出、规范化特性、目标和所选输入。可以追问哪些源码随产物变化，不能用它代替一整份构建环境记录。

[地图 07 · 增量构建](../../../map/decisions.md#step-07)　·　[L31–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs#L31-L57)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L31–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs#L31-L57)**　读依赖文件，补入设备清单与存在的锁文件。相对输入以设备清单目录为起点解析，再相对交付目录保存。两个基准若混用，换一个工作目录就会指错文件。

**[L58–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs#L58-L77)**　无法表达为相对路径、路径含控制分隔符或没有可用输入都会报错。来源按相对路径组织，重复条目归并。

**[L88–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs#L88-L123)**　单独记录文件内容、输入集合、特性和逐项来源。先写临时文件再改名，减少读者直接看到半份正文的机会。这段代码没有证明多个写入者能共享同一个临时名。

**[L126–140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs#L126-L140)**　特性先切分和去空白。空项无效，其他项排序去重。改排列顺序与打开新特性在记录中有不同结果。

**[L197–218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs#L197-L218)**　排除实际的构建输出目录、版本控制目录和特定环境目录，仅保留 Rust 文件、清单和锁文件。即使目录恰好名为 target，只要不是实际输出根，也不能仅凭名字排除。

</details>
