# mir-importer · 找不到专门处理器时能否继续？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs) · 选读 104 / 851 行 · 3 段 · 全文件 2 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

返回空值意味着普通导入器可以继续。返回带错误的结果说明 CuTe 已接管该调用，不能再次尝试普通翻译。

[地图 04 · 识别真实定义](../../../map/optimization.md#step-04)　·　[L34–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs#L34-L71)　·　[下一处 · 解出对齐](1196-static_config.rs.md)

## 选读依据

**[L34–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs#L34-L71)**　先将实际泛型和注册表都展开成 Type、Const、Lifetime 的有序序列。签名一旦改动会同时打印期望和实际顺序。

**[L94–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs#L94-L135)**　从常量函数项开始。外包调用返回空值，获准的源码模块可尝试各类方法识别。未知的 CuTe 项直接报错。注册项的参数种类不匹配也立即停止。

**[L814–837](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs#L814-L837)**　两个方向各自选择发射器。两个函数的泛型形状一致，进入不同分支后才按各自的运行时参数和视图方向解释。
