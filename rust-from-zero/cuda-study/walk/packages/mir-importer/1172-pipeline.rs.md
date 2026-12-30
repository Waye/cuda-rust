# mir-importer · 实例、边表和名字如何一起交给编译器

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/pipeline.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs) · 选读 169 / 2,033 行 · 5 段 · 全文件 34 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

`run_pipeline` 在取函数体之外，还接收收集器为这个具体实例留下的边表。整批函数共用一个模块，导入每个函数后先验证，再统一交给代码生成器。

[地图 01 · 分支选择](../../../map/compiler.md#step-01)　·　[L67–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L67-L105)　·　[下一处 · 核对身份](1199-facts.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L67–105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L67-L105)**　`CollectedFunction` 把泛型替换后的 `Instance`、原块数、逐块后继以及导出名放在一起。`is_kernel` 决定是否计入可启动入口。内联请求和语句调试信息随实例传入，防止转换成公共 MIR 时丢失。

**[L542–567](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L542-L567)**　每次进入流水线都替换线程本地的语言项与待发射实例集合。集合按 `mangled_name` 收集，模块合法化之后的拼写另有用途。原因见 [本轮函数身份](1199-facts.rs.md)。

**[L586–635](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L586-L635)**　目标下限在循环外判断一次。每个实例有各自的函数体，取不到时返回带导出名的 `NoBody`。有函数体时先缩减目标相关分支，再把边表与原块数一起送入 `translate_body`。

**[L641–666](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L641-L666)**　用 `--show-mir-dialect` 可以看到验证之前的 IR，即使验证随后失败。仅内核会加入期望入口清单，普通辅助函数也会挂到模块。

**[L677–704](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L677-L704)**　请求把外部声明、调试、输出和后端选择交给 `compile_translated_module`。原生设备路径传 `None`，CUTLASS 路径才附加 MLIR 配置。此处就是切换到共享代码生成器的位置。

</details>
