# 一个 Tile 内核怎样调用 Rust 标量函数

先算一个能检验设计的数。让 `lanes64[i] = i`，把这 64 个值交给 `warp_sum_any<64>`。如果每个线程独自处理一个数，输出会像输入。如果 64 个数合起来求和，每项会是 2016。示例要求前 32 项全是 **496**，后 32 项全是 **1520**。分组方式藏在哪里？

从 [Tile 调用点](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L28-L57) 看，同一个 `call_exports` 先后写了两个长度的 ReLU 和一次求和。主机只 [启动一次、同步并逐项验算](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L86-L139)。另一头的 [Rust 函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L45-L84) 都只接收一个 `f32`，看不到 64、128、256，甚至不用泛型。要解释这段代码，得追踪三件分别在不同地方确定的事。

| 问题 | 最早从哪里得知 | 谁据此做事 |
| --- | --- | --- |
| 一次调用接收什么，写回什么 | Rust 类型和导出属性 | 宏生成包装函数和描述，打包器核对设备符号 |
| 一整块值如何分给参与者 | 同步范围、每次覆盖元素数及调用点的 N | 实现描述给出映射，Tile 编译器据此安排调用 |
| 最后要链接哪段设备代码 | 编译器选中的符号和目标架构 | 主机上的 provider 生成或交出 LTOIR |

## 先分清两种互操作

