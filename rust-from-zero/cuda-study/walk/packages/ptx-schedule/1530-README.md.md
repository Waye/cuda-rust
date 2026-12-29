# ptx-schedule · 把随机试验拆成可复查阶段

[逐段目录](../../README.md) · [`cuda-oxide/crates/ptx-schedule/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/README.md) · 112 行 · 6 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/README.md#L1-L19)**　目标是暴露不常出现的执行交错。文本分析、变体构造、终端执行各自独立，样例本身负责供给输入。

**[L20–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/README.md#L20-L41)**　十类位置表描述需要观察的边。`ScheduleSite` 留住函数名、字节、谓词和块，便于复查。实现中的回跳还检查 brx。

**[L42–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/README.md#L42-L57)**　README 的概率解释只到第一层，[延迟抽签](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L185-L222) 还可能抽到 0。记录每个 site，没改变设备指令也有报告。

**[L58–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/README.md#L58-L87)**　读文件顺序可以从 lib 到 main，再追 campaign。表里的 Pass 只表示过程判定通过，stdout 一致需要单独打开选项。跳过时看基线是否可用。

**[L88–109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/README.md#L88-L109)**　区分 cargo oxide fuzz-schedule 和独立的单文件 CLI。报告不能占用 PTX 路径，PTX 本身允许原地修改。Unix 额外比对硬链接身份。

**[L110–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/README.md#L110-L112)**　许可证信息。
