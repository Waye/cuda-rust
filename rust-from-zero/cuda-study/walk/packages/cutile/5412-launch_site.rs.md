# cuTile · 用两种变化逼启动点换掉旧结果

[逐段目录](../../README.md) · [`cutile-rs/cutile/tests/gpu/launch_site.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs) · 91 行 · 3 段 · 4 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

两项测试回答两个独立问题。键变了能否选对代码，键没变但全局函数被清掉还能否重新解析。只看输出相同不能回答后一个问题。

## 按源码顺序

**[L1–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L1-L41)**　`scale` 对每个 tile 翻倍，B 是编译期常量。`run` 建立等长输入输出，按 len/tile 指定网格，同步回读。这里只传能整除的正数。

**[L42–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L42-L58)**　`alternating_specializations_through_one_site_stay_correct` 在同一个调用位置依次用 4、8，重复三轮。每次检查 32 个结果，证明切换时的行为满足预期，没有在这里直接测命中次数。

**[L59–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L59-L91)**　`cache_eviction_invalidates_hot_launch_sites` 用 B=16 建键，首次调用后查全局缓存，安全条件是相关执行已同步。显式清空后检查旧键消失，重跑后键重新出现且结果正确。进程级状态要求 [单独测试程序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/launch_site_suite.rs#L6-L19)。