[cutile_inter_kernel](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cutile_inter_kernel/src/main.rs#L109-L159) 演示另一条路。Tile 的 `row_softmax` 之后，主机取回底层 buffer，核对分配标识和设备地址，把它保留给后续 SIMT 阈值内核。两个 kernel 由同一执行上下文的流排序。指针回答“数据在哪里”，流回答“第二次启动何时能用它”，保留 buffer 回答“分配活到何时”。

本章的调用发生在一个 Tile 内核内部。把 64 个值的首地址给 `warp_sum_any` 并不能告诉编译器哪些线程必须一起执行 shuffle。提交 `95717462e` 引入静态 Tile 库，`9d0c9bfbc` 再加入按请求提供实现的方式。**从这些代码可以推断**，两步演进把可复用的单位从一次完整的 GPU 工作推进到内核中的一段计算。代价是调用双方要额外约定值的分布和设备函数 ABI。源码没有给出这两条路线的速度对比。

## 一份签名怎样产生三个名字和一个输出槽

以 `relu_any` 为例。调用者用公开声明名 `relu_any`，Rust 导出默认生成基础实现名 `relu_any_impl`，选中一次具体调用后可能请求 `relu_any_impl__N128`。名字各自出现的阶段不同。对照 `scale` 更明显，作者把公开名写成 `scale_in_place`，同时显式指定实现符号 `scale_in_place_impl`。只在仓库里搜索与 Rust 函数同名的设备符号很容易漏掉它。

[宏解析参数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L263-L335) 时分别记录元素类型、读写方向、是否按值、每次覆盖几个元素。随后 [追加输出并生成包装](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L547-L687)。下面是 `relu_any` 的等价示意，省去属性和命名细节。

```rust
unsafe extern "C" fn relu_any_impl(x: f32, dst: *mut f32) {
    unsafe { *dst = relu_any(x) }
}
```

这样一来，[C++ 声明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L31-L40) 里同时出现返回值和第二个带 `experimental_inout` 的操作数就说得通了。Tile 将可写参数对应的更新值当结果，底层包装通过尾部指针交回它。示例先清零输出，再从输出视图装入一个 tile 占据该槽。ReLU 本身只读 x。对比 `scale`，它要先读再更新可变引用，旧值实际参与乘法。

[描述校验](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L605) 要求至少一个写槽，多个写槽在参数序列里连续，但不要求都排在末尾。`scale(&mut x, factor)` 的第一项可写就合法。若改为“可写、只读、可写”，两个写槽中间隔着输入，验证就会失败。另一个容易漏看的限制是所有参数每次覆盖的元素数必须一致，按值参数只能读且一次覆盖一个元素。由此可以直接判断，当前模型不能把单个按值系数和每次处理四项的数组引用随意混用。

## 把 64 个数分成两组的代码在哪里

[warp_sum](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L61-L84) 依次用 16、8、4、2、1 对 lane 编号做异或配对，交换当前部分和再相加。五步后，组中每个 lane 都有同一组 32 个值的和。`warp_sum_any` 复用该函数，同时自己声明 `sync = "warp"`。如果只读函数体，很容易忽略后一个属性对调用方的作用。

[describe::build](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L99-L172) 构造两份视图。声明以整块长度 N 描述每个输入和输出。实现以局部片段描述每次调用读写的部分，并给出局部元素如何对应整块值的映射。把每个参与者一次处理的元素数记为 F，[映射的构造](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L498-L541) 可以手算。

| 情况 | 三个轴的大小 | 三个轴的步长 |
| --- | --- | --- |
| 单元素独立计算 | (N, 1, 1) | (1, 0, 0) |
| 单元素 warp 协作 | (N / 32, 32, 1) | (32, 1, 0) |
| 每人 F 项的 warp 协作 | (N / (32F), 32, F) | (32F, F, 1) |

第三行给出整块下标 `组号 × 32F + lane × F + 局部下标`。令 F 为 1，N 为 64，第二组的 lane 3 取得第 35 项，交换伙伴都在 32 到 63 之间。于是第一组为 `(0 + 31) × 16 = 496`，第二组多出 `32 × 32 = 1024`。这里描述的是逻辑分组，不能据此断言 GPU 只调度两个物理 warp。

换成 N 为 48 会怎样？[固定形状的分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L212) 能立刻发现它无法整分为 warp。[参数化路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L81-L91) 先用 `64 × F` 构造探针做校验，再把真正的 N 作为符号保留下来。这个探针只说明该例可行。[请求名查找](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L128-L164) 也只识别所属实现。到这里仍不能声称任意 N 均合法，或承诺不合法的调用一定由某个特定回调拒绝。

## 导出为何会留下几份文件

[收集器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1080-L1202) 从元数据函数的 MIR 读取常量，去除重复定义，检查声明名与实现名冲突。另外还要把 [设备包装器作为根保留](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1329-L1374)。外部调用者在另一个项目中，单看本地 kernel 能到达哪些函数，会漏掉专供别处使用的实现。

打包器读取 `.tileexports.json`，再 [对照 LLVM 定义](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L666-L751) 检查可见性、空返回、参数数量和类型。若漏了尾部指针，参数数目能暴露错误。若把指针目标类型写错，IR 只剩 `ptr` 时这一步就分辨不出。随后 [写出两种签名](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L362-L391)，其中接口能返回 tile，实现侧的片段签名没有直接返回值。

[打包命令](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L794-L830) 让两条路径的差异一目了然。

- 静态库交给 tileiras 的是接口、实现描述和现成 LTOIR。[筛选步骤](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L420-L473) 留下固定形状的导出。[固定版调用者](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L27-L54) 可据此调用长度为 128 的三个函数。
- 加 `--provider` 时，打包输入是接口与主机共享库。[生成的 cdylib](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L57-L112) 嵌入描述、NVVM 文本、字节码版本及浮点融合设置。参数化版本保留到编译调用方时再决定具体符号。当前 [构建路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L171-L213) 查找 Linux 的 `.so`，这里没有 Windows 实机运行证据。

还有一个与算术毫无关系的失败点。提交 `1e2b536bc` 修正了 [fragment 类型编码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L342-L357)。13.5 需要完整秩的符号形状元组，13.6 起只为动态维编码。同一份静态片段也可能在读取字节码时出现秩不符。遇到这类错误，应先对照目标格式版本，再检查函数的索引计算。

## 从发现到实例化，谁做选择

[调用者的编译说明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L6-L17) 显式把 `.tilelib` 传给 tileiras。下列工作发生在编译调用者时。GPU 执行每个元素时无须加载 Rust 主机插件。

1. **接入。** [sys 构建脚本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L36-L75) 默认复制仓库中的绑定，显式指定头文件位置后才重新生成并校验版本与摘要。[入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L67-L151) 再核对实际 ABI 版本，交出实例和回调表。这两项检查分别约束构建输入和装载双方。
2. **发现。** [provide_impls](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L202-L301) 按声明名找到描述，去重后只返回相关实现的字节码目录。全不认识时也能成功返回空目录。此时还没为 N 为 128 和 256 的两个调用生成最终代码。
3. **评分。** [filter_and_rank](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L308-L364) 给每个候选相同的零分。编译器将已经选定的调用交给下一步。仅凭接口存在排名功能，推不出这里做过自动调优。
4. **实例化。** [instantiate_calls](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L491-L623) 识别请求符号并收集架构。一次请求中出现多个不同目标会失败。现成 LTOIR 只能提供已有名字。NVVM 文本路径则用 [with_wrappers](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L44-L94) 为不同名字生成转发函数，再调 libNVVM，交回一个模块和逐调用的符号映射。

因此，两个 ReLU 实例拥有不同符号，仍可以转发到同一标量实现。能确定发生了按名字生成包装，不能从后缀推断函数体已经按 N 展开或性能更快。另一个成本在主机端，[模块持有者](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L45-L143) 要让字节、符号字符串和映射数组在 C 调用返回后依旧有效，再由配套释放函数回收。这些指针的存活范围与第一节跨 kernel 的设备分配分别管理。

在 [sys 的两项测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs#L28-L52) 中再找一个名字 `tileir_create_linkage_provider`。它是装载器在共享库中寻找的主机入口，与本章最初三个设备调用相关的名字用途不同。测试还把当前预发布 ABI 固定在 0.0.1。若连入口都找不到，调整 N 或试图改写 shuffle 不会使装载成功。

## 如何判断验证覆盖了哪一层

有两组反例可以直接沿调用栈核对。[名字匹配测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L234-L253) 接受 `relu_impl__N128_1`，却拒绝 `relu_implementation`。两者都以 `relu_impl` 开头，只有前者符合后缀边界。[混合架构测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L986-L1017) 刻意让同一符号在一个批次里分别请求 `sm_120a` 与 `sm_100a`，从回调表发起调用，断言错误消息包含两个架构，再回收错误和实例。由此能分辨名字查找通过、实例化失败的情况。

阅读 [Rust 的 run](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L138-L199) 会发现它生成模拟调用者，再用 nvJitLink 合并两份 LTOIR。它适合隔离包装与传参错误。要检查 provider 的发现、实例化和分组结果，应看开头那份参数化 C++ 调用者及其三组断言。

cuTile Rust 也有接收端。[外部声明解析](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L139-L194) 要求显式 `unsafe`，[调用降级](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L483-L525) 为隐式输出补入零值 tile，并通过令牌表达副作用顺序。接着 [选择是否链接](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L350)，[把预览选项和库路径交给 tileiras](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L820-L829)。仓库里的 [Rust 静态库用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L41-L84) 测的是另一份 `add_one`。按 [示例自己的说明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L142-L156)，这些证据尚不足以把本章的 Oxide 参数化库与 Rust 调用端写成已联调通过。本章依据提交与源码进行静态推演，未执行构建或 GPU 测试。

---

[对照本章的 80 条源码批注](../annotations/interop.md) · [全部章节](README.md)
