# 三条设备编程路径

[总览](README.md) · [查看大图](system.svg) · [怎样从一次写入反推架构](../atlas/architecture.md) · [15 周计划](../../roadmap/README.md) · [第 9 周追 S2–S5](../../roadmap/README.md#week-09)

![SIMT、CuTe 与 cuTile 的编译和装载阶段](system.svg)

读图时先固定要解决的问题。SIMT 让程序员说明每个线程做什么。CuTe 预览继续描述哪些线程以何种布局共同搬运与计算。cuTile 让程序员描述张量分区，拿到实际形状后再为这个条件选择特化。下表按职责对照，阶段的实际发生时刻可能不同，命中缓存也可能跳过部分工作。

## SIMT 线程

<a id="s1"></a>

### S1　线程与受限写入

**cuda-device · cuda-macros**　一维 vecadd 把逻辑项交给单个线程。作用域化的 ThreadIndex 限制取得可写引用的方式，主机仍须满足网格覆盖和长度条件。

决策实验　[09 访存顺序](decisions.md#step-09) · [10 共享内存](decisions.md#step-10)

查源码　[kernels::vecadd · main.rs L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L41-L47) · [__internal::index_1d · thread.rs L648](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L648-L658) · [DisjointSlice<'a, T, IndexSpace>::get_mut · disjoint.rs L487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500)

关联决策　[让宏注入线程作用域](C.md#c11) · [把独占引用推迟到取值时](C.md#c13) · [每次再验证输入关系](C.md#c33)

回到主包　[cuda-device](../walk/packages/cuda-device/Cargo.md) · [cuda-macros](../walk/packages/cuda-macros/Cargo.md)

<a id="s2"></a>

### S2　收集并翻译 Rust MIR

**rustc_codegen_cuda · mir-importer**　过程宏标识入口，rustc 后端收集实例化后可达的设备函数。宏产生的主机接口与设备实现共用签名，代码生成在此分流。

编译追踪　[01 分支选择](compiler.md#step-01) · [03 消除局部槽](compiler.md#step-03) · [06 泛型入口](compiler.md#step-06)

优化专题　[16 枚举判别值](optimization.md#step-16) · [17 保留断言](optimization.md#step-17)

决策实验　[01 线程块形状](decisions.md#step-01) · [04 字段与填充](decisions.md#step-04) · [07 增量构建](decisions.md#step-07) · [16 点积导出](decisions.md#step-16) · [17 指针重定位](decisions.md#step-17) · [19 异步补零](decisions.md#step-19)

查源码　[CodegenBackend for CudaCodegenBackend::codegen_crate · lib.rs L629](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L629-L963) · [collect_device_functions · collector.rs L1224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1448) · [run_pipeline · pipeline.rs L552](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L552-L750)

关联决策　[让宿主与设备共用前端](D.md#d11) · [从符号建立可达根](D.md#d12) · [跨过 rustc 依赖边界](D.md#d15)

回到主包　[rustc_codegen_cuda](../walk/packages/rustc_codegen_cuda/Cargo.md) · [mir-importer](../walk/packages/mir-importer/Cargo.md) · [dialect-mir](../walk/packages/dialect-mir/Cargo.md)

<a id="s3"></a>

### S3　有类型的 MIR 降到 LLVM

**mir-transforms · mir-lower**　在元素类型、指针来源和地址空间仍可见时先检查语义。提升符合条件的槽，降低成 LLVM 等操作，特殊硬件指令另由专门的方言描述。

编译追踪　[02 切片与别名](compiler.md#step-02) · [04 指针偏移](compiler.md#step-04)

优化专题　[06 循环展开](optimization.md#step-06) · [07 异步累加器](optimization.md#step-07) · [08 合并原子加](optimization.md#step-08) · [16 枚举判别值](optimization.md#step-16) · [17 保留断言](optimization.md#step-17) · [18 跨模块链接](optimization.md#step-18)

决策实验　[01 线程块形状](decisions.md#step-01) · [04 字段与填充](decisions.md#step-04) · [05 共享指针宽度](decisions.md#step-05) · [06 局部数组代价](decisions.md#step-06) · [08 乘加舍入](decisions.md#step-08) · [16 点积导出](decisions.md#step-16) · [17 指针重定位](decisions.md#step-17) · [19 异步补零](decisions.md#step-19) · [20 片段顺序](decisions.md#step-20)

查源码　[prepare_mir_module · prep.rs L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L298) · [lower_mir_to_llvm_with_options · lib.rs L386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457) · [export_module_with_externs_impl · module.rs L570](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L570-L752)

关联决策　[逐个认定可提升操作](D.md#d23) · [禁止凭空造强引用](D.md#d33) · [跨函数传播后再导出](D.md#d35)

回到主包　[mir-transforms](../walk/packages/mir-transforms/Cargo.md) · [mir-lower](../walk/packages/mir-lower/Cargo.md) · [dialect-nvvm](../walk/packages/dialect-nvvm/Cargo.md) · [llvm-export](../walk/packages/llvm-export/Cargo.md)

<a id="s4"></a>

### S4　按目标产生设备载荷

**PTX / cubin / NVVM IR / LTOIR**　设备产物可以停在多个阶段。是否仍有外部引用、工具支持哪种 IR、希望把工作留到什么时候，都会影响下一步的选择。

编译追踪　[05 后端选择](compiler.md#step-05)

优化专题　[07 异步累加器](optimization.md#step-07) · [08 合并原子加](optimization.md#step-08) · [09 目标架构交集](optimization.md#step-09) · [18 跨模块链接](optimization.md#step-18)

决策实验　[05 共享指针宽度](decisions.md#step-05) · [06 局部数组代价](decisions.md#step-06) · [07 增量构建](decisions.md#step-07) · [08 乘加舍入](decisions.md#step-08) · [09 访存顺序](decisions.md#step-09) · [17 指针重定位](decisions.md#step-17) · [19 异步补零](decisions.md#step-19)

查源码　[compile_translated_module · pipeline.rs L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L249-L816) · [materialize_artifact_for_embedding · lib.rs L1213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1213-L1264) · [validate_collection · materialize.rs L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L176-L191) · [build_artifact_blob · lib.rs L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L531)

关联决策　[联合检查架构和 PTX](G.md#g14) · [留下尚待解析的引用](G.md#g21) · [用普通对象携带设备包](G.md#g22)

回到主包　[cuda-oxide-codegen](../walk/packages/cuda-oxide-codegen/Cargo.md) · [cuda-artifact-finalizer](../walk/packages/cuda-artifact-finalizer/Cargo.md) · [cuda-target-spec](../walk/packages/cuda-target-spec/Cargo.md) · [oxide-artifacts](../walk/packages/oxide-artifacts/Cargo.md)

<a id="s5"></a>

### S5　装载模块并封送参数

**cuda-host · 指针与长度**　从映像取得嵌入包，按格式决定直接交给驱动还是继续处理。启动方法再按具体签名组装参数。模块定位正确仍须单独保证参数布局正确。

编译追踪　[07 主机传参](compiler.md#step-07)

优化专题　[18 跨模块链接](optimization.md#step-18)

决策实验　[01 线程块形状](decisions.md#step-01) · [13 工作线程束](decisions.md#step-13) · [21 预填充时序](decisions.md#step-21)

查源码　[load_bundle · embedded.rs L600](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L666) · [push_kernel_device_slice · launch.rs L301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L301-L308) · [cuda_module_launch_call · launchers.rs L1464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1464-L1639)

关联决策　[先定位包再分派格式](G.md#g23) · [每片传地址和元素数](C.md#c22) · [先记槽号，提交前再取地址](C.md#c24)

回到主包　[cuda-host](../walk/packages/cuda-host/Cargo.md) · [oxide-artifacts](../walk/packages/oxide-artifacts/Cargo.md)

## CuTe 预览

<a id="u1"></a>

### U1　布局、线程和值

**cute-layout · cute-rs**　把坐标到地址、线程到元素、操作数到硬件角色分别编码。布局组合本身不搬运数据，访问的宽度、同步和实际参与是下一步要查的条件。

优化专题　[13 常驻调度](optimization.md#step-13) · [14 注意力布局](optimization.md#step-14) · [15 在线 softmax](optimization.md#step-15)

决策实验　[10 共享内存](decisions.md#step-10) · [15 量化尺度](decisions.md#step-15) · [20 片段顺序](decisions.md#step-20) · [21 预填充时序](decisions.md#step-21)

查源码　[crd2idx · layout.rs L47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77) · [make_layout_tv · thread_value.rs L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L70-L79) · [TiledCopy<Atom, ThreadLayout, ValueLayout, TileLayout>::new · tiled.rs L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L171-L175)

关联决策　[形状解码，步长寻址](F.md#f11) · [构造线程和值的布局](F.md#f21) · [把计划写进类型](F.md#f24)

回到主包　[cute-layout](../walk/packages/cute-layout/Cargo.md) · [cute-rs](../walk/packages/cute-rs/Cargo.md) · [cutlass-primitives](../walk/packages/cutlass-primitives/Cargo.md)

<a id="u2"></a>

### U2　识别 CuTe 调用身份

**Oxide · mir-importer**　共享 Oxide 的 Rust 入口与收集框架。导入器查看真实定义路径，区分注册操作、允许展开的源码抽象与不能识别的定义。

优化专题　[04 识别真实定义](optimization.md#step-04)

决策实验　[11 缓存发布](decisions.md#step-11) · [14 图重放](decisions.md#step-14) · [15 量化尺度](decisions.md#step-15) · [16 点积导出](decisions.md#step-16) · [18 专家分组](decisions.md#step-18) · [19 异步补零](decisions.md#step-19) · [20 片段顺序](decisions.md#step-20) · [21 预填充时序](decisions.md#step-21)

查源码　[canonical_def_path · identity.rs L136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L136-L144) · [classify_cute_call · identity.rs L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L150-L161) · [try_translate_cute_call · dispatch.rs L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs#L81-L851)

关联决策　[只遍历可达的设备分支](D.md#d14) · [跨操作核对来源和顺序](F.md#f35)

回到主包　[rustc_codegen_cuda](../walk/packages/rustc_codegen_cuda/Cargo.md) · [mir-importer](../walk/packages/mir-importer/Cargo.md) · [cute-rs](../walk/packages/cute-rs/Cargo.md)

<a id="u3"></a>

### U3　验证布局和协作顺序

**dialect-cute · MLIR 导出**　除了逐条验类型，还把管线、TMA、MMA 的角色和来源连起来检查。导出时选择支持的目标配置，将操作翻译到 CUTLASS 接受的表示。

优化专题　[01 两圈屏障](optimization.md#step-01) · [02 缩放值配对](optimization.md#step-02) · [03 张量内存寿命](optimization.md#step-03) · [13 常驻调度](optimization.md#step-13) · [14 注意力布局](optimization.md#step-14) · [15 在线 softmax](optimization.md#step-15)

决策实验　[01 线程块形状](decisions.md#step-01) · [10 共享内存](decisions.md#step-10) · [12 注意力合并](decisions.md#step-12) · [21 预填充时序](decisions.md#step-21)

查源码　[verify_cute_semantics · mod.rs L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mod.rs#L324-L344) · [verify_pipeline_story · pipeline.rs L315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L315-L623) · [MlirConsumerProfile for CutlassFullCuteMlir22::translate_module · profile.rs L193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L193-L204) · [emit_mxf4_mma · sm120.rs L1098](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm120.rs#L1098-L1206)

关联决策　[先等空槽再承诺字节](F.md#f32) · [等数据就绪再执行 MMA](F.md#f33) · [跨操作核对来源和顺序](F.md#f35)

回到主包　[dialect-cute](../walk/packages/dialect-cute/Cargo.md) · [cuda-oxide-mlir-export](../walk/packages/cuda-oxide-mlir-export/Cargo.md)

<a id="u4"></a>

### U4　CUTLASS 编译与提取

**目标 MLIR → 对象 → cubin**　这个预览后端先检查请求选项能否兑现，用固定版本编译器生成主机目标文件，从中提取 CUDA 镜像并核实预期入口。Windows 机器上的静态研读没有替代这一步的端到端执行。

优化专题　[05 按值传描述符](optimization.md#step-05) · [14 注意力布局](optimization.md#step-14) · [15 在线 softmax](optimization.md#step-15) · [17 保留断言](optimization.md#step-17)

决策实验　[08 乘加舍入](decisions.md#step-08) · [16 点积导出](decisions.md#step-16) · [20 片段顺序](decisions.md#step-20) · [21 预填充时序](decisions.md#step-21)

查源码　[validate_cutlass_compile_policy · pipeline.rs L845](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L845-L873) · [render_live_cutlass_mlir · pipeline.rs L1038](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1038-L1086) · [compile_to_cubin · cutlass_backend.rs L163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L163-L232) · [official_spec_for · cutlass_toolchain.rs L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L89-L98)

关联决策　[分别查镜像结构和入口](G.md#g25) · [隔离 Windows 输出路径](H.md#h34)

回到主包　[cuda-oxide-codegen](../walk/packages/cuda-oxide-codegen/Cargo.md) · [cuda-oxide-mlir-export](../walk/packages/cuda-oxide-mlir-export/Cargo.md) · [cargo-oxide](../walk/packages/cargo-oxide/Cargo.md)

<a id="u5"></a>

### U5　核对镜像的参数 ABI

**cubin · 偏移、位宽、地址空间**　后端比较 CUDA 镜像与约定的槽位。发布的 cubin 再沿宿主的设备产物路径装载。运行时还要验证实际参与者、共享内存和对齐。

优化专题　[05 按值传描述符](optimization.md#step-05)

查源码　[validate_kernel_parameter_abi · cutlass_backend.rs L779](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L779-L927) · [load_bundle · embedded.rs L600](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L666) · [kernels::blockscale_gemm · main.rs L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L186-L386)

关联决策　[先定位包再分派格式](G.md#g23) · [按实际字节验证复制单元](F.md#f23) · [最后一次读完才能释放](F.md#f34)

回到主包　[cuda-oxide-codegen](../walk/packages/cuda-oxide-codegen/Cargo.md) · [cuda-host](../walk/packages/cuda-host/Cargo.md) · [cutlass-primitives](../walk/packages/cutlass-primitives/Cargo.md)

## cuTile JIT

<a id="t1"></a>

### T1　张量分区与块程序

**cutile · cutile-macro**　把每块计算交给张量分区表达。宏既生成 Rust 可调用的启动器，也保存模块构造方式，使得到具体参数之后还可以重新解释 DSL。

决策实验　[03 张量与指针](decisions.md#step-03) · [12 注意力合并](decisions.md#step-12) · [18 专家分组](decisions.md#step-18)

查源码　[module_inner · _module.rs L353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L353-L444) · [generate_kernel_launcher · kernel_launcher_generator.rs L502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L502-L1344) · [IntoPartition for Tensor<T>::partition · tensor.rs L1789](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1789-L1799)

关联决策　[宏从一份模块分出两路](E.md#e11) · [从入口签名生成启动器](E.md#e13) · [给分区规定覆盖权限](E.md#e23)

回到主包　[cutile](../walk/packages/cutile/Cargo.md) · [cutile-macro](../walk/packages/cutile-macro/Cargo.md) · [cutile-kernels](../walk/packages/cutile-kernels/Cargo.md)

<a id="t2"></a>

### T2　调用时选择特化

**TensorView · LaunchSite**　实际形状、步长、对齐提示、目标和依赖决定特化键。启动点和进程级缓存都可能命中，以下两步重点展示需要生成新代码的路径。

决策实验　[02 调优复测](decisions.md#step-02) · [13 工作线程束](decisions.md#step-13)

查源码　[compute_spec · specialization.rs L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L152-L187) · [_specialization_from_context · tile_kernel.rs L383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433) · [compile_for_launch_site · tile_kernel.rs L1132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252)

关联决策　[偏移后重新计算对齐](E.md#e22) · [用实际条件确定特化](E.md#e31) · [启动点和进程分层查找](E.md#e32)

回到主包　[cutile](../walk/packages/cutile/Cargo.md) · [cutile-compiler](../walk/packages/cutile-compiler/Cargo.md)

<a id="t3"></a>

### T3　生成 Tile IR 和检查条件

**cutile-compiler · cutile-ir**　编译器按轴推导访问目标。静态可证的条件当场消解，能交给启动器的条件保留下来，其余按策略放置设备检查或拒绝。

优化专题　[10 移动边界检查](optimization.md#step-10) · [11 嵌套分派](optimization.md#step-11) · [12 字节码验证](optimization.md#step-12)

决策实验　[03 张量与指针](decisions.md#step-03) · [13 工作线程束](decisions.md#step-13)

查源码　[KernelCompiler<F>::compile_resolved · compile_api.rs L277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L277-L332) · [CUDATileFunctionCompiler<'m>::compile_check_partition_access · mod.rs L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L78-L250) · [CUDATileFunctionCompiler<'m>::place_residual_check · placement.rs L331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L331-L654)

关联决策　[独立编译出 IR 与启动规则](E.md#e15) · [用视图边界约束网格](E.md#e24) · [安排剩余检查的位置](E.md#e25)

回到主包　[cutile-compiler](../walk/packages/cutile-compiler/Cargo.md) · [cutile-ir](../walk/packages/cutile-ir/Cargo.md)

<a id="t4"></a>

### T4　序列化、汇编或命中缓存

**Tile IR 字节码 → tileiras → cubin**　协商目标与格式并验证编号。按实际字节码和链接输入查可选的持久缓存，需要时调用 tileiras。外部 Tile 库只在确有外部调用时介入。

编译追踪　[08 cuTile 缓存](compiler.md#step-08)

优化专题　[12 字节码验证](optimization.md#step-12)

决策实验　[02 调优复测](decisions.md#step-02) · [03 张量与指针](decisions.md#step-03) · [13 工作线程束](decisions.md#step-13)

查源码　[serialize_tile_ir_bytecode_for_version · cuda_tile_runtime_utils.rs L595](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L595-L633) · [compile_bytecode_cached_at_controlled · cuda_tile_runtime_utils.rs L1013](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1013-L1112) · [link · tile_library.rs L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347)

关联决策　[序列化前协商能力](E.md#e33) · [持久化按实际输入复用](E.md#e34) · [把跨语言边界收紧](G.md#g35)

回到主包　[cutile-compiler](../walk/packages/cutile-compiler/Cargo.md) · [cutile-ir](../walk/packages/cutile-ir/Cargo.md) · [oxide-tile-provider](../walk/packages/oxide-tile-provider/Cargo.md) · [oxide-tilebc](../walk/packages/oxide-tilebc/Cargo.md)

<a id="t5"></a>

### T5　加载函数，复核本次网格

**cutile · 校验器与实参**　选中已编译函数后仍要检查当前输入。Exact 和 AtMost 对覆盖范围有不同含义。校验器能随编译结果复用，判断结论必须针对本次启动重算。

决策实验　[03 张量与指针](decisions.md#step-03) · [18 专家分组](decisions.md#step-18)

查源码　[load_kernel_binary · tile_kernel.rs L928](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L928-L1034) · [infer_launch_grid · tile_kernel.rs L1430](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1430-L1459) · [validate_launch_checks · tile_kernel.rs L1346](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1346-L1356)

关联决策　[装载成功仍要校验实参](E.md#e35) · [给分区规定覆盖权限](E.md#e23) · [先把资源交给提交对象](B.md#b21)

回到主包　[cutile](../walk/packages/cutile/Cargo.md) · [cuda-async](../walk/packages/cuda-async/Cargo.md)

## 公共能力与验证

<a id="r1"></a>

### R1　驱动与绑定

**cuda-bindings · 头文件与驱动**　构建时读头文件，进程启动后再加载驱动表。多播测试能编译，仍须检查驱动符号和设备能力。

查源码　[run · build.rs L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L92-L133) · [load_and_verify_cuda_driver · dyn_load.rs L134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L134-L155) · [is_cuda_driver_available · dyn_load.rs L167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L167-L169) · [main · build.rs L53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L53-L67) · [multicast_supported · vmm.rs L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L324-L341)

关联决策　[分开检查头文件与设备](A.md#a11) · [缓存驱动加载结果](A.md#a12) · [把可用性分层检查](A.md#a13)

回到主包　[cuda-bindings](../walk/packages/cuda-bindings/Cargo.md) · [cuda-toolkit-discovery](../walk/packages/cuda-toolkit-discovery/Cargo.md)

<a id="r2"></a>

### R2　表示、显存与流

**cuda-core · 分配与访问**　切片共享底层分配，跨流冲突按分配登记。复制设备地址不会延长分配寿命。主机参数区和设备内存各有释放时机。

决策实验　[11 缓存发布](decisions.md#step-11) · [14 图重放](decisions.md#step-14) · [15 量化尺度](decisions.md#step-15)

查源码　[DeviceBuffer<T>::slice · device_buffer.rs L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L244-L263) · [DeviceBuffer<T>::cast_elem · device_buffer.rs L371](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L371-L380) · [Accesses::register · allocation.rs L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L43-L76) · [DeviceBox<[DType]>::device_pointer · device_box.rs L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L114-L117) · [PinnedHostBuffer<T>::allocate · pinned_host_buffer.rs L129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L129-L157)

关联决策　[先记槽号，提交前再取地址](C.md#c24) · [切片共享分配身份](A.md#a22) · [重解释要检查位模式](A.md#a23) · [登记整块分配的读写](A.md#a31)

回到主包　[cuda-repr](../walk/packages/cuda-repr/Cargo.md) · [cuda-core-derive](../walk/packages/cuda-core-derive/Cargo.md) · [cuda-core](../walk/packages/cuda-core/Cargo.md)

<a id="r3"></a>

### R3　异步提交与图重放

**cuda-async · 选流与保活**　先选流并构造执行上下文。首次轮询才提交，取消等待后仍须等设备用完资源。图重放时重新登记访问。

决策实验　[11 缓存发布](decisions.md#step-11) · [14 图重放](decisions.md#step-14)

查源码　[DeviceOp::schedule · device_operation.rs L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L367-L376) · [Drop for Submission::drop · submission.rs L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L146-L178) · [DeviceOp for GraphLaunch::execute · cuda_graph.rs L403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L433) · [with_context_map · device_context.rs L297](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L297-L320) · [pool_for_stream · device_context.rs L483](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L483-L488)

关联决策　[区分选流、查池与提交](B.md#b11) · [首轮只消费一次操作](B.md#b13) · [取消时只丢弃结果](B.md#b24) · [回放时重新获取访问](B.md#b35)

回到主包　[cuda-async](../walk/packages/cuda-async/Cargo.md) · [cuda-core](../walk/packages/cuda-core/Cargo.md)

<a id="r4"></a>

### R4　验证与观测

**启动前检查 · 运行后核对**　主机检查当前参数与网格，设备运行后还要核对结果。内核没有越界，也可能少写了最后一项。

决策实验　[02 调优复测](decisions.md#step-02) · [06 局部数组代价](decisions.md#step-06) · [07 增量构建](decisions.md#step-07) · [09 访存顺序](decisions.md#step-09) · [11 缓存发布](decisions.md#step-11) · [12 注意力合并](decisions.md#step-12) · [15 量化尺度](decisions.md#step-15) · [18 专家分组](decisions.md#step-18) · [21 预填充时序](decisions.md#step-21)

查源码　[proved_obligation_descriptions · codegen.rs L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L79-L133) · [placement_is_outcome_refining · differential_placement.rs L604](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L604-L665) · [5070 实机结果](https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/lab/evidence.md) · [Predicate::eval · predicate.rs L375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L375-L384) · [CUDATileFunctionCompiler<'m>::discharge_by_block_id_axiom · goals.rs L239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L239-L282)

关联决策　[用视图边界约束网格](E.md#e24) · [区分索引、互斥和覆盖](H.md#h11) · [用差分检查优化前后](H.md#h13) · [漏一个位置也能零报错](H.md#h31)

回到主包　[lean-exporter](../walk/packages/lean-exporter/Cargo.md) · [fuzzer](../walk/packages/fuzzer/Cargo.md) · [ptx-schedule](../walk/packages/ptx-schedule/Cargo.md) · [cutile-benchmarks](../walk/packages/cutile-benchmarks/Cargo.md)

## 运行时支撑层

[驱动能力与查池时机](runtime-support.md#host-async) · [主机参数与显存寿命](runtime-support.md#host-launch) · [网格与视图边界](runtime-support.md#host-predicates) · [主机端实测](../walk/checks.md#async-pool)
