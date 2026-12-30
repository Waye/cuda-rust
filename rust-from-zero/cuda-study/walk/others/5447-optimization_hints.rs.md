# tests · 如何确认最终送到 IR 的是调用端值？

[逐段目录](../README.md) · [`cutile-rs/cutile/tests/optimization_hints.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/optimization_hints.rs) · 选读 79 / 1,759 行 · 4 段 · 全文件 67 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/optimization_hints.rs) · [决策实验](../../map/decisions.md)

同一定义先用默认选项编译，再显式覆盖。这里查的是可读 IR 里的字段，仍需另一条证据核对实际块尺寸。

[地图 13 · 工作线程束](../../map/decisions.md#step-13)　·　[L157–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/optimization_hints.rs#L157-L175)　·　[下一处 · 查最低版本](5279-bytecode_version.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L157–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/optimization_hints.rs#L157-L175)**　两个极小的填充入口把调度参数和算术分开。第一组同时写明三个字段，第二组单独把工作 warp 设成 1。

**[L1217–1238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/optimization_hints.rs#L1217-L1238)**　以默认调用选项生成 IR，分别断言 4、2、4。分开断言可发现其中一个字段被遗漏，但字符串匹配不验证机器码如何使用它。

**[L1241–1261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/optimization_hints.rs#L1241-L1261)**　同一入口被改为 8、4、8。每字段各有断言，排除只识别声明却没应用编译选项的情况。

**[L1265–1281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/optimization_hints.rs#L1265-L1281)**　对照工作 warp 的两个端点 1 和 32 在对应 IR 中出现。这两次没有覆盖所有版本，不能据此放宽 13.4 的限制。

</details>
