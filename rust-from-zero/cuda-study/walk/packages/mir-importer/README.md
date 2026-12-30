# mir-importer · 为什么先制造内存操作再消除

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs) · 118 行 · 8 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

导入器先让各分支向同一个局部槽写值。后续 `mem2reg` 再处理汇合点，避免翻译 MIR 时同时构造 SSA。　[L18–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L18-L36)

**接着读**　[降低](../mir-lower/README.md) → [重建实参](../mir-lower/1442-lowering.rs.md) → [导出](../llvm-export/README.md)

## 优化专题

[04 · 识别真实定义](../../../map/optimization.md#step-04)　[还原定义](1183-identity.rs.md) → [改别名](1184-definition_tests.rs.md) → [查注册表](1189-registry.rs.md) → [决定分派](1179-dispatch.rs.md) → [解出对齐](1196-static_config.rs.md) → [建立视图](1180-emit.rs.md)

[07 · 异步累加器](../../../map/optimization.md#step-07)　[导入指针](1319-wgmma.rs.md)

[08 · 合并原子加](../../../map/optimization.md#step-08)　[恢复操作](1227-atomic.rs.md)

[13 · 常驻调度](../../../map/optimization.md#step-13)　[保留形状](1191-mod.rs.md) → [拆开状态](1190-emit.rs.md)

[14 · 注意力布局](../../../map/optimization.md#step-14)　[还原计划](1193-sm100_attention.rs.md)

[16 · 枚举判别值](../../../map/optimization.md#step-16)　[辨三种值](1321-types.rs.md) → [读常量](1208-const_enum.rs.md)

[17 · 保留断言](../../../map/optimization.md#step-17)　[传递诊断](1230-debug.rs.md)

<details>
<summary>文件与研读范围（14 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [translator/cute/identity.rs](1183-identity.rs.md) | 选读 68 / 589 行 | 3 | 19 |
| [translator/cute/identity/definition_tests.rs](1184-definition_tests.rs.md) | 选读 61 / 164 行 | 2 | 1 |
| [translator/cute/registry.rs](1189-registry.rs.md) | 选读 48 / 876 行 | 3 | 4 |
| [translator/cute/dispatch.rs](1179-dispatch.rs.md) | 选读 104 / 851 行 | 3 | 2 |
| [translator/cute/static_config.rs](1196-static_config.rs.md) | 选读 56 / 818 行 | 2 | 27 |
| [translator/cute/emit.rs](1180-emit.rs.md) | 选读 133 / 2,308 行 | 4 | 36 |
| [translator/terminator/intrinsics/wgmma.rs](1319-wgmma.rs.md) | 选读 82 / 483 行 | 3 | 10 |
| [translator/terminator/intrinsics/atomic.rs](1227-atomic.rs.md) | 选读 80 / 2,058 行 | 3 | 42 |
| [translator/cute/scheduler/mod.rs](1191-mod.rs.md) | 选读 40 / 133 行 | 3 | 10 |
| [translator/cute/scheduler/emit.rs](1190-emit.rs.md) | 选读 85 / 556 行 | 3 | 13 |
| [translator/cute/sm100_attention.rs](1193-sm100_attention.rs.md) | 选读 84 / 246 行 | 4 | 7 |
| [translator/types.rs](1321-types.rs.md) | 选读 114 / 1,466 行 | 4 | 13 |
| [translator/rvalue/const_enum.rs](1208-const_enum.rs.md) | 选读 57 / 651 行 | 3 | 15 |
| [translator/terminator/intrinsics/debug.rs](1230-debug.rs.md) | 选读 91 / 230 行 | 3 | 2 |

</details>

## 决策实验

[06 · 局部数组代价](../../../map/decisions.md#step-06)　[识别多返回值](1225-helpers.rs.md)

[08 · 乘加舍入](../../../map/decisions.md#step-08)　[恢复显式运算](1232-float_math.rs.md)

[10 · 共享内存](../../../map/decisions.md#step-10)　[区分数据和尺度](1195-mod.rs.md)

[16 · 点积导出](../../../map/decisions.md#step-16)　[识别尺度格式](1177-mod.rs.md) → [还原视图操作](1176-emit.rs.md)

[17 · 指针重定位](../../../map/decisions.md#step-17)　[检查字段来源](1206-const_alloc.rs.md) → [拆出符号记录](1221-statics.rs.md) → [登记依赖目标](1220-static_global.rs.md) → [核定去重条件](1218-promoted.rs.md)

<details>
<summary>文件与研读范围（9 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [translator/terminator/helpers.rs](1225-helpers.rs.md) | 选读 34 / 1,121 行 | 2 | 22 |
| [translator/terminator/intrinsics/float_math.rs](1232-float_math.rs.md) | 选读 118 / 952 行 | 4 | 19 |
| [translator/cute/smem_mma/mod.rs](1195-mod.rs.md) | 选读 71 / 278 行 | 4 | 20 |
| [translator/cute/block_scaled/mod.rs](1177-mod.rs.md) | 选读 74 / 352 行 | 3 | 10 |
| [translator/cute/block_scaled/emit.rs](1176-emit.rs.md) | 选读 72 / 484 行 | 3 | 11 |
| [translator/rvalue/const_alloc.rs](1206-const_alloc.rs.md) | 选读 129 / 2,292 行 | 4 | 40 |
| [translator/rvalue/statics.rs](1221-statics.rs.md) | 选读 193 / 753 行 | 5 | 21 |
| [translator/rvalue/static_global.rs](1220-static_global.rs.md) | 选读 105 / 634 行 | 4 | 13 |
| [translator/rvalue/promoted.rs](1218-promoted.rs.md) | 选读 67 / 1,721 行 | 2 | 27 |

</details>

## 编译追踪

[01 · 分支选择](../../../map/compiler.md#step-01)　[收下实例](1172-pipeline.rs.md) → [核对身份](1199-facts.rs.md) → [筛选可达块](1175-body.rs.md) → [填充基本块](1174-block.rs.md) → [生成跳转或陷阱](1320-mod.rs.md)

[02 · 切片与别名](../../../map/compiler.md#step-02)　[对齐源参数](1175-body.rs.md) → [查证引用](1199-facts.rs.md)

[04 · 指针偏移](../../../map/compiler.md#step-04)　[普通偏移](1210-expr.rs.md) → [回绕偏移](1315-memory.rs.md)

<details>
<summary>文件与研读范围（7 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [pipeline.rs](1172-pipeline.rs.md) | 选读 169 / 2,033 行 | 5 | 34 |
| [translator/facts.rs](1199-facts.rs.md) | 选读 245 / 1,350 行 | 6 | 35 |
| [translator/body.rs](1175-body.rs.md) | 选读 399 / 4,461 行 | 10 | 64 |
| [translator/block.rs](1174-block.rs.md) | 全文 131 / 131 行 | 6 | 1 |
| [translator/terminator/mod.rs](1320-mod.rs.md) | 选读 196 / 3,727 行 | 6 | 38 |
| [translator/rvalue/expr.rs](1210-expr.rs.md) | 选读 29 / 1,155 行 | 3 | 4 |
| [translator/terminator/intrinsics/memory.rs](1315-memory.rs.md) | 选读 100 / 1,702 行 | 2 | 25 |

</details>

<details>
<summary>逐段核对原文（8 段）</summary>

思考一个 if 的两个分支分别给 x 赋值的例子。直接构造 SSA 需要在汇合点为 x 找到来自每条前驱边的值。先用同一个局部槽记 store，汇合以后读一次 load，可以把这项算法交给现成的 mem2reg。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L1-L17)**　为携带翻译上下文的长参数和复杂类型放宽两项 lint。输入 Rust MIR，输出保留 Rust 语义的 dialect-mir，再交共享后端。

**[L18–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L18-L36)**　图里的重要分界是 translator 的产物仍是 alloca 形式。mem2reg、带提示的展开和到 LLVM 的转换画在 codegen 一侧。编译器部件的命名并不能直接当作实际分工。

**[L37–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L37-L67)**　函数收集在 rustc 插件的 collector，pipeline 接收已收集的实例、外部声明、输出设置和 KnownDefs。忽略示例里的省略变量，关注这个分界能传过哪些信息。

**[L68–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L68-L80)**　`run_pipeline` 统一登记方言并把多个函数体放进一个模块。每个非零大小 MIR 局部先在入口创建一个槽，跨块用 load/store 联系。可提升的槽恢复成 SSA，取地址等特殊用途需要额外条件。

**[L81–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L81-L90)**　列出 rustc_driver、interface、middle、public、bridge、span、target。使用 rustc_public 仍有工具链耦合，把这个包和后续普通 IR 变换区别对待。

**[L91–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L91-L96)**　`DEVICE_RUNTIME_CHECKS_VALUE = false` 由收集和生成共用。若收集认为 switch 走 A，翻译实际生成 B，就可能引用一个压根没收集的函数。

**[L97–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L97-L104)**　translator 仅 crate 内可用。这样可以让 dead_code 真正检查内部实现，并把外部调用收敛到 pipeline，对特殊判定另行挑选导出。

**[L105–118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs#L105-L118)**　重导出后端配置、错误、函数实例、调试全局、外部函数声明、发射边界、提示诊断与 run_pipeline。少数额外入口包括 CuTe hook 识别、KnownDefs、空析构和 panic 识别，方便收集与翻译共享判断。

</details>
