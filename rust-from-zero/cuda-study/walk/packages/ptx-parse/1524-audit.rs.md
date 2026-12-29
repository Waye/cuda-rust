# ptx-parse · 批量审阅结构覆盖率

[逐段目录](../../README.md) · [`cuda-oxide/crates/ptx-parse/examples/audit.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/examples/audit.rs) · 85 行 · 4 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/examples/audit.rs#L1-L32)**　`main` 按 OS 路径接收文件和目录，排序稳定输出。每份 PTX 先累加字节数，成功时统计 token、语句、作用域和指令。

**[L33–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/examples/audit.rs#L33-L53)**　用 `coverage().is_complete()` 决定是否报告不完整。取前 20 条诊断，按此前的换行字节算行号，首行截 120 个字符，避免切坏多字节文本。

**[L54–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/examples/audit.rs#L54-L75)**　严重词法错误按文件计失败，仍会处理后续输入，最后按失败数退出。文件系统读取发生错误则通过问号提前退出。

**[L76–85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/examples/audit.rs#L76-L85)**　`collect` 递归遍历目录，扩展名精确匹配小写 ptx。没有去重与符号链接环检测，跑自选目录要考虑重复项。
