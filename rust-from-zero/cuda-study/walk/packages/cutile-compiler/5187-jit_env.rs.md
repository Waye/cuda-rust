# cutile-compiler · 打开完整调试同时再写优化级别 0，为什么也报错？

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/jit_env.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_env.rs) · 选读 54 / 260 行 · 3 段 · 全文件 15 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

环境变量是一组同时生效的输入，没有调用顺序可解释冲突。这里要求完整调试独占优化级别。

[地图 13 · 工作线程束](../../../map/decisions.md#step-13)　·　[L29–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_env.rs#L29-L62)　·　[下一处 · 确定属性位置](5175-optimization_hints.rs.md)

## 选读依据

**[L29–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_env.rs#L29-L62)**　调试、优化和检查选项按各自的离散列表解析。没有设置时保留代码里的值，未知文本应及早暴露。

**[L63–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_env.rs#L63-L69)**　完整调试和任意显式优化级别同时出现都会失败，连 0 也算显式设置。这与代码里后一次设置覆盖前一次的规则不同。

**[L71–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_env.rs#L71-L83)**　克隆调用者的配置，再按调试、优化、检查顺序应用给出的值。原始对象未被改写，复用对象并不代表两次编译环境相同。
