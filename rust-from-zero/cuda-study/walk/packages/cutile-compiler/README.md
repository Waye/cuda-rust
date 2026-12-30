# cutile-compiler · 从模块可见性还原 JIT 的边界

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs) · 38 行 · 5 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

编译器从登记的 DSL 定义生成 Tile IR，再交给工具产生设备代码。排查重复编译时要把特化键与编译环境分开看。　[L21–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs#L21-L25)

**接着读**　[选择特化](5199-specialization.rs.md) → [编译](5153-compile_api.rs.md) → [加载与校验](../cutile/5347-tile_kernel.rs.md)

## 优化专题

[10 · 移动边界检查](../../../map/optimization.md#step-10)　[定策略](5152-check_optimizations.rs.md) → [算范围](5151-bounds.rs.md) → [跟踪下标](5207-value_facts.rs.md) → [选择检查时机](5161-mod.rs.md) → [核对外移](5162-placement.rs.md)

[11 · 嵌套分派](../../../map/optimization.md#step-11)　[定作用域](5192-name_resolution.rs.md) → [查定义](5157-_module.rs.md) → [编号表达式](5193-node_ids.rs.md) → [记录选择](5196-type_inference.rs.md) → [替换再递归](5197-typed_dispatch_lowering.rs.md) → [发射调用](5167-compile_expression.rs.md) → [复用实现](5170-compile_inline.rs.md)

<details>
<summary>文件与研读范围（12 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [check_optimizations.rs](5152-check_optimizations.rs.md) | 选读 80 / 170 行 | 3 | 7 |
| [bounds.rs](5151-bounds.rs.md) | 选读 60 / 728 行 | 3 | 36 |
| [value_facts.rs](5207-value_facts.rs.md) | 选读 90 / 274 行 | 4 | 12 |
| [compiler/checks/mod.rs](5161-mod.rs.md) | 选读 140 / 402 行 | 3 | 3 |
| [compiler/checks/placement.rs](5162-placement.rs.md) | 选读 327 / 655 行 | 8 | 4 |
| [passes/name_resolution.rs](5192-name_resolution.rs.md) | 选读 77 / 2,557 行 | 3 | 97 |
| [compiler/_module.rs](5157-_module.rs.md) | 选读 50 / 1,534 行 | 2 | 67 |
| [passes/node_ids.rs](5193-node_ids.rs.md) | 选读 67 / 428 行 | 3 | 23 |
| [passes/type_inference.rs](5196-type_inference.rs.md) | 选读 128 / 4,714 行 | 4 | 185 |
| [passes/typed_dispatch_lowering.rs](5197-typed_dispatch_lowering.rs.md) | 选读 133 / 182 行 | 4 | 4 |
| [compiler/compile_expression.rs](5167-compile_expression.rs.md) | 选读 94 / 4,530 行 | 3 | 39 |
| [compiler/compile_inline.rs](5170-compile_inline.rs.md) | 选读 78 / 635 行 | 3 | 4 |

</details>

## 决策实验

[03 · 张量与指针](../../../map/decisions.md#step-03)　[展开形参](5188-kernel_entry_generator.rs.md) → [选择加法](5164-compile_binary_op.rs.md) → [分开证据](5181-dump.rs.md)

[13 · 工作线程束](../../../map/decisions.md#step-13)　[覆盖入口提示](5185-hints.rs.md) → [区分临时设置](5187-jit_env.rs.md) → [确定属性位置](5175-optimization_hints.rs.md)

<details>
<summary>文件与研读范围（6 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [kernel_entry_generator.rs](5188-kernel_entry_generator.rs.md) | 选读 107 / 916 行 | 4 | 25 |
| [compiler/compile_binary_op.rs](5164-compile_binary_op.rs.md) | 选读 111 / 699 行 | 4 | 6 |
| [dump.rs](5181-dump.rs.md) | 选读 54 / 255 行 | 3 | 14 |
| [hints.rs](5185-hints.rs.md) | 选读 85 / 537 行 | 4 | 32 |
| [jit_env.rs](5187-jit_env.rs.md) | 选读 54 / 260 行 | 3 | 15 |
| [compiler/optimization_hints.rs](5175-optimization_hints.rs.md) | 选读 67 / 141 行 | 3 | 4 |

</details>

## 编译追踪

[08 · cuTile 缓存](../../../map/compiler.md#step-08)　[生成读取操作](5166-compile_cuda_tile_op.rs.md) → [完成模块](5156-_function.rs.md) → [核对缓存键](5186-jit_cache.rs.md) → [命中与恢复](5180-cuda_tile_runtime_utils.rs.md)

<details>
<summary>文件与研读范围（4 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [compiler/compile_cuda_tile_op.rs](5166-compile_cuda_tile_op.rs.md) | 选读 150 / 4,808 行 | 4 | 46 |
| [compiler/_function.rs](5156-_function.rs.md) | 选读 49 / 1,504 行 | 2 | 42 |
| [jit_cache.rs](5186-jit_cache.rs.md) | 选读 145 / 1,222 行 | 4 | 57 |
| [cuda_tile_runtime_utils.rs](5180-cuda_tile_runtime_utils.rs.md) | 选读 249 / 2,435 行 | 5 | 101 |

</details>

<details>
<summary>逐段核对原文（5 段）</summary>

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs#L1-L10)**　文件定位是 DSL 到 Tile IR 再到 cubin。这里声明模块，不会在导入 crate 时执行整条流水线。

**[L11–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs#L11-L20)**　`ast`、`compile_api`、`compile_control`、错误、foreign 声明、泛型、提示均对外开放。`bounds` 私有。调用者能传入编译请求和描述，内部证明边界的方法可独立替换。

**[L21–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs#L21-L25)**　`jit_cache` 与 `jit_env` 分离，缓存和环境各有排查点。`kernel_entry_generator` 私有，`kernel_naming` 和 `registry` 公开，说明生成内部可以改动，跨包查找的名字需要保持一致。

**[L26–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs#L26-L33)**　syn 工具、tile 库、类型别名、使用路径分类等可复用。`value_facts` 不公开。静态推导出的事实不必变成用户输入 API。

**[L34–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs#L34-L38)**　compiler、dump、passes 与 specialization 可以单独追踪，utils 从 compiler 再导出。排查同一 DSL 生成不同内核时应先检查特化输入，再对比中间表示。

</details>

<details>
<summary>同包文件与测试（6 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cutile-rs/cutile-compiler/src/compile_api.rs](5153-compile_api.rs.md)<br>cutile-compiler · 没有 GPU 时能证明到哪一步 | 333 | 10 | 19 |
| [cutile-rs/cutile-compiler/src/compiler/launch_checks.rs](5173-launch_checks.rs.md)<br>cutile-compiler · 合并检查，保留出错位置 | 186 | 7 | 8 |
| [cutile-rs/cutile-compiler/src/registry.rs](5198-registry.rs.md)<br>运行时怎样找到别的 crate 中的内核模块 | 54 | 5 | 0 |
| [cutile-rs/cutile-compiler/src/specialization.rs](5199-specialization.rs.md)<br>cutile-compiler · 把可能的张量归入有限的特化类别 | 191 | 9 | 9 |
| [cutile-rs/cutile-compiler/src/specialization_tests.rs](5200-specialization_tests.rs.md)<br>cutile-compiler · 怎样验证元数据能代替真实地址 | 322 | 8 | 21 |
| [cutile-rs/cutile-compiler/src/tile_library.rs](5202-tile_library.rs.md)<br>cutile-compiler · 外部库什么时候使旧代码失效 | 563 | 15 | 29 |

</details>
