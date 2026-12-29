# cutile-compiler · 合并检查，保留出错位置

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/compiler/launch_checks.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs) · 186 行 · 7 段 · 8 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同一条件可能保护一个 helper 被内联后的多处访问。运行前只需比较一次，但诊断必须能指出每个调用位置。这里把原语义和报告成本分开处理。

## 按源码顺序

**[L1–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L1-L38)**　LaunchChecks 是带来源的列表，CheckWithOrigins 保存原始 LaunchCheck 与不同来源链。CheckFrame 仅留下文件、坐标和可选函数名，减轻跨层依赖。

**[L39–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L39-L63)**　`insert` 按 predicate 相等线性找记录，第一次的 cause 留下。递归收集新来源，空链与完全相同的链都不追加。谓词和来源链有两级去重。

**[L64–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L64-L77)**　`to_host_checks` 克隆原始结构，再把来源附到字符串，不修改已存储对象。调用两次不会在第二次重复追加。主机接口可以不依赖 Tile IR 调试类型。

**[L78–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L78-L108)**　`collect` 遇 CallSite 先存被调者再存调用者，普通文件位置不补函数名，带子程序范围的调试位置可补名。Unknown 直接略过。

**[L109–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L109-L127)**　Display 把第一层写为 at，向外依次 inlined at，列数拓宽后加一显示，尽可能保留函数名。

**[L128–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L128-L171)**　check 和 location 造公开接口样本。三个调用位置 20、20、30 只产生一次比较和两段来源，再次导出完全相同。

**[L172–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L172-L186)**　两个参数有各自的非零检查。后到的同谓词只补位置，保留第一份原因。原始没有位置信息也仍能报错。

## 直接查定义

[`LaunchChecks::insert` L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L40-L62) · [`LaunchChecks::to_host_checks` L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L64-L75) · [`CheckOrigin::collect` L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L79-L106) · [`fmt::Display for CheckOrigin::fmt` L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L110-L125) · [`tests::check` L133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L133-L140) · [`tests::location` L142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L142-L148) · [`tests::deduplication_retains_distinct_callers_and_export_is_repeatable` L151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L151-L170) · [`tests::unknown_origins_preserve_causes_and_distinct_predicates` L173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L173-L185)
