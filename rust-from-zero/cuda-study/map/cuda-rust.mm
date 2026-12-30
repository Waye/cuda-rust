<map version="1.0.1">
  <node TEXT="CUDA Rust · 系统设计" ID="ID_cr000000000000000000000774">
    <richcontent TYPE="NOTE">
      <html>
        <head />
        <body>
          <p>快照 b6464743ab49bf4fc058e22fd180bc52c0556fcd</p>
          <p>从一个问题进入对应分图。主题笔记记录机制、代价、交叉关系和源码行号。</p>
          <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/README.md</p>
        </body>
      </html>
    </richcontent>
    <node TEXT="从三种表达走到设备" ID="ID_cr000000000000000000000058" POSITION="left">
      <node TEXT="SIMT 线程" ID="ID_cr000000000000000000000040" FOLDED="true">
        <node TEXT="1  线程与受限写入" ID="ID_cr000000000000000000000035" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#s1">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cuda-device · cuda-macros</p>
                <p>一维 vecadd 把逻辑项交给单个线程。作用域化的 ThreadIndex 限制取得可写引用的方式，主机仍须满足网格覆盖和长度条件。</p>
                <p>kernels::vecadd · main.rs L41</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L41-L47</p>
                <p>__internal::index_1d · thread.rs L648</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L648-L658</p>
                <p>DisjointSlice&lt;'a, T, IndexSpace&gt;::get_mut · disjoint.rs L487</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  收集并翻译 Rust MIR" ID="ID_cr000000000000000000000036" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#s2">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>rustc_codegen_cuda · mir-importer</p>
                <p>过程宏标识入口，rustc 后端收集实例化后可达的设备函数。宏产生的主机接口与设备实现共用签名，代码生成在此分流。</p>
                <p>CodegenBackend for CudaCodegenBackend::codegen_crate · lib.rs L629</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L629-L963</p>
                <p>collect_device_functions · collector.rs L1224</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1448</p>
                <p>run_pipeline · pipeline.rs L552</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L552-L750</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  有类型的 MIR 降到 LLVM" ID="ID_cr000000000000000000000037" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#s3">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>mir-transforms · mir-lower</p>
                <p>在元素类型、指针来源和地址空间仍可见时先检查语义。提升符合条件的槽，降低成 LLVM 等操作，特殊硬件指令另由专门的方言描述。</p>
                <p>prepare_mir_module · prep.rs L79</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L298</p>
                <p>lower_mir_to_llvm_with_options · lib.rs L386</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457</p>
                <p>export_module_with_externs_impl · module.rs L570</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L570-L752</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  按目标产生设备载荷" ID="ID_cr000000000000000000000038" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#s4">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>PTX / cubin / NVVM IR / LTOIR</p>
                <p>设备产物可以停在多个阶段。是否仍有外部引用、工具支持哪种 IR、希望把工作留到什么时候，都会影响下一步的选择。</p>
                <p>compile_translated_module · pipeline.rs L249</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L249-L816</p>
                <p>materialize_artifact_for_embedding · lib.rs L1213</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1213-L1264</p>
                <p>validate_collection · materialize.rs L176</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L176-L191</p>
                <p>build_artifact_blob · lib.rs L445</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L531</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  装载模块并封送参数" ID="ID_cr000000000000000000000039" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#s5">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cuda-host · 指针与长度</p>
                <p>从映像取得嵌入包，按格式决定直接交给驱动还是继续处理。启动方法再按具体签名组装参数。模块定位正确仍须单独保证参数布局正确。</p>
                <p>load_bundle · embedded.rs L600</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L666</p>
                <p>push_kernel_device_slice · launch.rs L301</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L301-L308</p>
                <p>cuda_module_launch_call · launchers.rs L1464</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1464-L1639</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="CuTe 预览" ID="ID_cr000000000000000000000046" FOLDED="true">
        <node TEXT="1  布局、线程和值" ID="ID_cr000000000000000000000041" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#u1">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cute-layout · cute-rs</p>
                <p>把坐标到地址、线程到元素、操作数到硬件角色分别编码。布局组合本身不搬运数据，访问的宽度、同步和实际参与是下一步要查的条件。</p>
                <p>crd2idx · layout.rs L47</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77</p>
                <p>make_layout_tv · thread_value.rs L70</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L70-L79</p>
                <p>TiledCopy&lt;Atom, ThreadLayout, ValueLayout, TileLayout&gt;::new · tiled.rs L171</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L171-L175</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  识别 CuTe 调用身份" ID="ID_cr000000000000000000000042" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#u2">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Oxide · mir-importer</p>
                <p>共享 Oxide 的 Rust 入口与收集框架。导入器查看真实定义路径，区分注册操作、允许展开的源码抽象与不能识别的定义。</p>
                <p>canonical_def_path · identity.rs L136</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L136-L144</p>
                <p>classify_cute_call · identity.rs L150</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L150-L161</p>
                <p>try_translate_cute_call · dispatch.rs L81</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs#L81-L851</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  验证布局和协作顺序" ID="ID_cr000000000000000000000043" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#u3">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>dialect-cute · MLIR 导出</p>
                <p>除了逐条验类型，还把管线、TMA、MMA 的角色和来源连起来检查。导出时选择支持的目标配置，将操作翻译到 CUTLASS 接受的表示。</p>
                <p>verify_cute_semantics · mod.rs L324</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mod.rs#L324-L344</p>
                <p>verify_pipeline_story · pipeline.rs L315</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L315-L623</p>
                <p>MlirConsumerProfile for CutlassFullCuteMlir22::translate_module · profile.rs L193</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L193-L204</p>
                <p>emit_mxf4_mma · sm120.rs L1098</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm120.rs#L1098-L1206</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  CUTLASS 编译与提取" ID="ID_cr000000000000000000000044" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#u4">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>目标 MLIR → 对象 → cubin</p>
                <p>这个预览后端先检查请求选项能否兑现，用固定版本编译器生成主机目标文件，从中提取 CUDA 镜像并核实预期入口。Windows 机器上的静态研读没有替代这一步的端到端执行。</p>
                <p>validate_cutlass_compile_policy · pipeline.rs L845</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L845-L873</p>
                <p>render_live_cutlass_mlir · pipeline.rs L1038</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1038-L1086</p>
                <p>compile_to_cubin · cutlass_backend.rs L163</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L163-L232</p>
                <p>official_spec_for · cutlass_toolchain.rs L89</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L89-L98</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  核对镜像的参数 ABI" ID="ID_cr000000000000000000000045" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#u5">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cubin · 偏移、位宽、地址空间</p>
                <p>后端比较 CUDA 镜像与约定的槽位。发布的 cubin 再沿宿主的设备产物路径装载。运行时还要验证实际参与者、共享内存和对齐。</p>
                <p>validate_kernel_parameter_abi · cutlass_backend.rs L779</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L779-L927</p>
                <p>load_bundle · embedded.rs L600</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L666</p>
                <p>kernels::blockscale_gemm · main.rs L186</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L186-L386</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="cuTile JIT" ID="ID_cr000000000000000000000052" FOLDED="true">
        <node TEXT="1  张量分区与块程序" ID="ID_cr000000000000000000000047" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#t1">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cutile · cutile-macro</p>
                <p>把每块计算交给张量分区表达。宏既生成 Rust 可调用的启动器，也保存模块构造方式，使得到具体参数之后还可以重新解释 DSL。</p>
                <p>module_inner · _module.rs L353</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L353-L444</p>
                <p>generate_kernel_launcher · kernel_launcher_generator.rs L502</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L502-L1344</p>
                <p>IntoPartition for Tensor&lt;T&gt;::partition · tensor.rs L1789</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1789-L1799</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  调用时选择特化" ID="ID_cr000000000000000000000048" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#t2">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>TensorView · LaunchSite</p>
                <p>实际形状、步长、对齐提示、目标和依赖决定特化键。启动点和进程级缓存都可能命中，以下两步重点展示需要生成新代码的路径。</p>
                <p>compute_spec · specialization.rs L152</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L152-L187</p>
                <p>_specialization_from_context · tile_kernel.rs L383</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433</p>
                <p>compile_for_launch_site · tile_kernel.rs L1132</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  生成 Tile IR 和检查条件" ID="ID_cr000000000000000000000049" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#t3">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cutile-compiler · cutile-ir</p>
                <p>编译器按轴推导访问目标。静态可证的条件当场消解，能交给启动器的条件保留下来，其余按策略放置设备检查或拒绝。</p>
                <p>KernelCompiler&lt;F&gt;::compile_resolved · compile_api.rs L277</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L277-L332</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::compile_check_partition_access · mod.rs L78</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L78-L250</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::place_residual_check · placement.rs L331</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L331-L654</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  序列化、汇编或命中缓存" ID="ID_cr000000000000000000000050" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#t4">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Tile IR 字节码 → tileiras → cubin</p>
                <p>协商目标与格式并验证编号。按实际字节码和链接输入查可选的持久缓存，需要时调用 tileiras。外部 Tile 库只在确有外部调用时介入。</p>
                <p>serialize_tile_ir_bytecode_for_version · cuda_tile_runtime_utils.rs L595</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L595-L633</p>
                <p>compile_bytecode_cached_at_controlled · cuda_tile_runtime_utils.rs L1013</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1013-L1112</p>
                <p>link · tile_library.rs L324</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  加载函数，复核本次网格" ID="ID_cr000000000000000000000051" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#t5">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cutile · 校验器与实参</p>
                <p>选中已编译函数后仍要检查当前输入。Exact 和 AtMost 对覆盖范围有不同含义。校验器能随编译结果复用，判断结论必须针对本次启动重算。</p>
                <p>load_kernel_binary · tile_kernel.rs L928</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L928-L1034</p>
                <p>infer_launch_grid · tile_kernel.rs L1430</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1430-L1459</p>
                <p>validate_launch_checks · tile_kernel.rs L1346</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1346-L1356</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="公共能力与验证" ID="ID_cr000000000000000000000057" FOLDED="true">
        <node TEXT="1  驱动与绑定" ID="ID_cr000000000000000000000053" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#r1">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cuda-bindings · 头文件与驱动</p>
                <p>构建时读头文件，进程启动后再加载驱动表。多播测试能编译，仍须检查驱动符号和设备能力。</p>
                <p>run · build.rs L92</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L92-L133</p>
                <p>load_and_verify_cuda_driver · dyn_load.rs L134</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L134-L155</p>
                <p>is_cuda_driver_available · dyn_load.rs L167</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L167-L169</p>
                <p>main · build.rs L53</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L53-L67</p>
                <p>multicast_supported · vmm.rs L324</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L324-L341</p>
                <p>运行时支撑层与三个反例</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  表示、显存与流" ID="ID_cr000000000000000000000054" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#r2">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cuda-core · 分配与访问</p>
                <p>切片共享底层分配，跨流冲突按分配登记。复制设备地址不会延长分配寿命。主机参数区和设备内存各有释放时机。</p>
                <p>DeviceBuffer&lt;T&gt;::slice · device_buffer.rs L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L244-L263</p>
                <p>DeviceBuffer&lt;T&gt;::cast_elem · device_buffer.rs L371</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L371-L380</p>
                <p>Accesses::register · allocation.rs L43</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L43-L76</p>
                <p>DeviceBox&lt;[DType]&gt;::device_pointer · device_box.rs L114</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L114-L117</p>
                <p>PinnedHostBuffer&lt;T&gt;::allocate · pinned_host_buffer.rs L129</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L129-L157</p>
                <p>运行时支撑层与三个反例</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  异步提交与图重放" ID="ID_cr000000000000000000000055" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#r3">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cuda-async · 选流与保活</p>
                <p>先选流并构造执行上下文。首次轮询才提交，取消等待后仍须等设备用完资源。图重放时重新登记访问。</p>
                <p>DeviceOp::schedule · device_operation.rs L367</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L367-L376</p>
                <p>Drop for Submission::drop · submission.rs L146</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L146-L178</p>
                <p>DeviceOp for GraphLaunch::execute · cuda_graph.rs L403</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L433</p>
                <p>with_context_map · device_context.rs L297</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L297-L320</p>
                <p>pool_for_stream · device_context.rs L483</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L483-L488</p>
                <p>运行时支撑层与三个反例</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  验证与观测" ID="ID_cr000000000000000000000056" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/system.md#r4">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>启动前检查 · 运行后核对</p>
                <p>主机检查当前参数与网格，设备运行后还要核对结果。内核没有越界，也可能少写了最后一项。</p>
                <p>proved_obligation_descriptions · codegen.rs L79</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L79-L133</p>
                <p>placement_is_outcome_refining · differential_placement.rs L604</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L604-L665</p>
                <p>5070 实机结果</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/lab/evidence.md</p>
                <p>Predicate::eval · predicate.rs L375</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L375-L384</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::discharge_by_block_id_axiom · goals.rs L239</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L239-L282</p>
                <p>运行时支撑层与三个反例</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="主机与资源" ID="ID_cr000000000000000000000078" POSITION="left" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/A.md#a">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>从驱动入口走到显存租约。先问谁拥有资源，再问此时谁还在访问。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="有驱动就能运行吗？" ID="ID_cr000000000000000000000065" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/A.md#a1" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>构建时拿到声明，进程里拿到动态函数表，执行线程再绑定有效上下文。这三道检查各自回答一个问题。</p>
              <p>把一次动态加载成功当作设备就绪，会把后续设备序号、上下文或入口不兼容的报错归错层。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="分开检查头文件与设备" ID="ID_cr000000000000000000000060" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L92-L133">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cuda-bindings 从选中的 cuda.h 生成类型和入口表。cuda-core 另查 cuMulticastCreate 这个名字，决定是否编译多播集成测试。</p>
                <p>编译开关只说明头文件里能找到这个名字。运行时仍须确认驱动提供入口、设备支持多播。</p>
                <p>run · build.rs L92</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L92-L133</p>
                <p>resolve_cuda_toolkit · build.rs L144</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L144-L158</p>
                <p>generate_type_bindings · build.rs L320</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L320-L356</p>
                <p>emit_layout_cfgs · build.rs L360</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L360-L365</p>
                <p>generate_dynamic_api · build.rs L385</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L385-L402</p>
                <p>对读 分别确认库与可执行文件。构建时选的声明与运行时找到的库可能来自不同安装。</p>
                <p>多播的三个检查</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md#host-async</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="缓存驱动加载结果" ID="ID_cr000000000000000000000061" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L109-L122">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>按平台依次尝试动态库。驱动表和校验结果放进进程级 OnceLock，多个调用共享一次初始化。</p>
                <p>Result 中的失败也会留下来。现场修好搜索路径后，同一进程未必会重试。</p>
                <p>load_api · dyn_load.rs L109</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L109-L122</p>
                <p>cached_api · dyn_load.rs L124</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L124-L129</p>
                <p>load_and_verify_cuda_driver · dyn_load.rs L134</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L134-L155</p>
                <p>cuda_driver · dyn_load.rs L157</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L157-L161</p>
                <p>对读 启动点和进程分层查找。两种缓存的失败处理恰好不同，观察重试时先问缓存里存的是结果还是成功值。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="把可用性分层检查" ID="ID_cr000000000000000000000062" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L167-L169">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>is_cuda_driver_available 只报告动态表能否取得。Context::new 才校验序号、初始化驱动、持有主上下文并绑定线程。</p>
                <p>能拿到函数表时仍可能没有目标 GPU。排障时应当单独记录失败发生在哪一步。</p>
                <p>is_cuda_driver_available · dyn_load.rs L167</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/dyn_load.rs#L167-L169</p>
                <p>Context::new · runtime.rs L176</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L176-L191</p>
                <p>对读 先定位包再分派格式。有了上下文才能讨论向该设备装载哪些镜像。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="在线程上重新绑定" ID="ID_cr000000000000000000000063" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L176-L191">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>流与模块可用 Arc 延长上下文寿命。bind_to_thread 检查当前线程，缺失或不一致时才切换。</p>
                <p>执行器可以把任务换到另一线程。共享同一 Arc 不会自动更改 CUDA 的线程局部状态。</p>
                <p>Context::new · runtime.rs L176</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L176-L191</p>
                <p>Context::bind_to_thread · runtime.rs L290</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L290-L299</p>
                <p>Drop for Context::drop · runtime.rs L133</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L133-L151</p>
                <p>对读 按负载特性选策略。主机执行线程与设备流是两个维度，切换执行线程仍要处理上下文。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="有条件地回退入口" ID="ID_cr000000000000000000000064" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L79-L99">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>构建时知道 v2 的路径会先试新函数。仅在入口缺失、等待模式又允许时使用旧入口，其他驱动错误原样返回。</p>
                <p>任意错误都重试可能掩盖真实故障。没有 v2 声明的构建直接走旧路径，等待模式语义也要分别看。</p>
                <p>cu_launch_host_func · lib.rs L79</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L79-L99</p>
                <p>host_func_v2_outcome · lib.rs L120</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L120-L128</p>
                <p>对读 短查询后再注册通知。回调入口与等待策略共同决定通知路径。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="谁让显存一直有效？" ID="ID_cr000000000000000000000071" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/A.md#a2" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>把显存的分配、带类型的视图、一次在途访问分开建模。三者经常在不同时间结束。</p>
              <p>如果裸地址就代表所有权，一刀切出的两个视图会像两份分配，外部导入和延迟释放都会失去依据。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="所有权落在分配对象" ID="ID_cr000000000000000000000066" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L95-L126">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Allocation 按来源决定如何释放。引入外部内存时保留外部 owner，借入的地址不会按自有分配释放。</p>
                <p>运行时只能约束登记过的访问。其他库仍可通过裸指针直接读写，互斥须双方配合。</p>
                <p>Drop for Allocation::drop · allocation.rs L95</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L95-L126</p>
                <p>RawDeviceBuffer::foreign · allocation.rs L214</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L214-L225</p>
                <p>RawDeviceBuffer::allocation_id · allocation.rs L249</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L249-L251</p>
                <p>对读 先把资源交给提交对象。分配所有权要通过提交对象跨过异步边界。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="切片共享分配身份" ID="ID_cr000000000000000000000067" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L244-L263">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceBuffer 先查元素区间，再转到字节偏移。RawDeviceBuffer 累计父偏移并共享分配和别名标记。</p>
                <p>首地址可以变，底层身份仍相同。把地址当作冲突表的键，会漏掉父视图与子视图的重叠写。</p>
                <p>DeviceBuffer&lt;T&gt;::slice · device_buffer.rs L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L244-L263</p>
                <p>RawDeviceBuffer::slice_bytes · allocation.rs L254</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L254-L266</p>
                <p>RawDeviceBuffer::allocation_id · allocation.rs L249</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L249-L251</p>
                <p>allocation_size · device_buffer.rs L1078</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1078-L1082</p>
                <p>对读 偏移后重新计算对齐。两种切片都移动可见起点，一侧关心访问身份，另一侧还要重新评估对齐。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="重解释要检查位模式" ID="ID_cr000000000000000000000068" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L219-L240">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>from_storage 核对字节数和对齐。更强的 cast_elem 还要求源没有未初始化字节、目标能接受所有位模式。</p>
                <p>长度相同只能说明装得下。bool 可作为 u8 观察，任意 u8 却可能无法构成合法 bool。</p>
                <p>DeviceBuffer&lt;T&gt;::from_storage · device_buffer.rs L219</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L219-L240</p>
                <p>DeviceBuffer&lt;T&gt;::cast_elem · device_buffer.rs L371</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L371-L380</p>
                <p>DeviceBuffer&lt;T&gt;::from_storage_copy · device_buffer.rs L550</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L550-L557</p>
                <p>impl_device_copy · device_copy.rs L15</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L15-L69</p>
                <p>check_fields · device_copy.rs L107</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L107-L115</p>
                <p>对读 在类型还在时查读写。字节层的有效值与 MIR 中的元素类型都是指针无法单独说明的条件。</p>
                <p>对读 反查随机数的端点。类型合法的 f32 仍可能违反更强的数值区间说明。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="让主机借用覆盖复制" ID="ID_cr000000000000000000000069" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L577-L602">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同步 from_host 先让缓冲接管分配，再等待非空传输完成。异步 unchecked 路径把源切片保活责任交给调用者。</p>
                <p>函数返回后 DMA 仍可能读主机地址。页锁定解决传输条件，源内存的寿命和防改写仍要另行保证。</p>
                <p>DeviceBuffer&lt;T&gt;::from_host · device_buffer.rs L577</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L577-L602</p>
                <p>DeviceBuffer&lt;T&gt;::from_host_async_unchecked · device_buffer.rs L614</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L614-L639</p>
                <p>memcpy_htod_async · memory.rs L111</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L111-L118</p>
                <p>PinnedHostBuffer&lt;T&gt;::allocate · pinned_host_buffer.rs L129</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L129-L157</p>
                <p>Drop for PinnedHostBuffer&lt;T&gt;::drop · pinned_host_buffer.rs L161</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/pinned_host_buffer.rs#L161-L167</p>
                <p>对读 分离提交与等待开销。复制是否同步直接改变端到端计时。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="释放沿用原来的流" ID="ID_cr000000000000000000000070" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L922-L939">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>异步分配把流也留下。指定其他流执行 drop_async 时先建立所需顺序，再把存储托付给完成事件。</p>
                <p>第三条流若私下取得地址，释放方就看不见那次访问。调用方需要补足依赖。</p>
                <p>DeviceBuffer&lt;T&gt;::uninitialized_async · device_buffer.rs L922</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L922-L939</p>
                <p>DeviceBuffer&lt;T&gt;::drop_async · device_buffer.rs L1054</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1054-L1065</p>
                <p>malloc_async · memory.rs L33</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L33-L42</p>
                <p>free_async · memory.rs L61</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/memory.rs#L61-L66</p>
                <p>Drop for Allocation::drop · allocation.rs L95</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L95-L126</p>
                <p>retain_until_complete · completion.rs L84</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L84-L100</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 忙时转交完成事件。析构和设备完成分离后，释放需要独立的完成证据。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="跨流读写怎样防冲突？" ID="ID_cr000000000000000000000077" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/A.md#a3" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>用分配身份汇集别名，登记读写意图，完成后才撤销租约。这里的排斥策略独立于 Rust 借用的词法范围。</p>
              <p>即使主机上的最后一个可见视图独占，先前提交的 GPU 工作也可能尚未结束。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="登记整块分配的读写" ID="ID_cr000000000000000000000072" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L43-L76">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>访问表先移除已确认完成的项。在普通执行中，检查不同流之间涉及写入的冲突，允许满足条件的读读共享。</p>
                <p>整块分配只维护一套冲突状态，两个不重叠的小切片也可能被拒绝。</p>
                <p>Accesses::register · allocation.rs L43</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L43-L76</p>
                <p>RawDeviceBuffer::is_unique · allocation.rs L270</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L270-L272</p>
                <p>RawDeviceBuffer::acquire · allocation.rs L276</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L276-L288</p>
                <p>tests::uniqueness_counts_byte_views_but_not_completion_leases · allocation.rs L403</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L403-L416</p>
                <p>tests::concurrent_lease_retirement_cannot_change_user_uniqueness · allocation.rs L419</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L419-L435</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 保留描述并合并权限。按分配合并访问让图重放也能复用跨流保护。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="把访问变成一份租约" ID="ID_cr000000000000000000000073" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L276-L288">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>检查上下文后，在分配内部加锁登记一次访问。租约持有 owner 和编号，析构时精确移除对应记录。</p>
                <p>只有流句柄的底层入口不做完整上下文检查。编号也不能替外部系统建立同步。</p>
                <p>RawDeviceBuffer::acquire · allocation.rs L276</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L276-L288</p>
                <p>RawDeviceBuffer::acquire_on_stream · allocation.rs L294</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L294-L310</p>
                <p>Drop for AllocationLease::drop · allocation.rs L340</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L340-L349</p>
                <p>Drop for AccessLease::drop · submission.rs L40</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L40-L42</p>
                <p>对读 忙时转交完成事件。访问记录的寿命跟随提交与完成。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="先取得租约再提交" ID="ID_cr000000000000000000000074" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L182-L193">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>enqueue_access 在真正入队前登记。即便调用返回错误，也会尝试把租约留到完成点。</p>
                <p>多步骤提交可能只成功了一半。遇错立即释放会让已经入队的前半段访问失效存储。</p>
                <p>DeviceBuffer&lt;T&gt;::enqueue_access · device_buffer.rs L182</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L182-L193</p>
                <p>AllocationLease::retain_until_complete · allocation.rs L354</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L354-L374</p>
                <p>AsyncKernelLaunch&lt;'a&gt;::launch · launch.rs L571</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L658</p>
                <p>对读 先把资源交给提交对象。部分提交已经产生影响，启动前就要备好资源。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="用事件决定回收时间" ID="ID_cr000000000000000000000075" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L354-L374">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把流尾事件交给访问表和回收线程。新访问可先发现旧事件完成，无需等待后台线程扫到该项。</p>
                <p>事件记录、查询或移交失败时，代码倾向保留资源。它用可能的泄漏换取不提前释放。</p>
                <p>AllocationLease::retain_until_complete · allocation.rs L354</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L354-L374</p>
                <p>enqueue · completion.rs L18</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L18-L70</p>
                <p>retain_until_complete · completion.rs L84</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L84-L100</p>
                <p>对读 取消时只丢弃结果。取消等待留下的资源仍有回收路径。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="跨流依赖显式定向" ID="ID_cr000000000000000000000076" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L35-L39">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>consumer.join(producer) 在生产流记录事件，让消费流等待这一点。fork 为新流建立与父流既有工作的依赖。</p>
                <p>这只约束记录点之前的工作。随后提交到生产流的新写入还需要新的顺序证明。</p>
                <p>Stream::fork · stream.rs L35</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L35-L39</p>
                <p>Stream::join · stream.rs L46</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L46-L48</p>
                <p>Event::record · runtime.rs L638</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L638-L647</p>
                <p>Stream::wait_event · runtime.rs L864</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L864-L879</p>
                <p>对读 更新输入也要排队。图的更新流与执行流不同，必须明确谁在等谁。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="异步与调度" ID="ID_cr000000000000000000000098" POSITION="left" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>区分操作描述、入队、设备完成和结果交付。沿着资源所有者而非 await 的语法找边界。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="计算从哪一刻开始？" ID="ID_cr000000000000000000000085" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b1" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>DeviceOp 描述将要提交的操作。选流、提交和完成各有自己的时点，同步与异步路径复用提交协议。</p>
              <p>若把构造 Future 当成执行，既会误判计时起点，也解释不了组合器为什么能在没有 CPU 等待的情况下连续提交。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="区分选流、查池与提交" ID="ID_cr000000000000000000000080" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L367-L376">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>schedule 选流并构造执行上下文，Future 首次轮询时才提交。直接调用 sync 走阻塞路径。</p>
                <p>同一条流也可能查到不同的池。默认策略回调暂时取走线程本地表，在回调中嵌套查池可能得到 None。</p>
                <p>DeviceOp::schedule · device_operation.rs L367</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L367-L376</p>
                <p>DeviceOp::sync · device_operation.rs L551</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L551-L554</p>
                <p>IntoFuture for AsyncKernelLaunch&lt;'a&gt;::into_future · launch.rs L777</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L777-L782</p>
                <p>同一条流的三次查池</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md#host-async</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="按负载特性选策略" ID="ID_cr000000000000000000000081" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L61-L67">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>轮询策略靠原子序号分流，单流策略一直克隆同一条流。前者给独立任务更多并发机会，后者方便依赖推理。</p>
                <p>Relaxed 计数器只负责分配序号，无法让一条 GPU 流自动看见另一条流的结果。</p>
                <p>SchedulingPolicy for StreamPoolRoundRobin::next_stream · scheduling_policies.rs L61</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L61-L67</p>
                <p>SchedulingPolicy for SingleStream::next_stream · scheduling_policies.rs L95</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/scheduling_policies.rs#L95-L97</p>
                <p>Stream::join · stream.rs L46</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L46-L48</p>
                <p>对读 在线程上重新绑定。主机执行线程与设备流是两个维度，切换执行线程仍要处理上下文。</p>
                <p>对读 先跑基线再扰动时序。一次时序扰动与一次轮询选流都不构成跨流顺序证明。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="首轮只消费一次操作" ID="ID_cr000000000000000000000082" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L239-L252">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>第一次 poll 用 Option::take 取走操作，把 execute 的结果暂存起来。后续唤醒只推进完成检查。</p>
                <p>此时可能已经有可传递的输出句柄，句柄指向的数据却还在生成中。</p>
                <p>DeviceFuture&lt;T, DO&gt;::execute · device_future.rs L239</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L239-L252</p>
                <p>Future for DeviceFuture&lt;T, DO&gt;::poll · device_future.rs L294</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L294-L454</p>
                <p>DeviceOp::execute · device_operation.rs L362</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L362-L365</p>
                <p>对读 先记槽号，提交前再取地址。入队过程中先稳定主机参数，再把设备资源留到真正完成。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="组合器在同流串接" ID="ID_cr000000000000000000000083" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L387-L396">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>AndThen 的两次 execute 共享 ExecutionContext。闭包直接接到上游的句柄并构造下游操作，GPU 按队列顺序消费。</p>
                <p>闭包在主机提交阶段就运行。此时读取尚未完成的主机结果，或在闭包内偷偷另起流，都可能打破依赖。</p>
                <p>DeviceOp::then · device_operation.rs L387</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L387-L396</p>
                <p>DeviceOp for AndThen&lt;I, DI, O, DO, F&gt;::execute · device_operation.rs L1047</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1047-L1054</p>
                <p>IntoFuture for AndThen&lt;I, DI, O, DO, F&gt;::into_future · device_operation.rs L1065</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1065-L1074</p>
                <p>acquire_execution_lock · device_operation.rs L49</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L49-L64</p>
                <p>DeviceOp for AndThenUnchecked&lt;I, DI, O, DO, F&gt;::execute · device_operation.rs L1102</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1102-L1115</p>
                <p>对读 从入口签名生成启动器。上游传给下游的是张量或缓冲句柄，数值可能还没有写好。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="同步接口也要收尾" ID="ID_cr000000000000000000000084" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L551-L554">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>sync_on 保存提交结果后尝试同步，再按完成状态释放登记。async_on 在返回前就解除运行时登记。</p>
                <p>换用 unchecked 或调用方承担约束的接口时，外部代码要自行保留资源，尤其要处理部分入队后的报错。</p>
                <p>DeviceOp::sync · device_operation.rs L551</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L551-L554</p>
                <p>DeviceOp::async_on · device_operation.rs L569</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L569-L580</p>
                <p>DeviceOp::sync_on · device_operation.rs L586</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L586-L595</p>
                <p>tests::owners_outlive_recovered_or_projected_results · submission.rs L186</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L186-L195</p>
                <p>tests::forgotten_submission_keeps_owners · submission.rs L198</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L198-L205</p>
                <p>对读 分离提交与等待开销。同步返回点和批量等待的位置会改变测量边界。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="丢掉 Future 会怎样？" ID="ID_cr000000000000000000000091" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b2" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>Future 管等待和结果，Submission 管已提交工作的在途资源。取消等待后，GPU 仍然可能继续执行。</p>
              <p>若把全部资源只放在 Future 的结果里，调用者一旦丢弃结果，设备正在使用的分配也可能随之失效。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="先把资源交给提交对象" ID="ID_cr000000000000000000000086" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L658">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>启动前保留函数和每块登记存储，并在实际流上取得租约。结果句柄仍可独立交给后续操作。</p>
                <p>只留下设备地址就没有分配所有者，也丢了读写意图。访问表无法保护没有登记的对象。</p>
                <p>AsyncKernelLaunch&lt;'a&gt;::launch · launch.rs L571</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L571-L658</p>
                <p>AsyncKernelLaunchBuilder&lt;'a&gt;::retain_buffer · launch.rs L430</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L430-L432</p>
                <p>ExecutionContext::retain_buffer · device_operation.rs L165</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L165-L176</p>
                <p>ReplayResource for BufferAccess::retain_for_launch · device_operation.rs L114</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L114-L119</p>
                <p>DeviceOp for OwnedAsyncKernelLaunch&lt;R&gt;::execute · launch.rs L788</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L788-L792</p>
                <p>对读 所有权落在分配对象。分配所有权要通过提交对象跨过异步边界。</p>
                <p>对读 先取得租约再提交。部分提交已经产生影响，启动前就要备好资源。</p>
                <p>对读 先记槽号，提交前再取地址。驱动读取主机参数和设备使用显存有两个不同的结束点。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="短查询后再注册通知" ID="ID_cr000000000000000000000087" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L294-L454">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>poll 先限时探测，再尝试设备写完成位或主机回调。槽位不足时还可回退，登记唤醒器后会复查。</p>
                <p>短任务省掉通知开销，长任务避免一直占着 CPU。复查必不可少，否则可能错过恰好发生的完成。</p>
                <p>Future for DeviceFuture&lt;T, DO&gt;::poll · device_future.rs L294</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L294-L454</p>
                <p>DeviceFuture&lt;T, DO&gt;::register_callback · device_future.rs L191</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L191-L237</p>
                <p>probe_stream · device_future.rs L106</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L106-L126</p>
                <p>register · reactor.rs L232</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L232-L260</p>
                <p>notification_path_completes_and_data_is_visible · reactor_correctness.rs L168</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L168-L183</p>
                <p>spurious_wake_repolls_to_pending_then_completes · reactor_correctness.rs L191</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L191-L212</p>
                <p>concurrent_submitters_share_one_reactor · reactor_correctness.rs L331</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L331-L376</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 有条件地回退入口。回调入口与等待策略共同决定通知路径。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="唤醒与完成分开发布" ID="ID_cr000000000000000000000088" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L104-L106">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>复用槽先清零，设备写入完成标志，通知信息准备好后发布活跃位。扫描器区分完成和故障，任务收到唤醒会重新判断。</p>
                <p>驱动故障也能唤醒。若把每次 wake 当成成功，就可能交付尚未完成的结果。</p>
                <p>SlotTable&lt;P, F&gt;::reset_flag · slot_table.rs L104</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L104-L106</p>
                <p>SlotTable&lt;P, F&gt;::publish · slot_table.rs L118</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L118-L125</p>
                <p>SlotTable&lt;P, F&gt;::scan_inner · slot_table.rs L153</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L153-L205</p>
                <p>StreamCallbackState::signal · device_future.rs L72</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L72-L75</p>
                <p>StreamCallbackState::wake · device_future.rs L82</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L82-L84</p>
                <p>probe_stale_slots · reactor.rs L196</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L196-L211</p>
                <p>tests::loom_single_slot_handoff · slot_table.rs L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L244-L288</p>
                <p>tests::probing_scan_retires_dead_slots_and_keeps_live_ones · slot_table.rs L396</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L396-L438</p>
                <p>completion_wakes_the_latest_registered_waker · reactor_correctness.rs L218</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/reactor_correctness.rs#L218-L253</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 槽号之外再跟踪相位。复用通知槽都要区分新旧任务，主机标志与设备屏障各有协议。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="取消时只丢弃结果" ID="ID_cr000000000000000000000089" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L272-L274">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceFuture 的 Drop 主动销毁尚未交付的结果。最后一份 Submission 析构时，才按流状态决定资源去向。</p>
                <p>取消发生在首次轮询前和真正提交后，后果不同。已经入队的工作无法通过销毁等待者撤回。</p>
                <p>Drop for DeviceFuture&lt;T, DO&gt;::drop · device_future.rs L272</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L272-L274</p>
                <p>DeviceFuture&lt;T, DO&gt;::execute · device_future.rs L239</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L239-L252</p>
                <p>Drop for Submission::drop · submission.rs L146</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L146-L178</p>
                <p>dropping_in_flight_future_returns_promptly_and_retires_owners · drop_in_flight.rs L180</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L180-L231</p>
                <p>dropping_unpolled_future_submits_nothing · drop_in_flight.rs L236</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L236-L248</p>
                <p>delivered_result_is_owned_by_the_caller · drop_in_flight.rs L253</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/drop_in_flight.rs#L253-L266</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 用事件决定回收时间。取消等待留下的资源仍有回收路径。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="忙时转交完成事件" ID="ID_cr000000000000000000000090" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L254-L262">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>正常完成时先解除提交保活，再交付结果。若最后的提交引用提前消失，忙流交给事件跟踪，无法确认完成则保留资源。</p>
                <p>有些错误路径会延长资源寿命。只按 Rust 对象的析构时间估算显存峰值就会偏低。</p>
                <p>DeviceFuture&lt;T, DO&gt;::take_completed_result · device_future.rs L254</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L254-L262</p>
                <p>Drop for Submission::drop · submission.rs L146</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L146-L178</p>
                <p>retain_until_complete · completion.rs L84</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L84-L100</p>
                <p>enqueue · completion.rs L18</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L18-L70</p>
                <p>对读 释放沿用原来的流。析构和设备完成分离后，释放需要独立的完成证据。</p>
                <p>对读 把访问变成一份租约。访问记录的寿命跟随提交与完成。</p>
                <p>对读 最后一次读完才能释放。消费未结束之前禁止复用存储，这一原则跨越两种时间尺度。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="图重放要留下什么？" ID="ID_cr000000000000000000000097" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b3" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>捕获记录可重用的工作与资源描述。回放面对的是新的流上状态，必须重新申请访问并保活图。</p>
              <p>把一次捕获视为永久读写授权，会让回放绕开捕获之后才出现的写入冲突。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="结束捕获也处理失败" ID="ID_cr000000000000000000000092" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L189-L235">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>capture_on 在记录失败或可展开的 panic 后仍尝试结束捕获并清理句柄。末尾同步等待图上传。</p>
                <p>上传完成只说明可执行图已准备好。图中记录的计算还需要实际回放。</p>
                <p>capture_on · cuda_graph.rs L189</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L189-L235</p>
                <p>CudaGraph&lt;T&gt;::capture · cuda_graph.rs L261</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L261-L274</p>
                <p>对读 用同流事件包围图重放。捕获开销和重放开销属于不同时间区间。</p>
                <p>对读 按产品请求界定范围。测量请求时先决定是否把捕获、初始化等一次性准备算进去。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="保留描述并合并权限" ID="ID_cr000000000000000000000093" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L145-L165">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>捕获时保存缓存访问描述。按分配身份去重，同一块存储有一次写就保留写意图。</p>
                <p>去重若只取第一处读访问，会漏报后面的写。合并为写又会让部分共享机会消失。</p>
                <p>GraphExecHandle::adopt_capture · cuda_graph.rs L145</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L145-L165</p>
                <p>ExecutionContext::retain_buffer · device_operation.rs L165</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L165-L176</p>
                <p>RawDeviceBuffer::allocation_id · allocation.rs L249</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L249-L251</p>
                <p>对读 登记整块分配的读写。按分配合并访问让图重放也能复用跨流保护。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="句柄与计算结果分开" ID="ID_cr000000000000000000000094" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L285-L287">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>take_output 用 Option::take 交出一次捕获期产生的句柄。地址和形状能先进入主机逻辑。</p>
                <p>捕获期并未算出数值。读取设备结果仍要在一次有效回放完成以后。</p>
                <p>CudaGraph&lt;T&gt;::take_output · cuda_graph.rs L285</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L285-L287</p>
                <p>CudaGraph&lt;T&gt;::capture · cuda_graph.rs L261</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L261-L274</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="更新输入也要排队" ID="ID_cr000000000000000000000095" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L338-L354">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>update 在图的流上排入输入更新，并把执行上下文纳入待处理集合。</p>
                <p>若改在另一条流回放，需要核对更新与读取的顺序，避免图读到上一轮的数据。</p>
                <p>CudaGraph&lt;T&gt;::update · cuda_graph.rs L338</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L338-L354</p>
                <p>Stream::join · stream.rs L46</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L46-L48</p>
                <p>对读 跨流依赖显式定向。图的更新流与执行流不同，必须明确谁在等谁。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="回放时重新获取访问" ID="ID_cr000000000000000000000096" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L433">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>GraphLaunch::execute 核验上下文，保留图句柄，逐个申请捕获资源的访问，然后才发出 cuGraphLaunch。</p>
                <p>复用图减少重复描述的工作，资源检查仍要逐次执行。否则捕获结束后产生的新冲突会消失在检查之外。</p>
                <p>DeviceOp for GraphLaunch::execute · cuda_graph.rs L403</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L433</p>
                <p>ReplayResource for BufferAccess::retain_for_launch · device_operation.rs L114</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L114-L119</p>
                <p>GraphExecHandle::adopt_capture · cuda_graph.rs L145</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L145-L165</p>
                <p>对读 给分区规定覆盖权限。可写分区仍需在回放时重新申请当前流上的访问。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="SIMT 线程" ID="ID_cr000000000000000000000118" POSITION="left" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>从一行 c[i] = a[i] + b[i] 展开。调用约定传递事实，线程索引限制写入，启动配置决定是否覆盖全部输出。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="哪个线程能写第 i 项？" ID="ID_cr000000000000000000000105" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c1" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>设备端先构造带作用域和索引空间的 ThreadIndex，再由被访问的切片决定能否构造这一项的独占引用。</p>
              <p>把任意 usize 都当成写许可，两个线程就可以选择同一个下标。仅检查下标小于长度挡不住这样的别名。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="让宏注入线程作用域" ID="ID_cr000000000000000000000100" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L841-L845">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>公开 index_1d 给名称解析一个入口。宏识别并改写相应调用，设备端内部实现拿到当前作用域允许的几何信息。</p>
                <p>普通设备辅助函数未必知道外部启动契约。未知维度要保守处理，快速索引可由上游传入。</p>
                <p>index_1d · thread.rs L841</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L841-L845</p>
                <p>inject_thread_index_scope · scope.rs L444</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L444-L448</p>
                <p>inject_device_thread_index_scope · scope.rs L450</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L450-L460</p>
                <p>对读 沿定义识别 thread_idx_x。高层线程编号最终依赖对硬件寄存器的读取。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="先证明一维编号唯一" ID="ID_cr000000000000000000000101" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L601-L610">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>blockIdx.x × blockDim.x + threadIdx.x 计算前检查能否表示。未知形状时还要检查 Y、Z 轴是否都退化为一维。</p>
                <p>多个 Y 行可能有相同的 X。算术回绕也会把两个线程映到一个位置，两者都会破坏独占写入。</p>
                <p>__internal::checked_axis · thread.rs L601</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L601-L610</p>
                <p>__internal::one_dimensional_launch · thread.rs L613</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L613-L627</p>
                <p>__internal::index_1d · thread.rs L648</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L648-L658</p>
                <p>ThreadIndex&lt;'kernel, IndexSpace&gt;::new · thread.rs L303</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L303-L321</p>
                <p>对读 沿定义识别 thread_idx_x。块内寄存器还需要块号与块宽才能推出全局位置。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="把独占引用推迟到取值时" ID="ID_cr000000000000000000000102" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>get_mut 同时看元素大小、索引有效性和切片长度，满足条件才从裸指针形成独占引用。vecadd 也在成功分支里读取输入。</p>
                <p>线程身份只能解决位置冲突，无法证明另一块输入同样长。仍要用长度关系约束输入。</p>
                <p>DisjointSlice&lt;'a, T, IndexSpace&gt;::get_mut · disjoint.rs L487</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500</p>
                <p>kernels::vecadd · main.rs L41</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L41-L47</p>
                <p>对读 区分索引、互斥和覆盖。拿到一次合法写入资格，仍未证明所有输出都有人写。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="二维坐标到目标再展平" ID="ID_cr000000000000000000000103" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L737-L769">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>动态二维索引携带行和列，访问时用目标自己的行宽先检查列，再折成线性地址。</p>
                <p>若只检查最终偏移，宽 5 的第 0 行第 5 列会撞到第 1 行第 0 列。仓库用两种行宽回归这个场景。</p>
                <p>__internal::index_2d_runtime · thread.rs L737</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L737-L769</p>
                <p>DisjointSlice&lt;'a, T, Runtime2DIndex&gt;::get_mut · disjoint.rs L553</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L583</p>
                <p>tests::witnesses_from_two_row_widths_cannot_alias_one_element · disjoint.rs L710</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L710-L724</p>
                <p>对读 从步长算可达跨度。最终线性偏移合法，无法替代对原始各维坐标的检查。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="为不完整的 warp 留位置" ID="ID_cr000000000000000000000104" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L671-L689">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>warp_index 只给每个 warp 的首个 lane 写入资格。编号还要容纳每块末尾未满的 warp。</p>
                <p>每块 48 线程时，首线程 32 和下一块的 48 若都按全局编号除以 32，会同时得到 1。</p>
                <p>__internal::warp_index · thread.rs L671</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L671-L689</p>
                <p>kernels::find_kernel_warp · lib.rs L765</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L765-L844</p>
                <p>kernels::find_kernel_warp_typed · lib.rs L867</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L867-L939</p>
                <p>kernels::find_tile_impl · lib.rs L532</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L532-L609</p>
                <p>哈希表的键唯一性与线程分组实验</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/hashmap-lab.md</p>
                <p>对读 逐单元核验完整覆盖。线程分组既可能重叠也可能漏项，需要按单元验证。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="切片怎样跨过 ABI？" ID="ID_cr000000000000000000000111" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c2" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>宏从一份签名生成主机借用与打包逻辑，驱动只接收参数表。设备入口序言再按相同次序恢复逻辑参数。</p>
              <p>两端能各自编译通过，仍可能在参数个数、长度单位或别名属性上不一致。检查时要同时打开发送端和接收端。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="从同一签名生成两端" ID="ID_cr000000000000000000000106" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L296-L298">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cuda_module 看到整个内联模块。解析器生成包含设备类型、主机借用、打包方式和启动契约的描述。</p>
                <p>复杂绑定没有稳定的同名变量可供检查。限制参数写法能让生成的检查指向真实参数。</p>
                <p>cuda_module · lib.rs L296</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs#L296-L298</p>
                <p>expand_cuda_module_inner · mod.rs L81</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L81-L459</p>
                <p>cuda_module_kernel · mod.rs L631</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L631-L715</p>
                <p>cuda_module_param_from_typed · model.rs L137</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L137-L174</p>
                <p>cuda_module_host_type · model.rs L176</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L176-L254</p>
                <p>scale_bare · lib.rs L21</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs#L21-L27</p>
                <p>kernels::scale_in_module · lib.rs L36</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/device-only/src/lib.rs#L36-L42</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 从符号建立可达根。过程宏生成的入口身份供后端收集器识别。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="每片传地址和元素数" ID="ID_cr000000000000000000000107" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L230-L246">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>普通切片传设备地址、u64 元素数。两个输入和一个普通 DisjointSlice 共六个槽，零长度仍要给 Rust 一个对齐的非空哨兵。</p>
                <p>1024 个 f32 占 4096 字节。把 4096 放进长度槽会让设备端边界检查错误地放行。</p>
                <p>kernel_slice_device_ptr · launch.rs L230</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L230-L246</p>
                <p>read_only_device_buffer_arg · launch.rs L259</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L259-L267</p>
                <p>writable_device_buffer_arg · launch.rs L283</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L283-L291</p>
                <p>push_kernel_device_slice · launch.rs L301</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L301-L308</p>
                <p>kernels::mixed_grid_constants · main.rs L145</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L145-L168</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 对照声明和写回参数。ABI 适配必须在两端分别清点槽位和方向。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="动态行宽多占一槽" ID="ID_cr000000000000000000000108" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L434-L443">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>动态二维切片在地址、长度之后还有 u32 行宽。宏先按拼写选择打包方式，再用封闭 trait 让 rustc 核实真实类型。</p>
                <p>类型别名可能藏住第三槽。错一次会使后面所有参数错位，甚至读到参数表之外。</p>
                <p>push_kernel_row_width_device_slice · launch.rs L434</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L434-L443</p>
                <p>add_cuda_module_disjoint_abi_bounds · model.rs L387</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L387-L407</p>
                <p>translate_type · types.rs L460</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L460-L1466</p>
                <p>DisjointSlice&lt;'a, T, Runtime2DIndex&gt;::get_mut · disjoint.rs L553</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L583</p>
                <p>对读 分清胖指针与地址空间。动态行宽从宏生成的槽进入实例化后的视图布局。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="先记槽号，提交前再取地址" ID="ID_cr000000000000000000000109" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1303-L1356">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同步宏用局部变量保存实参。异步构造器先存值和槽号，提交时再从最终基址生成指针表，扩容也不会让已记下的槽号失效。</p>
                <p>三个普通值可以占四槽，驱动仍只收三个指针。主机参数表只需撑到驱动读取，设备分配要撑到计算结束。</p>
                <p>cuda_module_arg_marshalling · launchers.rs L1303</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1303-L1356</p>
                <p>push_kernel_device_slice · launch.rs L301</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L301-L308</p>
                <p>KernelArgStorage::push · launch.rs L203</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L203-L259</p>
                <p>KernelArgStorage::with_param_ptrs · launch.rs L265</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L265-L320</p>
                <p>AsyncKernelLaunchBuilder&lt;'a&gt;::retain_buffer · launch.rs L430</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L430-L432</p>
                <p>对读 首轮只消费一次操作。入队过程中先稳定主机参数，再把设备资源留到真正完成。</p>
                <p>对读 先把资源交给提交对象。驱动读取主机参数和设备使用显存有两个不同的结束点。</p>
                <p>三个参数为什么占四个槽</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md#host-launch</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="设备序言还原切片" ID="ID_cr000000000000000000000110" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1043-L1109">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>降低阶段按入口身份和类型分类形参，依次消费扁平槽，把指针、长度和附加字段插回设备函数体期望的结构。</p>
                <p>传输形状相同不保证语义相同。可写切片和受限写视图对优化器可承诺的引用性质仍需分别判断。</p>
                <p>classify_argument_type · lowering.rs L1043</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1043-L1109</p>
                <p>build_entry_prologue · lowering.rs L922</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L922-L1015</p>
                <p>reconstruct_slice · lowering.rs L1122</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1122-L1159</p>
                <p>kernel_reference_param_validities · lowering.rs L419</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L419-L453</p>
                <p>对读 在类型还在时查读写。恢复逻辑结构后仍要保证元素与指针含义一致。</p>
                <p>对读 合流后再拆聚合参数。ABI 入口重建与控制流合流拆分处在不同阶段，聚合值在两处承担的角色也不同。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="网格能覆盖整个输出吗？" ID="ID_cr000000000000000000000117" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c3" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>完整性、边界和独占性需要不同证据。先看主机配置有没有派足线程，再看设备端如何拒绝多出来的线程。</p>
              <p>网格少一块时，所有实际发生的访存都可能合法。没有线程负责的元素会一直保留初值。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="先算足够的线程块" ID="ID_cr000000000000000000000112" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L44-L52">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>for_num_elems 取每块 256 线程，块数向上取整。1025 项需要 5 块，共 1280 个候选位置。</p>
                <p>这个辅助函数不知道内核如何分工。一个线程若处理多项或一个 warp 只写一项，公式都要重推。</p>
                <p>LaunchConfig::for_num_elems · launch.rs L44</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L44-L52</p>
                <p>main · main.rs L54</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L54-L116</p>
                <p>kernels::recurse_sum · main.rs L21</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/src/main.rs#L21-L27</p>
                <p>main · main.rs L30</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/src/main.rs#L30-L51</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 给分区规定覆盖权限。存在尾块时，覆盖要求决定网格应向上取整还是只处理前缀。</p>
                <p>对读 驻留线程块轮转领取工作。一个驻留线程块可承担多项工作，此时不能照搬一维网格公式。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="把不变条件放进准备阶段" ID="ID_cr000000000000000000000113" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L573-L579">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>声明启动契约后可准备绑定内核身份的配置。静态限制先检查，再核对设备、函数和动态共享内存限制。</p>
                <p>准备阶段能复用几何检查，无法预先知道下一次调用用的是哪条流、哪组切片。</p>
                <p>generate_cuda_module_launch_method · launchers.rs L573</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L573-L579</p>
                <p>PreparedLaunch&lt;C&gt;::__prepare · launch.rs L899</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L899-L1043</p>
                <p>generate_cuda_module_prepared_launch_method · launchers.rs L630</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L630-L715</p>
                <p>generate_cuda_module_launch_contract_impl · launchers.rs L189</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L189-L286</p>
                <p>verify_entry_geometry · main.rs L696</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L696-L729</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 装载成功仍要校验实参。复用准备结果以后，本次实参仍要重新校验。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="每次再验证输入关系" ID="ID_cr000000000000000000000114" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L714-L792">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生成的 requires 在打包前判断实际参数关系。独立 sum_pairs 实验对两个输入都要求长度至少等于输出。</p>
                <p>长度足够不推出线程数足够。写全覆盖有专门检查，普通长度条件不会隐式生成它。</p>
                <p>generate_requires_checks · contract.rs L714</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L714-L792</p>
                <p>generate_cuda_module_prepared_launch_method · launchers.rs L630</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L630-L715</p>
                <p>kernels::strided_scale · main.rs L183</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L183-L191</p>
                <p>verify_launch_contract_ptx · main.rs L534</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L534-L671</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>复现实验代码</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/lab/experiment.md</p>
                <p>对读 区分索引、互斥和覆盖。主机的大小关系是设备证明可以使用的一部分前提。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="让尾部线程安全退出" ID="ID_cr000000000000000000000115" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L41-L47">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>vecadd 在 get_mut 成功后才读 a[i] 和 b[i]。按一维一线程一项计算，1280 个线程里有 255 个落在输出之外。</p>
                <p>若把输入读取提到判断前面，输出写保护仍在，多发的线程却可能越界读输入。带块屏障的算法还需另查控制流。</p>
                <p>kernels::vecadd · main.rs L41</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L41-L47</p>
                <p>DisjointSlice&lt;'a, T, IndexSpace&gt;::get_mut · disjoint.rs L487</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500</p>
                <p>sync_threads · thread.rs L1146</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L1146-L1149</p>
                <p>kernels::insert_kernel_dedup · lib.rs L298</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L298-L336</p>
                <p>GpuSwissMap::insert_bulk_dedup · lib.rs L1162</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L1162-L1188</p>
                <p>main · bench.rs L263</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L263-L614</p>
                <p>哈希表的键唯一性与线程分组实验</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/hashmap-lab.md</p>
                <p>对读 分块只改变坐标层次。完整块和短尾分别处理是跨模型的共同问题。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="用哨兵检查没有发生的写" ID="ID_cr000000000000000000000116" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L54-L116">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>在 5070 Laptop 上把输出预填为 −1。独立 sum_pairs 实验用 4 × 256 线程计算 1025 项，末项仍为 −1，5 块时变为 3072。</p>
                <p>两种执行都可以没有 memcheck 报错。验证输出要检查期望值，不能只看驱动提交和内存检查结果。</p>
                <p>main · main.rs L54</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs#L54-L116</p>
                <p>5070 实机结果</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/lab/evidence.md</p>
                <p>复现实验代码</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/lab/experiment.md</p>
                <p>对读 漏一个位置也能零报错。同一实验从算法覆盖和设备观测两个角度阅读。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="编译器与优化" ID="ID_cr000000000000000000000138" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>把 Rust 里的语义尽可能保留到最后一个需要它的检查点。每次降低前先找出下一层将看不见的事实。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="设备函数从哪里来？" ID="ID_cr000000000000000000000125" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d1" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>rustc 后端沿设备入口收集实例化后真正可达的函数。主机部分仍交给原生 LLVM 后端，两路在对象文件阶段汇合。</p>
              <p>把整个宿主依赖图直接交给设备编译会引入许多 GPU 无法执行的分支。只收集本地 kernel 又可能漏掉对外导出的设备函数。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="让宿主与设备共用前端" ID="ID_cr000000000000000000000120" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1474-L1487">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>插件创建 CUDA 后端并保存宿主 LLVM 后端。共用分析结果可共享类型信息，设备编译只处理筛选后的实例。</p>
                <p>前端已按宿主决定指针宽度和字节序。此路径拒绝 32 位和大端宿主，以免同一字段被两套布局解释。</p>
                <p>__rustc_codegen_backend · lib.rs L1474</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1474-L1487</p>
                <p>CodegenBackend for CudaCodegenBackend::codegen_crate · lib.rs L629</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L629-L963</p>
                <p>CodegenBackend for CudaCodegenBackend::join_codegen · lib.rs L965</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L965-L997</p>
                <p>CodegenBackend for CudaCodegenBackend::link · lib.rs L999</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L999-L1009</p>
                <p>host_target_supported · lib.rs L1497</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1497-L1515</p>
                <p>对读 用普通对象携带设备包。两套代码生成结果最终通过宿主链接器汇合。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="从符号建立可达根" ID="ID_cr000000000000000000000121" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L323-L363">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>过程宏为入口制作保留名字，收集器跨代码生成单元找根并补入导出包装器。可从主机启动与可被设备调用是两种身份。</p>
                <p>仅循本 crate 的调用边遍历，可能把供外部调用的实现当死代码丢掉。</p>
                <p>generate_simple_kernel · codegen.rs L323</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L323-L363</p>
                <p>kernel_symbol · lib.rs L249</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L249-L251</p>
                <p>device_symbol · lib.rs L262</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L262-L264</p>
                <p>device_export_symbol · lib.rs L275</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L275-L277</p>
                <p>collect_device_functions · collector.rs L1224</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1448</p>
                <p>对读 从同一签名生成两端。过程宏生成的入口身份供后端收集器识别。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="按具体实例稳定排序" ID="ID_cr000000000000000000000122" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L400-L462">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>泛型入口按实例计算名字，排序还要看定义路径、父级实参和闭包的消歧信息。</p>
                <p>同一行列显示的多个闭包可能是不同实例。只按显示文本排序会受构建元数据或遍历次序影响。</p>
                <p>generate_generic_cuda_kernel_impl · codegen.rs L400</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L400-L462</p>
                <p>compute_kernel_export_name · collector.rs L436</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L436-L452</p>
                <p>structural_instance_key · collector.rs L1486</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1486-L1491</p>
                <p>tests::closure_generic_kernel_roots_ignore_metadata · collector.rs L3608</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L3608-L3638</p>
                <p>specialization_names · main.rs L42</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/src/main.rs#L42-L49</p>
                <p>verify_generated_ptx · main.rs L51</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_kernel/src/main.rs#L51-L90</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 让导出声明与实现同源。身份唯一和有序输出在泛型实例与跨模型导出中都重要。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="只遍历可达的设备分支" ID="ID_cr000000000000000000000123" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1838">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>收集器取优化 MIR，检查宿主专属操作，按实例化后的可达块继续。crate 过滤还会看定义归属。</p>
                <p>显示路径含 std 的重导出可能来自 core。按字符串过滤会误拒合法依赖，遍历死分支也会引入假错误。</p>
                <p>DeviceCollector&lt;'tcx&gt;::collect · collector.rs L1730</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1838</p>
                <p>DeviceCollector&lt;'tcx&gt;::should_collect_from_crate · collector.rs L2640</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L2640-L2758</p>
                <p>DeviceCollector&lt;'tcx&gt;::is_generated_intrinsic_placeholder_or_report_mismatch · collector.rs L2917</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L2917-L2942</p>
                <p>apply · lib.rs L28</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/helper-lib/src/lib.rs#L28-L30</p>
                <p>kernels::gated_double · main.rs L33</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/extern_crate_closure/src/main.rs#L33-L44</p>
                <p>rec1 · lib.rs L9</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_recursion/reprolib/src/lib.rs#L9-L14</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 注册后沿依赖恢复程序。两种前端都要找对依赖集合，依赖单位各有不同。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="跨过 rustc 依赖边界" ID="ID_cr000000000000000000000124" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L923-L1365">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>generate_device_code 把具体实例、可达边和可选调试信息转到 rustc_public，再由导入器按模块交给共享后端。</p>
                <p>每次转换都要传递足够信息。缺失可达边或特殊类型信息，后端就得猜测前端已经知道的事实。</p>
                <p>generate_device_code · device_codegen.rs L923</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L923-L1365</p>
                <p>run_pipeline · pipeline.rs L552</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L552-L750</p>
                <p>compile_translated_module · pipeline.rs L249</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L249-L816</p>
                <p>device_mono_reachability · collector.rs L201</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L201-L219</p>
                <p>lock_pipeline_output · pipeline.rs L855</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L855-L926</p>
                <p>tests::lock_pipeline_output_is_reentrant_and_serializes_threads · pipeline.rs L1915</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L1915-L1972</p>
                <p>tests::lock_pipeline_output_serializes_child_process · pipeline.rs L1975</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L1975-L2032</p>
                <p>对读 独立编译出 IR 与启动规则。把可独立测试的中间表示与特定的前端上下文分开。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="内存何时能变成 SSA？" ID="ID_cr000000000000000000000131" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d2" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先证明内存槽的行为可以由值流表达，再把读写改成到达定义。经过合流点时用块参数携带不同路径的值。</p>
              <p>未知别名、第二次写或 volatile 访问都会改变推理前提。消除一次真实读取可能改变程序的可观察行为。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="先还原可达控制流" ID="ID_cr000000000000000000000126" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L2201-L2872">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>translate_body 先检查块和可达边，再扫描配置和类型。translate_block 依次处理语句、终结指令，特定不可返回的 panic 块收束为陷阱。</p>
                <p>死分支连地址空间推断都可能干扰。对错误路径的简化也不能套用到仍有可观察工作的块。</p>
                <p>translate_body · body.rs L2201</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L2201-L2872</p>
                <p>translate_block · block.rs L57</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L57-L131</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="证明只读再提取字段" ID="ID_cr000000000000000000000127" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L298">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>准备流水线先规范化可证明只读的聚合参数访问，把字段投影改成值提取，让后续 mem2reg 看见直接槽访问。</p>
                <p>多一次写就可能让初值过期。对应负例要求整个候选槽退出这项优化。</p>
                <p>prepare_mir_module · prep.rs L79</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L298</p>
                <p>canonicalize_read_only_aggregate_arguments · scalarize_borrowed_aggregate_reads.rs L129</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L129-L158</p>
                <p>tests::additional_store_rejects_the_entire_slot · scalarize_borrowed_aggregate_reads.rs L1281</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L1281-L1289</p>
                <p>对读 用差分检查优化前后。同一项优化既要检查可成功情形，又要检查必须放弃的反例。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="逐个认定可提升操作" ID="ID_cr000000000000000000000128" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L311-L321">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>load 和 store 通过 PromotableOpInterface 报告自己是否直接且非 volatile 地访问候选槽。</p>
                <p>间接地址和必须真实发生的读写无法只靠前一个值替代。优化要在不确定时放弃。</p>
                <p>PromotableOpInterface for MirStoreOp::promotion_kind · memory.rs L311</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L311-L321</p>
                <p>PromotableOpInterface for MirLoadOp::promotion_kind · memory.rs L669</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L669-L679</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="用到达定义替换读取" ID="ID_cr000000000000000000000129" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L681-L704">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>可提升的读取使用当前路径的 SSA 定义，必要时来自块参数。转换还尝试在原位置留下调试值。</p>
                <p>局部变量的内存槽消失后，调试者仍关心原始变量。优化和可调试性需要一起考虑。</p>
                <p>PromotableOpInterface for MirLoadOp::promote · memory.rs L681</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L681-L704</p>
                <p>prepare_mir_module · prep.rs L79</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L298</p>
                <p>对读 隔离 Windows 输出路径。优化后的调试信息还要经得起实际汇编器校验。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="合流后再拆聚合参数" ID="ID_cr000000000000000000000130" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L80-L98">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>降到 LLVM 后把聚合块参数拆成多个标量，避免合流处只剩一个大结构体 PHI。</p>
                <p>这时普通内存槽已消失，依赖栈槽的 SROA 可能找不到对象。代价是更多参数和转换工作。</p>
                <p>scalarize_aggregate_block_args · scalarize_block_args.rs L80</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L80-L98</p>
                <p>lower_mir_to_llvm_with_options · lib.rs L386</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457</p>
                <p>对读 设备序言还原切片。ABI 入口重建与控制流合流拆分处在不同阶段，聚合值在两处承担的角色也不同。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="哪些语义必须提前查？" ID="ID_cr000000000000000000000137" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d3" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>MIR 仍区分指针来源、元素类型、可变性和地址空间。降低时部分差异会消失，检查和传播要抢在擦除之前完成。</p>
              <p>等看到 LLVM 里的相同指针表示，再追问它原来是否拥有独占借用、指向哪个元素，证据可能已经消失。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="分清胖指针与地址空间" ID="ID_cr000000000000000000000132" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L327-L405">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>翻译器区分字符串、切片和共享数组指针，按实例化字段恢复受限视图。线程作用域已由 Rust 校验，进入 IR 可以更紧凑。</p>
                <p>把字符串只当地址会丢长度。共享内存地址如果被误作普通指针，后续转换也无法凭空恢复。</p>
                <p>translate_pointer_like · types.rs L327</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L327-L405</p>
                <p>translate_type · types.rs L460</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L460-L1466</p>
                <p>convert_func · lowering.rs L214</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L214-L364</p>
                <p>kernel_reference_param_validities · lowering.rs L419</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L419-L453</p>
                <p>kernel_parameter_layout · lowering.rs L482</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L482-L534</p>
                <p>kernel_grid_constant_params · lowering.rs L647</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L647-L741</p>
                <p>build_entry_prologue · lowering.rs L922</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L922-L1015</p>
                <p>classify_argument_type · lowering.rs L1043</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1043-L1109</p>
                <p>reconstruct_slice · lowering.rs L1122</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1122-L1159</p>
                <p>kernels::mixed_abi · main.rs L69</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L69-L83</p>
                <p>kernels::grid_constant_read · main.rs L91</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L91-L100</p>
                <p>kernels::generic_grid_constant · main.rs L110</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L110-L119</p>
                <p>kernels::ordinary_calls_generic · main.rs L131</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L131-L133</p>
                <p>kernels::mixed_grid_constants · main.rs L145</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L145-L168</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 动态行宽多占一槽。动态行宽从宏生成的槽进入实例化后的视图布局。</p>
                <p>对读 把计划写进类型。高层布局角色在部分编译阶段可以有更紧凑的运行时表示。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="在类型还在时查读写" ID="ID_cr000000000000000000000133" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L285-L306">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>MIR 的 load 核对结果与被指向元素类型，store 核对写入值类型。指针偏移不能随意换元素、可变性或地址空间。</p>
                <p>到只剩地址空间的阶段才查，就需要额外保存一份元素类型来源。</p>
                <p>Verify for MirStoreOp::verify · memory.rs L285</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L285-L306</p>
                <p>Verify for MirLoadOp::verify · memory.rs L643</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L643-L664</p>
                <p>Verify for MirPtrOffsetOp::verify · memory.rs L954</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L954-L1018</p>
                <p>对读 重解释要检查位模式。字节层的有效值与 MIR 中的元素类型都是指针无法单独说明的条件。</p>
                <p>对读 设备序言还原切片。恢复逻辑结构后仍要保证元素与指针含义一致。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="禁止凭空造强引用" ID="ID_cr000000000000000000000134" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/verification.rs#L25-L45">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>检查器递归追查指针生产者，阻止通用常量偷偷携带 MIR 指针。通用重解释允许保持种类或弱化为 Erased。</p>
                <p>已遗忘的唯一性不能靠一次类型转换恢复。否则后端会基于没有证据的别名保证优化。</p>
                <p>verify_pointer_kind_producers · verification.rs L25</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/verification.rs#L25-L45</p>
                <p>MirPointerKind::can_retype_generically_to · types.rs L261</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L261-L263</p>
                <p>verify_operation · verify.rs L23</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/verify.rs#L23-L54</p>
                <p>对读 跨操作核对来源和顺序。相同底层类型未必能证明值来自正确的对象。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="不要扩大指针偏移承诺" ID="ID_cr000000000000000000000135" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L941-L950">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>lowering 从 MIR 结果类型确定元素步长。允许回绕的偏移要显式关闭 inbounds，测试再检查 LLVM GEP。</p>
                <p>标记过强会把一个本来允许的操作变成优化器可假定不会发生的情况。只核对地址数值找不到问题。</p>
                <p>MirPtrOffsetOp::is_inbounds · memory.rs L941</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L941-L950</p>
                <p>convert_ptr_offset · access.rs L272</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs#L272-L316</p>
                <p>convert_wrapping_ptr_offset_lowers_to_non_inbounds_gep · access.rs L445</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/access.rs#L445-L475</p>
                <p>emit_arith_offset · memory.rs L307</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs#L307-L400</p>
                <p>对读 所有证明成功后再删断言。删除检查或强化假设之前都需要能回查的证明条件。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="跨函数传播后再导出" ID="ID_cr000000000000000000000136" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>降低前沿调用图传播动态共享内存对齐等条件，导出时建立符号和外部声明索引，写出目标、布局及函数。</p>
                <p>只看入口本身会忽略深层辅助函数需要的对齐。阶段验证和导出文本比对有助于缩小首次出错的位置。</p>
                <p>lower_mir_to_llvm_with_options · lib.rs L386</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs#L386-L457</p>
                <p>propagate_kernel_dynamic_shared_alignments · lowering.rs L81</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L81-L119</p>
                <p>propagate_alignments_through_call_graph · lowering.rs L147</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L147-L176</p>
                <p>verify_operation · verify.rs L23</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/verify.rs#L23-L54</p>
                <p>export_module_with_externs_impl · module.rs L570</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L570-L752</p>
                <p>export_llvm_ir · export.rs L270</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L270-L283</p>
                <p>cross_crate_probe · lib.rs L55</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/shared_memory_helper/helper-lib/src/lib.rs#L55-L57</p>
                <p>kernels::bin_pool_addr · main.rs L87</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/src/main.rs#L87-L92</p>
                <p>convert_extern_shared_dc · extern_shared.rs L52</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L52-L123</p>
                <p>get_or_create_extern_shared_global · extern_shared.rs L135</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L135-L213</p>
                <p>compute_max_dynamic_smem_alignment · lowering.rs L1282</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lowering.rs#L1282-L1334</p>
                <p>module_namespaced_symbol · context.rs L70</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L70-L75</p>
                <p>verify_launch_contract_ptx · main.rs L534</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L534-L671</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 在变换前后复核需求。转换可能引入指令或消掉表面调用，导出前后都要留意。</p>
                <p>对读 把观测语义落实到指令。语义化事件在导出前转化为可发出的指令与元数据。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="cuTile 即时编译" ID="ID_cr000000000000000000000158" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>把工作单位提高到张量分区。宏保存程序，运行时结合实际布局做特化，编译器把没能静态证明的条件交回启动器或设备。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="一段代码由谁解释？" ID="ID_cr000000000000000000000145" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e1" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>rustc 处理主机包装和类型分派。宏另存可重建的模块表示，运行期编译器据此解析设备程序、推断类型并生成 Tile IR。</p>
              <p>若只保留展开后的主机函数，JIT 到拿到具体形状时已看不到原来的 DSL 结构和跨模块调用。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="宏从一份模块分出两路" ID="ID_cr000000000000000000000140" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L132-L134">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>module 递归处理项目。module_inner 既产出主机代码，也保留可重建的模块 AST、正文和源码位置。</p>
                <p>取不到原文时只能退回 token 字符串，注释等信息可能丢失。单模块摘要还看不见依赖模块变化。</p>
                <p>module · lib.rs L132</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs#L132-L134</p>
                <p>module · _module.rs L198</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L198-L223</p>
                <p>process_items · _module.rs L242</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L242-L350</p>
                <p>module_inner · _module.rs L353</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L353-L444</p>
                <p>emit_module_ast_self_and_registry_entry · _module.rs L1173</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1173-L1217</p>
                <p>对读 让导出声明与实现同源。宏同时保存可调用代码与另一端能读懂的描述。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="注册后沿依赖恢复程序" ID="ID_cr000000000000000000000141" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1227-L1279">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>宏把绝对模块路径和 AST 构造函数放到链接期注册表。JIT 从 kernel 出发沿 use 扩展，按注册键与真实模块路径分别去重。</p>
                <p>同一实现可能经过多个名字重导出。依赖公开名字做唯一标识会重复收集，或使路径变化影响解析。</p>
                <p>emit_ast_self_and_registry · _module.rs L1227</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L1227-L1279</p>
                <p>CUDATileModules::from_kernel · _module.rs L356</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_module.rs#L356-L456</p>
                <p>对读 只遍历可达的设备分支。两种前端都要找对依赖集合，依赖单位各有不同。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="从入口签名生成启动器" ID="ID_cr000000000000000000000142" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L661-L734">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先规范化别名，验证参数，再推导启动器应存储、封送和归还哪些参数。Tensor 与映射分区采用不同传参规则。</p>
                <p>只读、可写与封装访问权的包装器承担不同约束。统一按值搬走所有 Tensor 会丢失这层区别。</p>
                <p>function · _module.rs L661</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L661-L734</p>
                <p>validate_entry_point_parameters · validate_dsl_syntax.rs L106</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/validate_dsl_syntax.rs#L106-L155</p>
                <p>kernel_launcher · _module.rs L863</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/_module.rs#L863-L1111</p>
                <p>generate_kernel_launcher · kernel_launcher_generator.rs L502</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L502-L1344</p>
                <p>get_tensor_code · kernel_launcher_generator.rs L1745</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L1745-L1936</p>
                <p>对读 组合器在同流串接。上游传给下游的是张量或缓冲句柄，数值可能还没有写好。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="让推断和改写认同一处调用" ID="ID_cr000000000000000000000143" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs#L28-L31">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>给表达式编号，结合具体泛型推断类型，再依据选中的实现改写适用的分派调用。宿主侧还有按秩生成的辅助 trait。</p>
                <p>只按同名函数替换会误选实现。多个独立的秩参数也会让生成的组合数量增长。</p>
                <p>assign_expr_ids · node_ids.rs L28</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs#L28-L31</p>
                <p>infer_function · type_inference.rs L402</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs#L402-L433</p>
                <p>lower_function · typed_dispatch_lowering.rs L79</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs#L79-L84</p>
                <p>emit_shadow_dispatch · shadow_dispatch.rs L82</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/shadow_dispatch.rs#L82-L104</p>
                <p>对读 沿定义识别 thread_idx_x。同名调用必须结合具体实现身份才能决定如何降低。</p>
                <p>对读 在调用点补输出与令牌。调用分派和参数方向需要把调用点与声明对应起来。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="独立编译出 IR 与启动规则" ID="ID_cr000000000000000000000144" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L263-L265">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>前端 KernelCompiler 能在没有驱动时导出模块、检查统计与启动条件。提供目标能力后可在编译阶段筛掉不支持的操作。</p>
                <p>这只检查前端及目标约束。汇编器能否接受字节码、驱动能否加载以及数值正确性仍要另外验证。</p>
                <p>KernelCompiler&lt;F&gt;::compile · compile_api.rs L263</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L263-L265</p>
                <p>KernelCompiler&lt;F&gt;::compile_resolved · compile_api.rs L277</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L277-L332</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::compile · _function.rs L1009</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1009-L1041</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::compile_entry_function · _function.rs L1168</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1168-L1318</p>
                <p>对读 跨过 rustc 依赖边界。把可独立测试的中间表示与特定的前端上下文分开。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="形状和边界何时确定？" ID="ID_cr000000000000000000000151" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e2" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>布局描述哪些地址可达，分区定义允许处理的块。编译器从静态推断开始，将能外提的约束交给启动器，其余按策略留下设备检查。</p>
              <p>只看逻辑元素数可能低估存储跨度。只看总块数又会漏掉某一个维度上多出来的工作。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="从步长算可达跨度" ID="ID_cr000000000000000000000146" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L989-L1016">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>形状 [2,3]、步长 [5,1] 只有 6 个位置，最大偏移为 7，需要能访问 8 个元素的跨度。换成连续视图前还要验证连续性和总字节数。</p>
                <p>逻辑大小不能直接作为外部指针需要担保的存储范围。忽略洞会把行间距当成有效数据。</p>
                <p>addressable_bytes · tensor.rs L989</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L989-L1016</p>
                <p>validate_view_shape_for · tensor.rs L963</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L963-L981</p>
                <p>对读 二维坐标到目标再展平。最终线性偏移合法，无法替代对原始各维坐标的检查。</p>
                <p>对读 区分 size 与 cosize。逻辑计数与物理跨度的区别同时出现在 Tensor 与 Layout。</p>
                <p>对读 用组合串联两次映射。复合布局同样需要追踪实际可达偏移。</p>
                <p>对读 形状解码，步长寻址。逻辑位置转成偏移后才能判断外部存储需要多大。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="偏移后重新计算对齐" ID="ID_cr000000000000000000000147" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1656-L1673">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>切片累计 offset_bytes。重新 view 时用基址加实际偏移计算对齐、整除和步长提示，交给 JIT。</p>
                <p>基址 16 字节对齐，偏移 4 字节后就不能沿用原承诺。仓库同时查提示值和真实宽块复制。</p>
                <p>TensorView&lt;'a, T&gt;::view · tensor.rs L1656</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1656-L1673</p>
                <p>TensorView&lt;'a, T&gt;::slice · tensor.rs L1679</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1679-L1708</p>
                <p>compute_spec · specialization.rs L152</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L152-L187</p>
                <p>view_of_offset_slice_keeps_measured_alignment · tensor_views.rs L280</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L280-L296</p>
                <p>view_of_offset_slice_launches_with_wide_tiles · tensor_views.rs L299</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/tensor_views.rs#L299-L318</p>
                <p>DivHint::from_ptr · specialization.rs L62</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L62-L67</p>
                <p>tests::sliced_meta_spec_matches_real_across_offsets · specialization_tests.rs L275</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L275-L288</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 切片共享分配身份。两种切片都移动可见起点，一侧关心访问身份，另一侧还要重新评估对齐。</p>
                <p>对读 按实际字节验证复制单元。真实起点对齐会影响是否可以做宽复制。</p>
                <p>对读 重排使用相对偏移。偏移的单位和基准点一起决定后续对齐判断。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="给分区规定覆盖权限" ID="ID_cr000000000000000000000148" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1360-L1365">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>可写分区要求底层唯一。1025 项按 128 分块得到 9 块。Exact 要求逐轴精确覆盖，AtMost 允许前缀，只有上界时启动器拒绝猜测。</p>
                <p>取得最外层 Tensor 的所有权，底下仍可能有别的视图。块数相同的两种分区也可以有不同的覆盖要求。</p>
                <p>Tensor&lt;T&gt;::assert_unique_storage · tensor.rs L1360</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1360-L1365</p>
                <p>IntoPartition for Tensor&lt;T&gt;::partition · tensor.rs L1789</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1789-L1799</p>
                <p>TryPartition&lt;T&gt; for Arc&lt;Tensor&lt;T&gt;&gt;::try_partition · tensor.rs L1878</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1878-L1893</p>
                <p>partition_launch_grid · tensor.rs L916</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L916-L954</p>
                <p>KernelOutputStored&lt;T&gt; for Partition&lt;Tensor&lt;T&gt;&gt;::grid_bound · tensor.rs L2111</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2111-L2118</p>
                <p>infer_launch_grid · tile_kernel.rs L1430</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1430-L1459</p>
                <p>对读 回放时重新获取访问。可写分区仍需在回放时重新申请当前流上的访问。</p>
                <p>对读 先算足够的线程块。存在尾块时，覆盖要求决定网格应向上取整还是只处理前缀。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="用视图边界约束网格" ID="ID_cr000000000000000000000149" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L129-L150">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>对能识别为单个块号的索引，编译器把实际块数不超过目标轴分片数写成待验证的条件。启动器拿本次网格和尺寸来核对。</p>
                <p>块号小于网格尺寸，仍可能越过当前视图。视图只有两片时，四块网格中的块号 3 不能直接拿来作片号。</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::form_axis_goals · goals.rs L129</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L129-L150</p>
                <p>fold_static · goals.rs L102</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L102-L115</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::discharge_by_block_id_axiom · goals.rs L239</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/goals.rs#L239-L282</p>
                <p>validate_grid_bounds · tile_kernel.rs L1278</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1278-L1304</p>
                <p>validate_launch_checks · tile_kernel.rs L1346</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1346-L1356</p>
                <p>launch_checks_are_enforced_at_launch · differential_placement.rs L690</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L690-L701</p>
                <p>对读 用差分检查优化前后。编译器生成的条件要用运行时拒绝测试闭环验证。</p>
                <p>从块数推到视图的分片数</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md#host-predicates</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="安排剩余检查的位置" ID="ID_cr000000000000000000000150" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L78-L250">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>普通访问把残余检查放在安全的循环前置位置或访问点。有界分区缺乏证明时直接报错，严格策略也能禁止设备内检查。</p>
                <p>含 continue 的循环可能根本不访问某个极端坐标。把检查无条件外提，就会改变哪些程序能正常结束。</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::compile_check_partition_access · mod.rs L78</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L78-L250</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::compile_check_bounded_partition_access · mod.rs L258</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L258-L401</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::classify_hoist · placement.rs L97</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L97-L254</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::place_residual_check · placement.rs L331</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L331-L654</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::deny_residual_check · _function.rs L480</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L480-L497</p>
                <p>placement_is_outcome_refining · differential_placement.rs L604</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L604-L665</p>
                <p>对读 用差分检查优化前后。外提检查的效果应通过逐次检查版本对照。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="命中缓存还要查什么？" ID="ID_cr000000000000000000000157" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e3" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>启动点记最近一次特化，进程缓存去重并发编译，可选磁盘缓存保存设备产物。它们复用的对象和有效范围不同。</p>
              <p>命中了二进制并不等于本次实参已获批准。特化键、产物完整性和当前网格要分别判断。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="用实际条件确定特化" ID="ID_cr000000000000000000000152" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>设备、泛型、步长、对齐提示、选项和工具链参与匹配，链接库沿用同一份解析快照。不同地址可有相同提示。</p>
                <p>每个地址都生一份代码会抑制复用。反过来若忽略对齐或外部库变化，旧代码可能带着失效前提运行。</p>
                <p>_specialization_from_context · tile_kernel.rs L383</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433</p>
                <p>compute_spec · specialization.rs L152</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L152-L187</p>
                <p>TileKernel::jit_compile · tile_kernel.rs L1547</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1547-L1576</p>
                <p>resolve_tile_libraries · tile_library.rs L247</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308</p>
                <p>TileLibrarySnapshot::unchanged · tile_library.rs L440</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L440-L442</p>
                <p>tests::stride_div_is_in_elements_not_bytes · specialization_tests.rs L107</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L107-L132</p>
                <p>tests::base_ptr_div_is_in_bytes · specialization_tests.rs L135</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization_tests.rs#L135-L168</p>
                <p>FileStamp::of · tile_library.rs L153</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L153-L170</p>
                <p>FileStamp::settled · tile_library.rs L174</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184</p>
                <p>hash_file · tile_library.rs L198</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235</p>
                <p>a_rebuilt_library_recompiles_through_a_hot_launch_site · static_tilelib.rs L784</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L784-L833</p>
                <p>Rust 设备函数与 Tile 库实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md</p>
                <p>对读 分开冷启动和热缓存。特化键决定预热对之后的哪个请求有效。</p>
                <p>对读 在固定实现和按需生成间选。按请求生成实现时，缓存需要看见影响特化的依赖。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="启动点和进程分层查找" ID="ID_cr000000000000000000000153" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>启动点只留最近一次函数与校验器，进程级按完整键共享初始化槽，失败允许重试。清理缓存时推进世代使启动点失效。</p>
                <p>两个特化来回切换会让最近一次缓存频繁失效。清理之前还要由调用者确认相关流空闲。</p>
                <p>LaunchSite::get · tile_kernel.rs L521</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546</p>
                <p>LaunchSite::store · tile_kernel.rs L549</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L549-L553</p>
                <p>compile_for_launch_site · tile_kernel.rs L1132</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252</p>
                <p>bump_kernel_cache_epoch · tile_kernel.rs L618</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L618-L620</p>
                <p>clear_kernel_cache · tile_kernel.rs L647</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L647-L649</p>
                <p>alternating_specializations_through_one_site_stay_correct · launch_site.rs L43</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L43-L57</p>
                <p>cache_eviction_invalidates_hot_launch_sites · launch_site.rs L60</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L60-L91</p>
                <p>Registry&lt;K, V&gt;::compile · compilation_flights.rs L132</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L132-L228</p>
                <p>concurrent_preparations_and_normal_launch_share_one_backend_compile::Drop for DisableStore::drop · pipeline_preparation.rs L78</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L78-L80</p>
                <p>set_default_tile_libraries · tile_library.rs L87</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L87-L91</p>
                <p>TileLibraryStamps::unchanged · tile_library.rs L376</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L376-L380</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>Rust 设备函数与 Tile 库实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md</p>
                <p>对读 分离提交与等待开销。启动点评估和查缓存也会占用主机提交时间。</p>
                <p>对读 缓存驱动加载结果。两种缓存的失败处理恰好不同，观察重试时先问缓存里存的是结果还是成功值。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="序列化前协商能力" ID="ID_cr000000000000000000000154" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs#L48-L108">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先核对工具支持的字节码版本、目标架构与所需操作，再检查支配关系和块内编号。输出的版本与字节一起进入后续处理。</p>
                <p>工具存在不代表该版本和目标可用。IR 的引用可见性正确，也仍可能因写入时编号不一致而失效。</p>
                <p>negotiate_bytecode_version · toolchain.rs L48</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs#L48-L108</p>
                <p>TargetCapabilities::validate_module · capabilities.rs L143</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L143-L187</p>
                <p>serialize_tile_ir_bytecode_for_version · cuda_tile_runtime_utils.rs L595</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L595-L633</p>
                <p>Module::verify_dominance · module.rs L226</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L226-L248</p>
                <p>Module::verify_bytecode_indices · module.rs L341</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L341-L384</p>
                <p>write_bytecode_version · writer.rs L44</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs#L44-L136</p>
                <p>对读 联合检查架构和 PTX。字节码格式版本和目标硬件能力需要分别检查。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="持久化按实际输入复用" ID="ID_cr000000000000000000000155" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L234-L258">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>可选磁盘缓存依据字节码、目标、编译选项、汇编器指纹和实际链接库生成键，校验条目后复用。未配置持久存储时直接编译。</p>
                <p>算键本身可能先要生成字节码。库若在链接期间变化，跳过写缓存可避免用旧条件发布新结果。</p>
                <p>KernelCompiler&lt;F&gt;::l2_cache_key · compile_api.rs L234</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L234-L258</p>
                <p>l2_key · jit_cache.rs L738</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L738-L765</p>
                <p>decode_entry · jit_cache.rs L856</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L856-L894</p>
                <p>compile_bytecode_cached_at_controlled · cuda_tile_runtime_utils.rs L1013</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1013-L1112</p>
                <p>main · jit_disk_cache.rs L34</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/jit_disk_cache.rs#L34-L74</p>
                <p>tests::dependencies_and_settings_are_key_material · tile_library.rs L491</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L491-L510</p>
                <p>tests::stamps_notice_a_rebuilt_library · tile_library.rs L550</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L550-L562</p>
                <p>Specialization&lt;F&gt;::l2_cache_key · tile_kernel.rs L336</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L336-L371</p>
                <p>encode_entry · jit_cache.rs L824</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L824-L850</p>
                <p>l2_cache_key_matches_the_runtime_key_with_a_tile_library · static_tilelib.rs L712</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L712-L740</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>Rust 设备函数与 Tile 库实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md</p>
                <p>对读 明确交给哪一套工具。磁盘产物的身份必须包含外部编译和链接输入。</p>
                <p>对读 留下尚待解析的引用。外部符号未解析完之前就持久化，需要清楚缓存了哪个阶段。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="装载成功仍要校验实参" ID="ID_cr000000000000000000000156" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L803-L925">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>驱动若拒绝命中的 cubin，按原键清条目并绕过缓存重编译。所有路径汇合后都核对本次网格及转交的启动条件。</p>
                <p>文件校验、驱动加载和跨张量形状检查各自能独立失败。可复用的是校验器，每次的判断结果要重算。</p>
                <p>compile_kernel_binary · tile_kernel.rs L803</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L803-L925</p>
                <p>load_kernel_binary · tile_kernel.rs L928</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L928-L1034</p>
                <p>generate_kernel_launcher · kernel_launcher_generator.rs L502</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L502-L1344</p>
                <p>validate_grid_bounds · tile_kernel.rs L1278</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1278-L1304</p>
                <p>validate_launch_checks · tile_kernel.rs L1346</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1346-L1356</p>
                <p>evaluate_launch_check · tile_kernel.rs L1363</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1363-L1418</p>
                <p>PreparedKernel::install · preparation.rs L167</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L167-L204</p>
                <p>prepared_binary_preserves_hoisted_launch_checks_on_cache_hits · pipeline_preparation.rs L216</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L216-L253</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 把不变条件放进准备阶段。复用准备结果以后，本次实参仍要重新校验。</p>
                <p>对读 先定位包再分派格式。缓存取回的是候选产物，实际装载仍可能失败。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="CuTe 布局" ID="ID_cr000000000000000000000178" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>从坐标出发，依次推导元素地址、线程归属和流水线时序。这里读的是本仓库的 CuTe 预览实现。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="坐标怎样变成地址？" ID="ID_cr000000000000000000000165" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f1" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>布局把逻辑坐标映到偏移。切块与组合重新组织映射，只有执行 load、store 或复制操作才真正搬数据。</p>
              <p>按连续数组的习惯理解一切布局，会把有洞的空间分配得太小，也会把换视图误当成一次数据复制。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="形状解码，步长寻址" ID="ID_cr000000000000000000000160" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>crd2idx 把各维坐标乘步长后求和。扁平编号先按最左维变化最快拆成坐标，实际地址顺序仍由步长决定。</p>
                <p>idx2crd 只知道形状，无法直接逆转任意物理地址。外部坐标最好先走 checked_call 检查。</p>
                <p>crd2idx · layout.rs L47</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77</p>
                <p>idx2crd · layout.rs L86</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L86-L101</p>
                <p>Layout::call · layout.rs L688</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L688-L690</p>
                <p>Layout::checked_call · layout.rs L703</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L703-L705</p>
                <p>对读 从步长算可达跨度。逻辑位置转成偏移后才能判断外部存储需要多大。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="区分 size 与 cosize" ID="ID_cr000000000000000000000161" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L659-L661">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>四个位置、步长 2 对应偏移 0、2、4、6。size 是 4，非负步长下 cosize 按最大偏移加一得到 7。</p>
                <p>只给 4 个存储槽会漏掉最后两个地址。使用外部布局还需验证维度为正且乘积可表示。</p>
                <p>Layout::size · layout.rs L659</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L659-L661</p>
                <p>Layout::checked_size · layout.rs L672</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L672-L674</p>
                <p>Layout::cosize · layout.rs L775</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L775-L781</p>
                <p>对读 从步长算可达跨度。逻辑计数与物理跨度的区别同时出现在 Tensor 与 Layout。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="用组合串联两次映射" ID="ID_cr000000000000000000000162" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L130-L159">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>composition 把第二个布局的输出交给第一个。coalesce 在相邻步长关系满足时合并模式，逆布局帮助反查归属。</p>
                <p>可合并后的步长仍可能大于一。可求右逆也不能单独证明所有单元都被覆盖。</p>
                <p>composition · mapping.rs L130</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L130-L159</p>
                <p>coalesce · mapping.rs L73</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L73-L88</p>
                <p>right_inverse · mapping.rs L402</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L402-L440</p>
                <p>left_inverse · mapping.rs L477</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/mapping.rs#L477-L481</p>
                <p>对读 从步长算可达跨度。复合布局同样需要追踪实际可达偏移。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分块只改变坐标层次" ID="ID_cr000000000000000000000163" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L46-L49">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>zipped_divide 把块内与块间坐标分别成组。local_tile 等价于先分块再固定块编号，仍是原存储上的视图。</p>
                <p>末块会在逻辑上补足，真实长度可能不足。完整块 load 与尾部逐项处理需要分开。</p>
                <p>logical_divide · tiling.rs L46</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L46-L49</p>
                <p>zipped_divide · tiling.rs L102</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L102-L128</p>
                <p>Tensor&lt;'a, T, Contiguous1D, T&gt;::local_tile · mod.rs L983</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L983-L988</p>
                <p>Tensor&lt;'a, T, Zipped1D&lt;TILE&gt;, T&gt;::slice · mod.rs L998</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L998-L1000</p>
                <p>tests::local_tile_equals_zipped_divide_then_slice · mod.rs L1472</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1472-L1503</p>
                <p>Tensor&lt;'a, T, Tile1D&lt;TILE&gt;, T&gt;::is_full · mod.rs L1015</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/tensor/mod.rs#L1015-L1017</p>
                <p>对读 让尾部线程安全退出。完整块和短尾分别处理是跨模型的共同问题。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="重排使用相对偏移" ID="ID_cr000000000000000000000164" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L230-L242">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Swizzle 对块内偏移做位域变换。满足源和目标位域分离时，两次作用可以撤销重排。</p>
                <p>先加绝对基址会引入基址位。把元素偏移与字节偏移混用，也可能得到完全不同的地址。</p>
                <p>Swizzle::apply · swizzle.rs L230</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L230-L242</p>
                <p>Swizzle::is_involution · swizzle.rs L250</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L250-L258</p>
                <p>validate_per_thread_atom_contiguity · thread_value.rs L261</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L261-L344</p>
                <p>Emitter&lt;'a, 'ctx&gt;::composed · emit.rs L214</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L214-L227</p>
                <p>Emitter&lt;'a, 'ctx&gt;::swizzle · emit.rs L229</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L229-L253</p>
                <p>对读 偏移后重新计算对齐。偏移的单位和基准点一起决定后续对齐判断。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="哪些线程搬哪些值？" ID="ID_cr000000000000000000000171" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f2" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先把线程号与线程内值编号映射到逻辑单元，再映射到内存。覆盖正确之后，还要匹配具体指令的宽度和对齐。</p>
              <p>线程数乘每线程值数恰好等于块大小，也可能出现一个单元被拿了两次、另一个完全遗漏。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="构造线程和值的布局" ID="ID_cr000000000000000000000166" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L70-L79">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>make_layout_tv 先描述单元归谁，再用右逆和重塑改为从线程查单元。blocked 与 raked 的重复顺序影响相邻值的归属。</p>
                <p>布局回答了谁去搬，不能据此直接选定每条复制指令能搬多少字节。</p>
                <p>make_layout_tv · thread_value.rs L70</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/thread_value.rs#L70-L79</p>
                <p>blocked_product · tiling.rs L250</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L250-L252</p>
                <p>raked_product · tiling.rs L275</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L275-L277</p>
                <p>tile_to_shape · tiling.rs L289</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tiling.rs#L289-L341</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="逐单元核验完整覆盖" ID="ID_cr000000000000000000000167" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L75-L152">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>检查线程布局紧凑性、总分配数，再逐一登记逻辑单元的归属。既查重复，也查遗漏。</p>
                <p>只比工作量总和，重复和遗漏会抵消。枚举检查增加验证成本，换来更明确的失败位置。</p>
                <p>validate_tv_exact_coverage · thread_value.rs L75</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L75-L152</p>
                <p>validate_tv_layout · thread_value.rs L161</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L161-L181</p>
                <p>validate_physical_smem_map · cooperative.rs L216</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L216-L269</p>
                <p>tests::memory_arguments · cooperative.rs L265</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L265-L340</p>
                <p>tests::attention_copy_matches_thread_layout_and_zero_fills_edge_bytes · cooperative.rs L472</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L472-L529</p>
                <p>对读 为不完整的 warp 留位置。线程分组既可能重叠也可能漏项，需要按单元验证。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="按实际字节验证复制单元" ID="ID_cr000000000000000000000168" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L197-L223">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先核对线程轴、每线程值轴是否都能整分为 copy atom，再逐线程计算计入偏移和重排后的连续性、起点对齐。</p>
                <p>逻辑上每项恰好一次的交错映射，也可能无法由一次宽复制完成。</p>
                <p>validate_atom_compatibility · thread_value.rs L197</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L197-L223</p>
                <p>validate_per_thread_atom_contiguity · thread_value.rs L261</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/thread_value.rs#L261-L344</p>
                <p>validate_cooperative_copy_plan · cooperative.rs L320</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L320-L490</p>
                <p>plan_uniform_cp_async_source · predication.rs L261</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/predication.rs#L261-L333</p>
                <p>OperationTranslation for CopyTranslation::translate · cooperative.rs L33</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L33-L136</p>
                <p>tests::attention_copy_rejects_other_integer_storage_widths · cooperative.rs L438</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L438-L468</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 偏移后重新计算对齐。真实起点对齐会影响是否可以做宽复制。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="把计划写进类型" ID="ID_cr000000000000000000000169" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L171-L175">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>TiledCopy 用类型参数携带指令单元和多个布局，运行时 get_slice 只需保留本线程编号。</p>
                <p>类型能说明数据角色，真实参与线程、行距、地址对齐和异步等待仍依赖执行现场。</p>
                <p>TiledCopy&lt;Atom, ThreadLayout, ValueLayout, TileLayout&gt;::new · tiled.rs L171</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L171-L175</p>
                <p>TiledCopy&lt;Atom, ThreadLayout, ValueLayout, TileLayout&gt;::get_slice · tiled.rs L184</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L184-L192</p>
                <p>ThrCopy&lt;Atom, ThreadLayout, ValueLayout, TileLayout&gt;::copy · tiled.rs L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L264</p>
                <p>copy_g2s · cooperative.rs L469</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L469-L483</p>
                <p>decode_cooperative_config · static_config.rs L486</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L486-L532</p>
                <p>emit_copy_g2s · emit.rs L299</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L299-L427</p>
                <p>Verify for CuteCopyG2SOp::verify · mod.rs L135</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L135-L265</p>
                <p>verify_tensor_story · tensor.rs L83</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tensor.rs#L83-L131</p>
                <p>finish_async_copies · cooperative.rs L41</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L41-L49</p>
                <p>对读 分清胖指针与地址空间。高层布局角色在部分编译阶段可以有更紧凑的运行时表示。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="驻留线程块轮转领取工作" ID="ID_cr000000000000000000000170" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L169-L179">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>持久化调度器以物理网格宽度为步长推进逻辑块。实际网格受总工作量与可驻留量共同限制。</p>
                <p>170 个工作者处理 256 块时，第二轮只有 86 个仍有活。测试要逐块查次数，不能假定整波满载。</p>
                <p>StaticPersistentTileScheduler&lt;M_TILES, N_TILES, BATCHES&gt;::for_worker · scheduler.rs L169</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L169-L179</p>
                <p>StaticPersistentTileScheduler&lt;M_TILES, N_TILES, BATCHES&gt;::has_work · scheduler.rs L189</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L189-L191</p>
                <p>StaticPersistentTileScheduler&lt;M_TILES, N_TILES, BATCHES&gt;::advance_to_next_work · scheduler.rs L209</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L209-L211</p>
                <p>StaticPersistentTileScheduler&lt;M_TILES, N_TILES, BATCHES&gt;::get_grid_shape · scheduler.rs L236</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L236-L248</p>
                <p>tests::grid_stride_170_covers_the_full_16_by_16_problem_once · scheduler.rs L512</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L512-L535</p>
                <p>对读 先算足够的线程块。一个驻留线程块可承担多项工作，此时不能照搬一维网格公式。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="计算与搬运如何交错？" ID="ID_cr000000000000000000000177" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f3" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>块缩放 GEMM 样例中八个 warp 做计算，第九个 warp 的 lane 0 发起搬运。多槽环形缓冲让生产者与消费者在不同阶段推进。</p>
              <p>共享槽的地址会循环复用。没有相位、完成字节数和消费者释放协议，读到的可能是上一轮或下一轮数据。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="槽号之外再跟踪相位" ID="ID_cr000000000000000000000172" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L186-L386">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生产者从槽 0 相位 1 开始，消费者从槽 0 相位 0 开始。游标只在回绕时翻转相位。样例三槽游标跨输出块延续。</p>
                <p>如果每个输出块都重置游标，等待条件就可能和上一轮遗留的屏障状态不匹配。</p>
                <p>kernels::blockscale_gemm · main.rs L186</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L186-L386</p>
                <p>PipelineState&lt;Producer, STAGES&gt;::new · mod.rs L64</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L64-L66</p>
                <p>PipelineState&lt;Consumer, STAGES&gt;::new · mod.rs L80</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L80-L82</p>
                <p>PipelineState&lt;Role, STAGES&gt;::advance · mod.rs L112</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L112-L114</p>
                <p>tests::slot_wrap_flips_phase_once_per_ring · mod.rs L591</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L591-L598</p>
                <p>emit_pipeline_state_advance · sm120.rs L541</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/pipeline/sm120.rs#L541-L613</p>
                <p>对读 唤醒与完成分开发布。复用通知槽都要区分新旧任务，主机标志与设备屏障各有协议。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="先等空槽再承诺字节" ID="ID_cr000000000000000000000173" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L302-L304">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生产者 acquire 后登记 expect_tx，各次 TMA 搬运关联同一完成屏障。验证器沿屏障使用链累计传输字节。</p>
                <p>承诺 8 字节却搬 16 字节时，每个调用看起来都可能合法。必须把传输与屏障放在一起查。</p>
                <p>PipelineTmaAsync&lt;STAGES, CONSUMER_WARPS, TX_BYTES&gt;::producer_acquire · mod.rs L302</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L302-L304</p>
                <p>PipelineTmaAsync&lt;STAGES, CONSUMER_WARPS, TX_BYTES&gt;::producer_expect_tx · mod.rs L319</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L319-L324</p>
                <p>size_in_bytes · mod.rs L237</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L237-L245</p>
                <p>copy_tma_2d · mod.rs L274</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L274-L282</p>
                <p>expected_tma_transaction_bytes · pipeline.rs L128</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L128-L165</p>
                <p>rejects_expect_tx_when_direct_tma_bytes_do_not_match · tests.rs L906</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L906-L958</p>
                <p>对读 区分索引、互斥和覆盖。屏障和精确传输量还需要检查跨操作关系。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="等数据就绪再执行 MMA" ID="ID_cr000000000000000000000174" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L333-L335">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每个消费 warp 先等本阶段完成，按 lane 与 warp 选 A、B 和缩放片段。样例两份 A 与八份 B 形成十六个结果片段。</p>
                <p>同一 K 半段、同一已完成槽及全 warp 参与缺一不可。仅有相同的数值类型仍可能拿错片段。</p>
                <p>PipelineTmaAsync&lt;STAGES, CONSUMER_WARPS, TX_BYTES&gt;::consumer_wait · mod.rs L333</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L333-L335</p>
                <p>Mxf4TiledMma&lt;SharedLayout&gt;::get_slice · tiled.rs L56</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L56-L58</p>
                <p>Mxf4TiledMma&lt;SharedLayout&gt;::load_a_128 · tiled.rs L150</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L150-L157</p>
                <p>Mxf4TiledMma&lt;SharedLayout&gt;::load_scale_atom_128 · tiled.rs L304</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tiled.rs#L304-L312</p>
                <p>Mxf4AccumulatorTile2x8::gemm · fragments.rs L255</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L255-L263</p>
                <p>require_mma_lane · mma.rs L131</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs#L131-L142</p>
                <p>对读 量化前先选误差度量。低精度矩阵运算应配合看缩放片段与误差量纲。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="最后一次读完才能释放" ID="ID_cr000000000000000000000175" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L350-L352">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每个消费 warp 由 lane 0 贡献一次释放通知。生产者收尾时再等待一圈，确保在途槽全部可复用。</p>
                <p>有人提前通知会让下一轮覆盖仍在读取的数据，少一次通知又可能导致等待不结束。</p>
                <p>PipelineTmaAsync&lt;STAGES, CONSUMER_WARPS, TX_BYTES&gt;::consumer_release · mod.rs L350</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L350-L352</p>
                <p>PipelineTmaAsync&lt;STAGES, CONSUMER_WARPS, TX_BYTES&gt;::producer_tail · mod.rs L367</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L367-L369</p>
                <p>kernels::blockscale_gemm · main.rs L186</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/blockscale_gemm_cute/src/main.rs#L186-L386</p>
                <p>对读 忙时转交完成事件。消费未结束之前禁止复用存储，这一原则跨越两种时间尺度。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="跨操作核对来源和顺序" ID="ID_cr000000000000000000000176" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mod.rs#L324-L344">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CuTe 验证器追踪游标角色、基址与容量的共同来源，并以控制流支配和可达性查生产者顺序。</p>
                <p>两个同类型覆盖视图仍不能互换基址和容量。验证器能查静态来源，无法替调用者确认真实指针范围和动态参与。</p>
                <p>verify_cute_semantics · mod.rs L324</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mod.rs#L324-L344</p>
                <p>require_producer_pipeline_order · pipeline.rs L293</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L293-L312</p>
                <p>verify_pipeline_story · pipeline.rs L315</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L315-L623</p>
                <p>require_smem_overlay_pair · mma.rs L145</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs#L145-L173</p>
                <p>rejects_pipeline_lifecycle_state_from_the_wrong_role_root · tests.rs L667</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L667-L695</p>
                <p>rejects_mma_base_and_capacity_from_unrelated_same_typed_overlays · tests.rs L764</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L764-L793</p>
                <p>对读 禁止凭空造强引用。相同底层类型未必能证明值来自正确的对象。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="指令与链接" ID="ID_cr000000000000000000000198" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>一路追踪指令身份，一路追踪机器码载荷。两路都要回答名字是否正确、硬件是否支持、链接后还能否找到实现。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="这条指令在目标上可用吗？" ID="ID_cr000000000000000000000185" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g1" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>从面向人的函数名追到稳定 ABI 身份和后端操作，再检查指令集版本与硬件要求。三份信息不能互相替代。</p>
              <p>能 import 一个函数只说明声明存在。错误的后端版本、缺少的能力或选错目标都会让后面的路径失败。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="把声明、策略与证据对齐" ID="ID_cr000000000000000000000180" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L72-L140">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生成器联结上游声明、策略和对应后端的证据，校验孤立项与缺失项。一次生成把同一份目录交给多个渲染器。</p>
                <p>目录收录率衡量的是名字集合，不能当成在某一块显卡上执行过多少条指令。</p>
                <p>resolve · driver.rs L72</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L72-L140</p>
                <p>run · generate.rs L140</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L140-L194</p>
                <p>stale_generated_outputs · generate.rs L196</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L196-L207</p>
                <p>compute · coverage.rs L178</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/coverage.rs#L178-L235</p>
                <p>底层指令与 ABI 身份</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/atlas/intrinsics.md</p>
                <p>对读 漏一个位置也能零报错。覆盖目录和在硬件上验证输出是两种证据。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="把 ABI 编号当成长久承诺" ID="ID_cr000000000000000000000181" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L48-L77">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>账本把目录 ID、操作身份与原始 Rust 安全性及签名绑在一起。旧项退役保留墓碑，新项在末尾追加。</p>
                <p>重用旧编号可能把旧程序静默解释成全新操作。改变 unsafe 标记也会改变调用者义务。</p>
                <p>bind_generated_abi_ids · abi_ledger.rs L48</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L48-L77</p>
                <p>raw_rust_signature · abi_ledger.rs L197</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/abi_ledger.rs#L197-L203</p>
                <p>validate_history · abi_history.rs L215</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L215-L275</p>
                <p>ensure_identity_unchanged · abi_history.rs L277</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L277-L305</p>
                <p>tests::identity_changes_and_tombstone_resurrection_are_rejected · abi_history.rs L349</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L349-L368</p>
                <p>tests::raw_rust_safety_arguments_and_result_are_immutable · abi_history.rs L371</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/abi_history.rs#L371-L406</p>
                <p>unsupported_intrinsic_abi · main.rs L13</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_abi/src/main.rs#L13-L19</p>
                <p>unknown_intrinsic_id · main.rs L13</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_unknown_id/src/main.rs#L13-L19</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="沿定义识别 thread_idx_x" ID="ID_cr000000000000000000000182" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs#L9011-L9015">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>公开名指向 v1 的 i0001，导入器用实际定义路径识别，检查零实参并生成读 %tid.x 的结构化操作。</p>
                <p>%tid.x 是块内编号。只验重导出地址相同，没有真的读取 GPU 寄存器，也还没得到全局下标。</p>
                <p>tests::public_thread_idx_x_reexports_abi_i0001 · mod.rs L9011</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/mod.rs#L9011-L9015</p>
                <p>i0001 · abi_v1.rs L18765</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/generated/abi_v1.rs#L18765-L18769</p>
                <p>classify_raw_intrinsic · mod.rs L77</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L77-L98</p>
                <p>classify_raw_intrinsic_path · mod.rs L100</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L100-L115</p>
                <p>require_supported_raw_intrinsic · mod.rs L117</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/mod.rs#L117-L137</p>
                <p>try_dispatch · sreg.rs L38</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/sreg.rs#L38-L808</p>
                <p>intrinsic_callable_trait · main.rs L18</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_callable/src/main.rs#L18-L24</p>
                <p>intrinsic_function_pointer · main.rs L13</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/error_generated_intrinsic_fn_pointer/src/main.rs#L13-L20</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 让宏注入线程作用域。高层线程编号最终依赖对硬件寄存器的读取。</p>
                <p>对读 先证明一维编号唯一。块内寄存器还需要块号与块宽才能推出全局位置。</p>
                <p>对读 让推断和改写认同一处调用。同名调用必须结合具体实现身份才能决定如何降低。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="联合检查架构和 PTX" ID="ID_cr000000000000000000000183" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L681-L724">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>目标表按 SM 数字和后缀查默认下限。再比较指令所需 PTX 版本和硬件集合，只有超出默认下限时才补特性。</p>
                <p>提高 PTX 版本不能凭空增加硬件单元。构建机能生成目标代码也不保证当前设备能执行。</p>
                <p>validate_candidate_target · driver.rs L681</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/driver.rs#L681-L724</p>
                <p>recorded_ptx_floor · lib.rs L475</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L475-L483</p>
                <p>is_known_nvvm_target · lib.rs L490</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L490-L493</p>
                <p>PtxSpelling::feature_beyond_floor · lib.rs L549</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L549-L555</p>
                <p>resolve_ptx_target_with_generated · select.rs L197</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L197-L254</p>
                <p>required_ptx_feature · select.rs L261</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L261-L269</p>
                <p>对读 序列化前协商能力。字节码格式版本和目标硬件能力需要分别检查。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="在变换前后复核需求" ID="ID_cr000000000000000000000184" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L625-L861">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生成 PTX 的路径在链接与优化前后扫描需求并合并。显式目标若不符合条件就拒绝。</p>
                <p>只扫描早期模块会漏掉后引入的内建操作。只看优化结果，又可能丢掉源程序声明的要求。</p>
                <p>generate_ptx_impl · ptx.rs L625</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L625-L861</p>
                <p>resolve_ptx_target_with_generated · select.rs L197</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L197-L254</p>
                <p>required_ptx_feature · select.rs L261</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L261-L269</p>
                <p>对读 跨函数传播后再导出。转换可能引入指令或消掉表面调用，导出前后都要留意。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="代码怎样进入驱动？" ID="ID_cr000000000000000000000191" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g2" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>设备代码可以在构建时或装载时完成。主机对象带着产物、类型与目录信息，加载端先辨认手里的载荷，再决定是否还需编译或链接。</p>
              <p>PTX、cubin、NVVM IR 和 LTOIR 处于不同阶段。把它们当成同一种可直接执行的字节串，会在错误的地方寻找问题。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="留下尚待解析的引用" ID="ID_cr000000000000000000000186" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1213-L1264">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>明确请求提前固化时，只处理合适的 NVVM IR 和 LTOIR。存在外部设备引用或仍须合并 PTX 包时拒绝抢先生成 cubin。</p>
                <p>提早完成可以减少装载时的工作，也会关闭后续跨模块解析的机会。此处先检查能否安全结束链接。</p>
                <p>materialize_artifact_for_embedding · lib.rs L1213</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1213-L1264</p>
                <p>validate_collection · materialize.rs L176</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L176-L191</p>
                <p>merge_ptx_bundles · embedded.rs L160</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L160-L255</p>
                <p>对读 持久化按实际输入复用。外部符号未解析完之前就持久化，需要清楚缓存了哪个阶段。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="用普通对象携带设备包" ID="ID_cr000000000000000000000187" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L531">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将载荷、入口目录、目标和选项打进 .oxart，建立可被链接器引用的锚符号。join_codegen 把设备对象追加到宿主编译结果。</p>
                <p>静态库中无人引用的数据可能不会被提取。程序能链接成功，也要核对目标包确实留在最终映像。</p>
                <p>build_artifact_blob · lib.rs L445</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L531</p>
                <p>build_host_object_with_section · lib.rs L816</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L816-L880</p>
                <p>write_device_artifact_object · lib.rs L1032</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1032-L1149</p>
                <p>CodegenBackend for CudaCodegenBackend::join_codegen · lib.rs L965</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L965-L997</p>
                <p>artifact_anchor_symbol_v2 · lib.rs L373</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L373-L394</p>
                <p>main · main.rs L79</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_in_lib/src/main.rs#L79-L190</p>
                <p>read_expected_kernels · ltoir.rs L1187</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1187-L1219</p>
                <p>write_artifact_target_sidecar · ltoir.rs L1284</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1284-L1300</p>
                <p>归档、链接与加载器五组实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/link-lab.md</p>
                <p>对读 让宿主与设备共用前端。两套代码生成结果最终通过宿主链接器汇合。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="先定位包再分派格式" ID="ID_cr000000000000000000000188" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L64-L75">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同一内嵌包先看 cubin 和 PTX。独立文件却先看 .target，有记录只认两种 IR。Windows 的非泛型宏生成器从当前程序读包，Linux 和 Android 还能按锚地址定位。</p>
                <p>共享库可能与主程序分开。特定旧目标有 PTX 桥接路线，但不能把这种兼容性推广到所有架构后缀。</p>
                <p>load_embedded_module · embedded.rs L64</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L64-L75</p>
                <p>load_embedded_module_from_anchor · embedded.rs L89</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L89-L101</p>
                <p>read_artifact_bundles_from_object_bytes · lib.rs L667</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L667-L687</p>
                <p>parse_artifact_blob · lib.rs L547</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L547-L647</p>
                <p>load_bundle · embedded.rs L600</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L666</p>
                <p>load_kernel_module · ltoir.rs L936</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L936-L1034</p>
                <p>select_file_artifact · ltoir.rs L1046</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1046-L1077</p>
                <p>execution_route · ltoir.rs L1319</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1319-L1372</p>
                <p>kernels::scale · lib.rs L23</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_embedded/embedded-kernel-lib/src/lib.rs#L23-L29</p>
                <p>assert_merged_namespace · main.rs L121</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/src/main.rs#L121-L183</p>
                <p>check_merged_module · main.rs L214</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cross_crate_merged_symbols/src/main.rs#L214-L250</p>
                <p>归档、链接与加载器五组实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/link-lab.md</p>
                <p>对读 把可用性分层检查。有了上下文才能讨论向该设备装载哪些镜像。</p>
                <p>对读 装载成功仍要校验实参。缓存取回的是候选产物，实际装载仍可能失败。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="明确交给哪一套工具" ID="ID_cr000000000000000000000189" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L238">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>一条路线用 libNVVM 将 NVVM IR 编到 LTOIR，再按顺序交给 nvJitLink。PTX 也有独立的 ptxas 汇编或链接路径。</p>
                <p>输入顺序、选项、工具与库的实际来源都能改变产物。工具握手内部一致仍需核对调用时使用的文件。</p>
                <p>Finalizer::materialize_nvvm_ir · lib.rs L221</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L238</p>
                <p>NvvmCompiler::compile_nvvm_ir_to_ltoir · nvvm.rs L113</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L113-L146</p>
                <p>LtoLinker::run_link · link.rs L208</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L208-L259</p>
                <p>LtoLinker::link_ptx_to_cubin · link.rs L146</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L146-L168</p>
                <p>PtxAssembler::assemble_ptx_impl · ptx.rs L358</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L358-L413</p>
                <p>with_revalidated_tool_identity · provenance.rs L187</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L187-L205</p>
                <p>FinalizationOptions::nvjitlink_ptx_options · options.rs L125</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L125-L129</p>
                <p>FinalizationOptions::ptxas_options · options.rs L132</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L132-L143</p>
                <p>FinalizationOptions::append_nvjitlink_codegen_options · options.rs L145</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L145-L152</p>
                <p>ptxas_candidates · ptx.rs L416</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L416-L445</p>
                <p>Program&lt;'a&gt;::verify · lib.rs L423</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L423-L434</p>
                <p>Program&lt;'a&gt;::compile · lib.rs L450</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L450-L473</p>
                <p>Linker&lt;'a&gt;::add · lib.rs L467</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L467-L480</p>
                <p>Linker&lt;'a&gt;::finish_with_info_log · lib.rs L500</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L500-L521</p>
                <p>归档、链接与加载器五组实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/link-lab.md</p>
                <p>对读 持久化按实际输入复用。磁盘产物的身份必须包含外部编译和链接输入。</p>
                <p>对读 分别确认库与可执行文件。能查到编译工具不代表它们来自同一套安装。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分别查镜像结构和入口" ID="ID_cr000000000000000000000190" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L17-L151">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>链接路径先查 cubin 格式，再按期望集合核对入口。ELF 中要求函数带入口标记，PTX 中按语法区分 .entry 与 .func。</p>
                <p>合法镜像也可能丢了一个 kernel。期望集合为空时不会清点，独立 ptxas 路径也没有接收这份清单。</p>
                <p>is_valid_cubin · validation.rs L17</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L17-L151</p>
                <p>require_expected_kernels · entries.rs L29</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L29-L56</p>
                <p>cubin_entry_names · entries.rs L92</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L92-L126</p>
                <p>ptx_entry_names · entries.rs L130</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L130-L141</p>
                <p>tests::a_dropped_kernel_fails_the_link_even_in_a_well_formed_image · entries.rs L229</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L229-L247</p>
                <p>PtxAssembler::assemble_ptx_impl · ptx.rs L358</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L358-L413</p>
                <p>live_tests::live_link_fails_when_nvjitlink_drops_an_expected_kernel · lib.rs L485</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L485-L511</p>
                <p>live_tests::live_pipeline_accepts_toolkit_cubins_and_emits_ptx_for_both_fma_policies · lib.rs L429</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L429-L478</p>
                <p>归档、链接与加载器五组实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/link-lab.md</p>
                <p>对读 隔离 Windows 输出路径。构建失败应分开核查文件输出、镜像格式与实际入口。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="两套编程模型怎样互调？" ID="ID_cr000000000000000000000197" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g3" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>Oxide 导出设备实现与一份可核查声明。cuTile 在调用点恢复输出与副作用顺序，编译阶段再用指定库解析外部调用。</p>
              <p>只约定同名符号不足以使两端相容。片段形状、参数方向、写回位置和参与线程都影响最终行为。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="让导出声明与实现同源" ID="ID_cr000000000000000000000192" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L263-L320">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>tile_export 从签名生成包装和描述，把标量返回改为末尾输出指针。收集器查重并把清单另存为 .tileexports.json。</p>
                <p>动态切片的长度没有落在这套固定调用约定里。独立清单与实际 IR 也必须交叉核对。</p>
                <p>classify_param_type · tile_export.rs L263</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L263-L320</p>
                <p>expand_tile_export · tile_export.rs L406</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L406-L688</p>
                <p>collect_tile_exports · collector.rs L1080</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1080-L1169</p>
                <p>write_tile_export_descriptions · lib.rs L1016</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1016-L1029</p>
                <p>check_implementation_symbols · tilelib.rs L684</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L684-L753</p>
                <p>relu · main.rs L46</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L46-L48</p>
                <p>scale · main.rs L56</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L56-L58</p>
                <p>warp_sum · main.rs L62</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L62-L70</p>
                <p>relu_any · main.rs L76</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L76-L78</p>
                <p>warp_sum_any · main.rs L82</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L82-L84</p>
                <p>caller_source · main.rs L335</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L335-L416</p>
                <p>scalar_elem · tile_export.rs L238</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L238-L261</p>
                <p>TileElem::from_rust_name · lib.rs L128</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L128-L130</p>
                <p>build · describe.rs L99</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L99-L173</p>
                <p>跨编程模型调用</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/atlas/interop.md</p>
                <p>Rust 设备函数与 Tile 库实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md</p>
                <p>线程窗口、步幅与 BF16 回读</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md</p>
                <p>对读 按具体实例稳定排序。身份唯一和有序输出在泛型实例与跨模型导出中都重要。</p>
                <p>对读 宏从一份模块分出两路。宏同时保存可调用代码与另一端能读懂的描述。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="对照声明和写回参数" ID="ID_cr000000000000000000000193" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L606">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>检查版本、覆盖范围和可写参数。声明把写回槽表示成 Tile 结果，实际实现使用 fragment 参数与空返回列表。</p>
                <p>形状总量相等不能证明任意布局无重叠。参数化形状选取的具体探针也只能覆盖对应取值。</p>
                <p>TileExportDesc::validate · lib.rs L488</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L606</p>
                <p>TileExportDesc::abi_params · lib.rs L626</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L626-L641</p>
                <p>Library::verify · verify.rs L51</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L51-L89</p>
                <p>verify_parameters · verify.rs L230</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L230-L305</p>
                <p>verify_fragment · verify.rs L311</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L311-L396</p>
                <p>declaration_signature · writer.rs L362</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L362-L370</p>
                <p>implementation_signature · writer.rs L372</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L372-L380</p>
                <p>tests::declaration_entry_layout · lib.rs L193</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L193-L228</p>
                <p>tests::implementation_entry_layout · lib.rs L233</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L233-L276</p>
                <p>tests::parametric_declaration_entry_and_tile_type · lib.rs L390</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L390-L426</p>
                <p>tests::parametric_implementation_entry · lib.rs L431</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L431-L470</p>
                <p>fragmap · describe.rs L185</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L216</p>
                <p>check_export · main.rs L576</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L576-L646</p>
                <p>Layout::warp_footprints · model.rs L528</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L528-L538</p>
                <p>write_implementation · writer.rs L399</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L399-L455</p>
                <p>write_type · writer.rs L293</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L293-L360</p>
                <p>Rust 设备函数与 Tile 库实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md</p>
                <p>线程窗口、步幅与 BF16 回读</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md</p>
                <p>对读 每片传地址和元素数。ABI 适配必须在两端分别清点槽位和方向。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="在调用点补输出与令牌" ID="ID_cr000000000000000000000194" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L139-L198">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>外部声明显式标 unsafe。调用点检查形参，为隐式输出补初始 tile，生成 PreviewCall，并通过令牌把有副作用的调用串起来。</p>
                <p>调用处知道声明，看不见外部函数体。令牌能表达顺序，无法证明外部实现履行声明。</p>
                <p>ForeignFnDecl::from_item_fn · foreign_decl.rs L139</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L139-L198</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::compile_foreign_call · compile_foreign.rs L384</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L384-L551</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::foreign_call_token · compile_foreign.rs L558</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L558-L579</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::seed_ffi_token · compile_foreign.rs L584</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L584-L604</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::join_ffi_token_into_views · compile_foreign.rs L670</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L670-L695</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::publish_ffi_token · compile_foreign.rs L700</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L700-L711</p>
                <p>zero_tile · compile_foreign.rs L778</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L778-L798</p>
                <p>inout_calls_leave_the_callers_tile_unchanged · static_tilelib.rs L1113</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L1113-L1146</p>
                <p>Rust 设备函数与 Tile 库实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md</p>
                <p>对读 让推断和改写认同一处调用。调用分派和参数方向需要把调用点与声明对应起来。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="在固定实现和按需生成间选" ID="ID_cr000000000000000000000195" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L794-L807">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>固定库把描述和现成 LTOIR 一起交给工具。动态 provider 先公布候选目录，选定调用后再生成相应实现。</p>
                <p>参数化请求需要能够生成新名字。当前候选打分同为零，接口存在并不代表已按性能择优。</p>
                <p>create_tile_lib_command · tilelib.rs L794</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L794-L807</p>
                <p>provider_tile_lib_command · tilelib.rs L812</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L812-L825</p>
                <p>Payload::from_parts · payload.rs L85</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L85-L125</p>
                <p>Payload::catalog · payload.rs L160</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L160-L169</p>
                <p>provide_impls · ffi.rs L202</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L202-L306</p>
                <p>filter_and_rank · ffi.rs L308</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L308-L368</p>
                <p>build_provider · tilelib_provider.rs L101</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L101-L219</p>
                <p>with_wrappers · codegen.rs L44</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L44-L76</p>
                <p>tests::filter_and_rank_scores_everything_zero · ffi.rs L1021</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L1021-L1051</p>
                <p>Rust 设备函数与 Tile 库实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md</p>
                <p>DLL 评分、批量实例化与回收</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/provider-lab.md</p>
                <p>对读 用实际条件确定特化。按请求生成实现时，缓存需要看见影响特化的依赖。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="把跨语言边界收紧" ID="ID_cr000000000000000000000196" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L67-L152">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>provider 校验 ABI 与输出地址，按请求汇合实现，拒绝混合架构批次，捕获回调主体可展开的 panic 并转成状态码。cuTile 确实有外部调用才链接。</p>
                <p>跨语言返回的目录还要按原分配方式回收。名称前缀能指示归属，却不能单独保证形状满足 warp 整除要求。</p>
                <p>entry · ffi.rs L67</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L67-L152</p>
                <p>instantiate_calls · ffi.rs L451</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L451-L624</p>
                <p>finish · ffi.rs L639</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L639-L665</p>
                <p>free_impls · ffi.rs L667</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L667-L678</p>
                <p>Payload::export_for_requested · payload.rs L145</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L145-L154</p>
                <p>resolve_tile_libraries · tile_library.rs L247</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308</p>
                <p>link · tile_library.rs L324</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347</p>
                <p>instantiate · ffi.rs L370</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L370-L432</p>
                <p>free_module · ffi.rs L680</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L680-L683</p>
                <p>free_error · ffi.rs L685</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L685-L688</p>
                <p>destroy · ffi.rs L690</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L690-L697</p>
                <p>ModuleStorage::build · module.rs L45</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L45-L120</p>
                <p>ModuleStorage::free · module.rs L126</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L126-L133</p>
                <p>Rust 设备函数与 Tile 库实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md</p>
                <p>DLL 评分、批量实例化与回收</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/provider-lab.md</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="验证与性能" ID="ID_cr000000000000000000000218" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/H.md#h">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>把一个结论拆成可以被反例推翻的命题。区分静态验证、真实执行、计时口径与本机工具链限制。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="怎样证明一个内核正确？" ID="ID_cr000000000000000000000205" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/H.md#h1" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>把安全目标写清楚，再选择适用的证据。类型、契约、Lean、差分和真实设备检查各自只回答一部分问题。</p>
              <p>一个无越界反例、一次输出一致或一个成功退出码，无法单独证明其他输入、调度与目标下都正确。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="区分索引、互斥和覆盖" ID="ID_cr000000000000000000000200" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L79-L133">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Lean 报告以参数或静态对象列出实际证明的义务。入口属性、线程块形状和 requires 构成证明适用的前提。</p>
                <p>写入不冲突不推出全部写过，覆盖全部输出也不推出输入足够长。先看报告里真的列出了哪些结论。</p>
                <p>proved_obligation_descriptions · codegen.rs L79</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L79-L133</p>
                <p>parse_kernel_verification_spec · spec.rs L613</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L613-L814</p>
                <p>parse_contract_requires · spec.rs L534</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L534-L554</p>
                <p>DisjointSlice&lt;'a, T, IndexSpace&gt;::get_mut · disjoint.rs L487</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500</p>
                <p>generate_requires_checks · contract.rs L714</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L714-L792</p>
                <p>对读 把独占引用推迟到取值时。拿到一次合法写入资格，仍未证明所有输出都有人写。</p>
                <p>对读 每次再验证输入关系。主机的大小关系是设备证明可以使用的一部分前提。</p>
                <p>对读 先等空槽再承诺字节。屏障和精确传输量还需要检查跨操作关系。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="所有证明成功后再删断言" ID="ID_cr000000000000000000000201" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate.rs#L70-L81">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先逐个翻译和检查有验证标记的内核，全部通过后再批量擦除相关断言。缓存把工具声明、库内容和完整生成源码都纳入判断。</p>
                <p>若验证到一半就开始修改模块，后续失败会留下部分已删除的检查。只用函数名也容易误用旧结论。</p>
                <p>translate_function · translate.rs L70</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate.rs#L70-L81</p>
                <p>translate_mir_program · program.rs L483</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L483-L4241</p>
                <p>verify_module_kernels · runner.rs L541</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L541-L674</p>
                <p>proof_cache_key · runner.rs L111</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L111-L145</p>
                <p>check_generated_lean_in_cache · runner.rs L313</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L313-L420</p>
                <p>对读 不要扩大指针偏移承诺。删除检查或强化假设之前都需要能回查的证明条件。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="用差分检查优化前后" ID="ID_cr000000000000000000000202" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L604-L665">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>分区检查用逐次检查版本作对照，比较优化后的结局和输出。另有案例把第二个张量故意缩短，查启动期拒绝是否生效。</p>
                <p>越界时从中止变为正常结束就是危险变化。只比较两次都成功的数值会漏掉这类错误。</p>
                <p>placement_is_outcome_refining · differential_placement.rs L604</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L604-L665</p>
                <p>launch_checks_are_enforced_at_launch · differential_placement.rs L690</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/differential_placement.rs#L690-L701</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::place_residual_check · placement.rs L331</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L331-L654</p>
                <p>kernels::try_insert_kernel · lib.rs L345</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L345-L436</p>
                <p>insert_into_table_core · lib.rs L847</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L847-L967</p>
                <p>try_reclaim_deleted · lib.rs L753</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L753-L807</p>
                <p>GpuSwissMap::try_insert_bulk · lib.rs L1194</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L1194-L1230</p>
                <p>哈希表的键唯一性与线程分组实验</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/hashmap-lab.md</p>
                <p>对读 证明只读再提取字段。同一项优化既要检查可成功情形，又要检查必须放弃的反例。</p>
                <p>对读 用视图边界约束网格。编译器生成的条件要用运行时拒绝测试闭环验证。</p>
                <p>对读 安排剩余检查的位置。外提检查的效果应通过逐次检查版本对照。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="先跑基线再扰动时序" ID="ID_cr000000000000000000000203" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L220-L281">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>PTX 工具列出候选位置，先运行基线。基线通过后再按种子插入延迟并保留位置报告。</p>
                <p>先核对原始指令还在。单块写回实验中，同行放置屏障和写回的 32 个改写里有 14 个丢了写回，分行对照都正常。即使变体真的只改时序，也要排除带计时输出的比较噪声。</p>
                <p>Document&lt;'source&gt;::parse · lib.rs L220</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L220-L281</p>
                <p>ControlFlow::analyze · cfg.rs L188</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L188-L222</p>
                <p>analyze_ptx · lib.rs L118</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L118-L169</p>
                <p>run_campaign · campaign.rs L227</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L227-L351</p>
                <p>RunKind::baseline_verdict · campaign.rs L118</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L118-L129</p>
                <p>perturb_ptx · lib.rs L172</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L172-L270</p>
                <p>classify_output_change · campaign.rs L722</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L722-L729</p>
                <p>injection_points · lib.rs L279</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L279-L294</p>
                <p>EditScript::apply_with_map · edit.rs L148</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L148-L198</p>
                <p>PTX 调度与同行写回的实机对照</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/schedule-lab.md</p>
                <p>对读 按负载特性选策略。一次时序扰动与一次轮询选流都不构成跨流顺序证明。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="把观测语义落实到指令" ID="ID_cr000000000000000000000204" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/plan.rs#L51-L71">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>IKET 先按模块去重事件名、选择记录方法，再插入架构相关物理指令、移除编译期令牌并写元数据。</p>
                <p>事件编号有容量限制。原生模式超过 30 个名字会报错，架构变化也会影响记录方式。</p>
                <p>plan_instrumentation · plan.rs L51</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/plan.rs#L51-L71</p>
                <p>select_instrument_method · method.rs L65</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/method.rs#L65-L97</p>
                <p>placeholder_config · physical.rs L59</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/physical.rs#L59-L83</p>
                <p>materialize · iket.rs L96</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L96-L271</p>
                <p>erase_token_plumbing · iket.rs L548</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L548-L583</p>
                <p>对读 跨函数传播后再导出。语义化事件在导出前转化为可发出的指令与元数据。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="测到的是哪一段时间？" ID="ID_cr000000000000000000000211" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/H.md#h2" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先固定输入和正确性，再说明计时的起点、终点、预热和同步方式。主机等待、驱动提交、设备执行和端到端时延不能混为一谈。</p>
              <p>如果一次包含首次编译和读回，另一次只计设备重放，即使数值有巨大差距也不能归因于内核优化。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="分开冷启动和热缓存" ID="ID_cr000000000000000000000206" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/jit_disk_cache.rs#L34-L74">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>磁盘缓存样例显式启用持久化，在两次进程启动中运行相同加法。计时从 add 前开始，包含读回与同步。</p>
                <p>进程级统计还可能计入填充内核。只看计数，容易误判被计时的那次加法是否命中。</p>
                <p>main · jit_disk_cache.rs L34</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/jit_disk_cache.rs#L34-L74</p>
                <p>TileKernel::jit_compile · tile_kernel.rs L1547</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1547-L1576</p>
                <p>compile_bytecode_cached_at_controlled · cuda_tile_runtime_utils.rs L1013</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L1013-L1112</p>
                <p>对读 用实际条件确定特化。特化键决定预热对之后的哪个请求有效。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分离提交与等待开销" ID="ID_cr000000000000000000000207" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/launch_overhead.rs#L52-L218">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>launch_overhead 分别测每次同步、每次等待、批量提交后统一同步。同一工作量可以有不同的主机等待次数。</p>
                <p>批量更快可能源于减少等待。冒烟配置主要验证基准能运行，可靠的性能对比还需完整采样。</p>
                <p>launch_overhead · launch_overhead.rs L52</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/launch_overhead.rs#L52-L218</p>
                <p>bench_config · launch_overhead.rs L220</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/launch_overhead.rs#L220-L228</p>
                <p>ab_bench::run · slot_table.rs L515</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L515-L625</p>
                <p>ab_bench::ab_reactor_variants · slot_table.rs L629</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L629-L657</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 让主机借用覆盖复制。复制是否同步直接改变端到端计时。</p>
                <p>对读 启动点和进程分层查找。启动点评估和查缓存也会占用主机提交时间。</p>
                <p>对读 把 kHz 与 MHz 分清。性能比较要同时说明计量单位和计时边界。</p>
                <p>对读 同步接口也要收尾。同步返回点和批量等待的位置会改变测量边界。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="用同流事件包围图重放" ID="ID_cr000000000000000000000208" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L800-L873">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>MoE 样例先比较直接启动和图重放的输出，再在同一流上用事件包围多次重放，排除预热与结果检查。</p>
                <p>这个口径不含完整请求准备。若中途有提交失败，还须等待已提交工作结束才能释放资源。</p>
                <p>main · nvfp4_moe.rs L800</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L800-L873</p>
                <p>time_graph · nvfp4_moe.rs L769</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L769-L798</p>
                <p>check_output · nvfp4_moe.rs L733</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L733-L765</p>
                <p>对读 结束捕获也处理失败。捕获开销和重放开销属于不同时间区间。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="量化前先选误差度量" ID="ID_cr000000000000000000000209" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L824-L837">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>一处推理基准用 f64 累积余弦相似度，另一处 MoE 示例先拒绝非有限值，再检查按参考全局幅度归一的最大误差。</p>
                <p>余弦对整体系数不敏感，全局幅度可能掩盖小值的相对误差。要结合下游需求解释两者。</p>
                <p>cosine_similarity_bf16 · benchmark.rs L824</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L824-L837</p>
                <p>check_output · nvfp4_moe.rs L733</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L733-L765</p>
                <p>Qwen3Engine::forward_nvfp4 · benchmark.rs L747</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L747-L819</p>
                <p>模型、精度与计时</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/atlas/models.md</p>
                <p>对读 等数据就绪再执行 MMA。低精度矩阵运算应配合看缩放片段与误差量纲。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="按产品请求界定范围" ID="ID_cr000000000000000000000210" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L840-L984">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Qwen3 基准从构造的隐藏向量开始，结果继续喂入下一步。语音基准复用已装载引擎，从准备好的 token 测到完整波形。</p>
                <p>两者的边界都比冷启动请求窄。报告时要说明有没有装载模型、预处理、读回和一致性检查。</p>
                <p>run_benchmark · benchmark.rs L840</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen3_8b_cute/src/benchmark.rs#L840-L984</p>
                <p>benchmark · tts.rs L850</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/tts.rs#L850-L901</p>
                <p>模型、精度与计时</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/atlas/models.md</p>
                <p>对读 结束捕获也处理失败。测量请求时先决定是否把捕获、初始化等一次性准备算进去。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="5070 上验证了什么？" ID="ID_cr000000000000000000000217" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/H.md#h3" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>Windows 与 RTX 5070 Laptop GPU 提供这组观测的环境。下列实验包含真实设备运算，也包含只检查工具和路径的主机实验。</p>
              <p>指定某个硬件型号不能保证所有后端可用。测试报告把执行、明确跳过、环境受限和原版失败分开记录。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="漏一个位置也能零报错" ID="ID_cr000000000000000000000212" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/lab/evidence.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>sum_pairs 预填 −1，1025 项只发 1024 个线程时最后一项未变。发 1280 个线程后末项为 3072。输入短一项则在提交前被拒绝。</p>
                <p>这是独立实验的实测，未开启 Lean。memcheck 没发现非法访问，哨兵和逐项比对才发现漏写。</p>
                <p>5070 实机结果</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/lab/evidence.md</p>
                <p>复现实验代码</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/lab/experiment.md</p>
                <p>LaunchConfig::for_num_elems · launch.rs L44</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L44-L52</p>
                <p>generate_requires_checks · contract.rs L714</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L714-L792</p>
                <p>对读 用哨兵检查没有发生的写。同一实验从算法覆盖和设备观测两个角度阅读。</p>
                <p>对读 把声明、策略与证据对齐。覆盖目录和在硬件上验证输出是两种证据。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="反查随机数的端点" ID="ID_cr000000000000000000000213" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L423-L425">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CUDA 13.0 这次种子 123 的 f32 试验在零基位置 20,514,413 读到位型 0x3f800000，即 1.0，与本地函数注释所写的右开区间冲突。</p>
                <p>一个反例足以推翻不可能出现 1.0 的说法。样本无法说明 0 的全域性质，也不能据此推断 f64 分布。</p>
                <p>curand::RNG::generate_uniform_f32 · api.rs L423</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L423-L425</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 重解释要检查位模式。类型合法的 f32 仍可能违反更强的数值区间说明。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="把 kHz 与 MHz 分清" ID="ID_cr000000000000000000000214" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L137-L141">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>设备属性读出 1,425,000 kHz。cuTile 示例把它送入按 MHz 计算的 5090 公式。与先除 1000 再传入相比，两条路径结果相差 1000 倍。</p>
                <p>这个实验只比较示例换算。它没有测量本机 5070 的实际吞吐，也不能给出 5090 的真实性能。</p>
                <p>rtx_5090_tensorcore_f16_sol_tflops · lib.rs L137</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L137-L141</p>
                <p>rtx_5090_tensorcore_f16_sol_tflops_at · lib.rs L120</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L120-L134</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 分离提交与等待开销。性能比较要同时说明计量单位和计时边界。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="隔离 Windows 输出路径" ID="ID_cr000000000000000000000215" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/debug_info.rs#L3213-L3227">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>llvm-export 的集成测试把 llvm-as 输出写到 /dev/null，本机原版失败。仅在仓库外副本改为标准输出参数 - 后，两侧诊断断言均通过。</p>
                <p>这支持本机输出路径的解释。仓库原测试未改，这项仍记为失败。另有需要特定 CUTLASS 工具链的用例未执行。</p>
                <p>run_llvm_as · debug_info.rs L3213</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/debug_info.rs#L3213-L3227</p>
                <p>official_spec_for · cutlass_toolchain.rs L89</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L89-L98</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 用到达定义替换读取。优化后的调试信息还要经得起实际汇编器校验。</p>
                <p>对读 分别查镜像结构和入口。构建失败应分开核查文件输出、镜像格式与实际入口。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分别确认库与可执行文件" ID="ID_cr000000000000000000000216" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L106-L146">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>只把子进程的 CUDA_TOOLKIT_PATH 切到 12.8。一般发现接口先找到了 PATH 上的 13.0 工具。PtxAssembler 却先查根目录，实际选中了 12.8。</p>
                <p>候选顺序取决于调用入口。另用两版工具核对两种库、libdevice 和汇编器的文件摘要，并比较设备上执行的乘加指令。</p>
                <p>root_candidates_from_env · lib.rs L106</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L106-L146</p>
                <p>windows_runtime_library_candidates · lib.rs L202</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L202-L222</p>
                <p>libdevice_candidates_from_roots · lib.rs L380</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L380-L385</p>
                <p>toolkit_executable_candidates_from_roots_and_path · lib.rs L399</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L399-L428</p>
                <p>PtxAssembler::discover · ptx.rs L277</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L277-L300</p>
                <p>ptxas_candidates · ptx.rs L416</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L416-L445</p>
                <p>PtxAssembler::ptxas_digest · ptx.rs L314</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L314-L320</p>
                <p>NvvmCompiler::libnvvm_digest · nvvm.rs L91</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L91-L99</p>
                <p>LtoLinker::nvjitlink_digest · link.rs L68</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L68-L76</p>
                <p>归档、链接与加载器五组实测</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/link-lab.md</p>
                <p>本轮实测与限制</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/checks.md</p>
                <p>对读 分开检查头文件与设备。构建时选的声明与运行时找到的库可能来自不同安装。</p>
                <p>对读 明确交给哪一套工具。能查到编译工具不代表它们来自同一套安装。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="跨层阅读路线" ID="ID_cr000000000000000000000291" POSITION="right">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>按阅读顺序排列，包含概念联系，不能用作调用栈。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="1025 项向量加法" ID="ID_cr000000000000000000000228" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>少发一块为什么没有报错？</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="1  选择上下文" ID="ID_cr000000000000000000000220" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/A.md#a13">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>is_cuda_driver_available 只报告动态表能否取得。Context::new 才校验序号、初始化驱动、持有主上下文并绑定线程。</p>
                <p>能拿到函数表时仍可能没有目标 GPU。排障时应当单独记录失败发生在哪一步。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  复制三个数组" ID="ID_cr000000000000000000000221" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/A.md#a24">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同步 from_host 先让缓冲接管分配，再等待非空传输完成。异步 unchecked 路径把源切片保活责任交给调用者。</p>
                <p>函数返回后 DMA 仍可能读主机地址。页锁定解决传输条件，源内存的寿命和防改写仍要另行保证。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  准备网格" ID="ID_cr000000000000000000000222" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c32">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>声明启动契约后可准备绑定内核身份的配置。静态限制先检查，再核对设备、函数和动态共享内存限制。</p>
                <p>准备阶段能复用几何检查，无法预先知道下一次调用用的是哪条流、哪组切片。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  核对长度" ID="ID_cr000000000000000000000223" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c33">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生成的 requires 在打包前判断实际参数关系。独立 sum_pairs 实验对两个输入都要求长度至少等于输出。</p>
                <p>长度足够不推出线程数足够。写全覆盖有专门检查，普通长度条件不会隐式生成它。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  打包六个槽" ID="ID_cr000000000000000000000224" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c22">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>普通切片传设备地址、u64 元素数。两个输入和一个普通 DisjointSlice 共六个槽，零长度仍要给 Rust 一个对齐的非空哨兵。</p>
                <p>1024 个 f32 占 4096 字节。把 4096 放进长度槽会让设备端边界检查错误地放行。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="6  生成编号" ID="ID_cr000000000000000000000225" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c12">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>blockIdx.x × blockDim.x + threadIdx.x 计算前检查能否表示。未知形状时还要检查 Y、Z 轴是否都退化为一维。</p>
                <p>多个 Y 行可能有相同的 X。算术回绕也会把两个线程映到一个位置，两者都会破坏独占写入。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="7  尝试写入" ID="ID_cr000000000000000000000226" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c13">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>get_mut 同时看元素大小、索引有效性和切片长度，满足条件才从裸指针形成独占引用。vecadd 也在成功分支里读取输入。</p>
                <p>线程身份只能解决位置冲突，无法证明另一块输入同样长。仍要用长度关系约束输入。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="8  读回与哨兵" ID="ID_cr000000000000000000000227" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/H.md#h31">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>sum_pairs 预填 −1，1025 项只发 1024 个线程时最后一项未变。发 1280 个线程后末项为 3072。输入短一项则在提交前被拒绝。</p>
                <p>这是独立实验的实测，未开启 Lean。memcheck 没发现非法访问，哨兵和逐项比对才发现漏写。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="取消 GPU 等待" ID="ID_cr000000000000000000000237" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>已入队的资源最后交给谁？</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="1  调度" ID="ID_cr000000000000000000000229" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b11">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>schedule 选流并构造执行上下文，Future 首次轮询时才提交。直接调用 sync 走阻塞路径。</p>
                <p>同一条流也可能查到不同的池。默认策略回调暂时取走线程本地表，在回调中嵌套查池可能得到 None。</p>
                <p>同一条流的三次查池</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md#host-async</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  首次轮询" ID="ID_cr000000000000000000000230" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b13">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>第一次 poll 用 Option::take 取走操作，把 execute 的结果暂存起来。后续唤醒只推进完成检查。</p>
                <p>此时可能已经有可传递的输出句柄，句柄指向的数据却还在生成中。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  提交保活" ID="ID_cr000000000000000000000231" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b21">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>启动前保留函数和每块登记存储，并在实际流上取得租约。结果句柄仍可独立交给后续操作。</p>
                <p>只留下设备地址就没有分配所有者，也丢了读写意图。访问表无法保护没有登记的对象。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  登记访问" ID="ID_cr000000000000000000000232" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/A.md#a32">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>检查上下文后，在分配内部加锁登记一次访问。租约持有 owner 和编号，析构时精确移除对应记录。</p>
                <p>只有流句柄的底层入口不做完整上下文检查。编号也不能替外部系统建立同步。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  等待通知" ID="ID_cr000000000000000000000233" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b22">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>poll 先限时探测，再尝试设备写完成位或主机回调。槽位不足时还可回退，登记唤醒器后会复查。</p>
                <p>短任务省掉通知开销，长任务避免一直占着 CPU。复查必不可少，否则可能错过恰好发生的完成。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="6  丢弃结果" ID="ID_cr000000000000000000000234" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b24">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceFuture 的 Drop 主动销毁尚未交付的结果。最后一份 Submission 析构时，才按流状态决定资源去向。</p>
                <p>取消发生在首次轮询前和真正提交后，后果不同。已经入队的工作无法通过销毁等待者撤回。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="7  转交事件" ID="ID_cr000000000000000000000235" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b25">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>正常完成时先解除提交保活，再交付结果。若最后的提交引用提前消失，忙流交给事件跟踪，无法确认完成则保留资源。</p>
                <p>有些错误路径会延长资源寿命。只按 Rust 对象的析构时间估算显存峰值就会偏低。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="8  后台回收" ID="ID_cr000000000000000000000236" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/A.md#a34">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把流尾事件交给访问表和回收线程。新访问可先发现旧事件完成，无需等待后台线程扫到该项。</p>
                <p>事件记录、查询或移交失败时，代码倾向保留资源。它用可能的泄漏换取不提前释放。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="从 Rust 到模块" ID="ID_cr000000000000000000000246" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>一次构建怎样产出可装载的内核？</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="1  展开宏" ID="ID_cr000000000000000000000238" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c21">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>cuda_module 看到整个内联模块。解析器生成包含设备类型、主机借用、打包方式和启动契约的描述。</p>
                <p>复杂绑定没有稳定的同名变量可供检查。限制参数写法能让生成的检查指向真实参数。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  搜索入口" ID="ID_cr000000000000000000000239" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d12">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>过程宏为入口制作保留名字，收集器跨代码生成单元找根并补入导出包装器。可从主机启动与可被设备调用是两种身份。</p>
                <p>仅循本 crate 的调用边遍历，可能把供外部调用的实现当死代码丢掉。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  追踪实例" ID="ID_cr000000000000000000000240" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d14">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>收集器取优化 MIR，检查宿主专属操作，按实例化后的可达块继续。crate 过滤还会看定义归属。</p>
                <p>显示路径含 std 的重导出可能来自 core。按字符串过滤会误拒合法依赖，遍历死分支也会引入假错误。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  翻译 MIR" ID="ID_cr000000000000000000000241" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d21">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>translate_body 先检查块和可达边，再扫描配置和类型。translate_block 依次处理语句、终结指令，特定不可返回的 panic 块收束为陷阱。</p>
                <p>死分支连地址空间推断都可能干扰。对错误路径的简化也不能套用到仍有可观察工作的块。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  提升局部值" ID="ID_cr000000000000000000000242" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d23">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>load 和 store 通过 PromotableOpInterface 报告自己是否直接且非 volatile 地访问候选槽。</p>
                <p>间接地址和必须真实发生的读写无法只靠前一个值替代。优化要在不确定时放弃。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="6  降低与导出" ID="ID_cr000000000000000000000243" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d35">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>降低前沿调用图传播动态共享内存对齐等条件，导出时建立符号和外部声明索引，写出目标、布局及函数。</p>
                <p>只看入口本身会忽略深层辅助函数需要的对齐。阶段验证和导出文本比对有助于缩小首次出错的位置。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="7  嵌入产物" ID="ID_cr000000000000000000000244" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g22">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将载荷、入口目录、目标和选项打进 .oxart，建立可被链接器引用的锚符号。join_codegen 把设备对象追加到宿主编译结果。</p>
                <p>静态库中无人引用的数据可能不会被提取。程序能链接成功，也要核对目标包确实留在最终映像。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="8  运行时装载" ID="ID_cr000000000000000000000245" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g23">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同一内嵌包先看 cubin 和 PTX。独立文件却先看 .target，有记录只认两种 IR。Windows 的非泛型宏生成器从当前程序读包，Linux 和 Android 还能按锚地址定位。</p>
                <p>共享库可能与主程序分开。特定旧目标有 PTX 桥接路线，但不能把这种兼容性推广到所有架构后缀。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="cuTile 首次启动" ID="ID_cr000000000000000000000255" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>JIT 能复用什么，什么必须重算？</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="1  保存程序" ID="ID_cr000000000000000000000247" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e11">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>module 递归处理项目。module_inner 既产出主机代码，也保留可重建的模块 AST、正文和源码位置。</p>
                <p>取不到原文时只能退回 token 字符串，注释等信息可能丢失。单模块摘要还看不见依赖模块变化。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  计算对齐" ID="ID_cr000000000000000000000248" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e22">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>切片累计 offset_bytes。重新 view 时用基址加实际偏移计算对齐、整除和步长提示，交给 JIT。</p>
                <p>基址 16 字节对齐，偏移 4 字节后就不能沿用原承诺。仓库同时查提示值和真实宽块复制。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  建特化键" ID="ID_cr000000000000000000000249" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e31">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>设备、泛型、步长、对齐提示、选项和工具链参与匹配，链接库沿用同一份解析快照。不同地址可有相同提示。</p>
                <p>每个地址都生一份代码会抑制复用。反过来若忽略对齐或外部库变化，旧代码可能带着失效前提运行。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  查询进程" ID="ID_cr000000000000000000000250" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e32">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>启动点只留最近一次函数与校验器，进程级按完整键共享初始化槽，失败允许重试。清理缓存时推进世代使启动点失效。</p>
                <p>两个特化来回切换会让最近一次缓存频繁失效。清理之前还要由调用者确认相关流空闲。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  生成约束" ID="ID_cr000000000000000000000251" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e24">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>对能识别为单个块号的索引，编译器把实际块数不超过目标轴分片数写成待验证的条件。启动器拿本次网格和尺寸来核对。</p>
                <p>块号小于网格尺寸，仍可能越过当前视图。视图只有两片时，四块网格中的块号 3 不能直接拿来作片号。</p>
                <p>从块数推到视图的分片数</p>
                <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/runtime-support.md#host-predicates</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="6  序列化" ID="ID_cr000000000000000000000252" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e33">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先核对工具支持的字节码版本、目标架构与所需操作，再检查支配关系和块内编号。输出的版本与字节一起进入后续处理。</p>
                <p>工具存在不代表该版本和目标可用。IR 的引用可见性正确，也仍可能因写入时编号不一致而失效。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="7  查持久缓存" ID="ID_cr000000000000000000000253" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e34">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>可选磁盘缓存依据字节码、目标、编译选项、汇编器指纹和实际链接库生成键，校验条目后复用。未配置持久存储时直接编译。</p>
                <p>算键本身可能先要生成字节码。库若在链接期间变化，跳过写缓存可避免用旧条件发布新结果。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="8  装载与复核" ID="ID_cr000000000000000000000254" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e35">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>驱动若拒绝命中的 cubin，按原键清条目并绕过缓存重编译。所有路径汇合后都核对本次网格及转交的启动条件。</p>
                <p>文件校验、驱动加载和跨张量形状检查各自能独立失败。可复用的是校验器，每次的判断结果要重算。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="CuTe 三槽流水线" ID="ID_cr000000000000000000000264" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>同一块共享内存何时才可覆盖？</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="1  算存储跨度" ID="ID_cr000000000000000000000256" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f12">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>四个位置、步长 2 对应偏移 0、2、4、6。size 是 4，非负步长下 cosize 按最大偏移加一得到 7。</p>
                <p>只给 4 个存储槽会漏掉最后两个地址。使用外部布局还需验证维度为正且乘积可表示。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  分配线程" ID="ID_cr000000000000000000000257" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f21">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>make_layout_tv 先描述单元归谁，再用右逆和重塑改为从线程查单元。blocked 与 raked 的重复顺序影响相邻值的归属。</p>
                <p>布局回答了谁去搬，不能据此直接选定每条复制指令能搬多少字节。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  查复制单元" ID="ID_cr000000000000000000000258" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f23">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先核对线程轴、每线程值轴是否都能整分为 copy atom，再逐线程计算计入偏移和重排后的连续性、起点对齐。</p>
                <p>逻辑上每项恰好一次的交错映射，也可能无法由一次宽复制完成。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  初始相位" ID="ID_cr000000000000000000000259" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f31">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生产者从槽 0 相位 1 开始，消费者从槽 0 相位 0 开始。游标只在回绕时翻转相位。样例三槽游标跨输出块延续。</p>
                <p>如果每个输出块都重置游标，等待条件就可能和上一轮遗留的屏障状态不匹配。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  生产者搬运" ID="ID_cr000000000000000000000260" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f32">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生产者 acquire 后登记 expect_tx，各次 TMA 搬运关联同一完成屏障。验证器沿屏障使用链累计传输字节。</p>
                <p>承诺 8 字节却搬 16 字节时，每个调用看起来都可能合法。必须把传输与屏障放在一起查。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="6  等待与计算" ID="ID_cr000000000000000000000261" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f33">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每个消费 warp 先等本阶段完成，按 lane 与 warp 选 A、B 和缩放片段。样例两份 A 与八份 B 形成十六个结果片段。</p>
                <p>同一 K 半段、同一已完成槽及全 warp 参与缺一不可。仅有相同的数值类型仍可能拿错片段。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="7  消费者释放" ID="ID_cr000000000000000000000262" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f34">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每个消费 warp 由 lane 0 贡献一次释放通知。生产者收尾时再等待一圈，确保在途槽全部可复用。</p>
                <p>有人提前通知会让下一轮覆盖仍在读取的数据，少一次通知又可能导致等待不结束。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="8  查完整协议" ID="ID_cr000000000000000000000263" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/F.md#f35">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CuTe 验证器追踪游标角色、基址与容量的共同来源，并以控制流支配和可达性查生产者顺序。</p>
                <p>两个同类型覆盖视图仍不能互换基址和容量。验证器能查静态来源，无法替调用者确认真实指针范围和动态参与。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="跟踪 thread_idx_x" ID="ID_cr000000000000000000000273" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>如何从可读的 Rust 名字走到线程寄存器？</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="1  对齐目录" ID="ID_cr000000000000000000000265" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g11">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生成器联结上游声明、策略和对应后端的证据，校验孤立项与缺失项。一次生成把同一份目录交给多个渲染器。</p>
                <p>目录收录率衡量的是名字集合，不能当成在某一块显卡上执行过多少条指令。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  固定 ABI" ID="ID_cr000000000000000000000266" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g12">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>账本把目录 ID、操作身份与原始 Rust 安全性及签名绑在一起。旧项退役保留墓碑，新项在末尾追加。</p>
                <p>重用旧编号可能把旧程序静默解释成全新操作。改变 unsafe 标记也会改变调用者义务。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  收集调用" ID="ID_cr000000000000000000000267" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/D.md#d14">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>收集器取优化 MIR，检查宿主专属操作，按实例化后的可达块继续。crate 过滤还会看定义归属。</p>
                <p>显示路径含 std 的重导出可能来自 core。按字符串过滤会误拒合法依赖，遍历死分支也会引入假错误。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  认出 i0001" ID="ID_cr000000000000000000000268" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g13">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>公开名指向 v1 的 i0001，导入器用实际定义路径识别，检查零实参并生成读 %tid.x 的结构化操作。</p>
                <p>%tid.x 是块内编号。只验重导出地址相同，没有真的读取 GPU 寄存器，也还没得到全局下标。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  汇总指令" ID="ID_cr000000000000000000000269" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g15">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生成 PTX 的路径在链接与优化前后扫描需求并合并。显式目标若不符合条件就拒绝。</p>
                <p>只扫描早期模块会漏掉后引入的内建操作。只看优化结果，又可能丢掉源程序声明的要求。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="6  选择目标" ID="ID_cr000000000000000000000270" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g14">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>目标表按 SM 数字和后缀查默认下限。再比较指令所需 PTX 版本和硬件集合，只有超出默认下限时才补特性。</p>
                <p>提高 PTX 版本不能凭空增加硬件单元。构建机能生成目标代码也不保证当前设备能执行。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="7  拼出全局号" ID="ID_cr000000000000000000000271" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c12">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>blockIdx.x × blockDim.x + threadIdx.x 计算前检查能否表示。未知形状时还要检查 Y、Z 轴是否都退化为一维。</p>
                <p>多个 Y 行可能有相同的 X。算术回绕也会把两个线程映到一个位置，两者都会破坏独占写入。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="8  取写权限" ID="ID_cr000000000000000000000272" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/C.md#c13">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>get_mut 同时看元素大小、索引有效性和切片长度，满足条件才从裸指针形成独占引用。vecadd 也在成功分支里读取输入。</p>
                <p>线程身份只能解决位置冲突，无法证明另一块输入同样长。仍要用长度关系约束输入。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="Oxide 供 cuTile 调用" ID="ID_cr000000000000000000000281" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>跨模型的一次返回值落在何处？</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="1  导出包装" ID="ID_cr000000000000000000000274" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g31">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>tile_export 从签名生成包装和描述，把标量返回改为末尾输出指针。收集器查重并把清单另存为 .tileexports.json。</p>
                <p>动态切片的长度没有落在这套固定调用约定里。独立清单与实际 IR 也必须交叉核对。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  核对槽位" ID="ID_cr000000000000000000000275" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g32">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>检查版本、覆盖范围和可写参数。声明把写回槽表示成 Tile 结果，实际实现使用 fragment 参数与空返回列表。</p>
                <p>形状总量相等不能证明任意布局无重叠。参数化形状选取的具体探针也只能覆盖对应取值。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  选择供给方式" ID="ID_cr000000000000000000000276" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g34">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>固定库把描述和现成 LTOIR 一起交给工具。动态 provider 先公布候选目录，选定调用后再生成相应实现。</p>
                <p>参数化请求需要能够生成新名字。当前候选打分同为零，接口存在并不代表已按性能择优。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  恢复模块" ID="ID_cr000000000000000000000277" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e12">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>宏把绝对模块路径和 AST 构造函数放到链接期注册表。JIT 从 kernel 出发沿 use 扩展，按注册键与真实模块路径分别去重。</p>
                <p>同一实现可能经过多个名字重导出。依赖公开名字做唯一标识会重复收集，或使路径变化影响解析。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  补写回槽" ID="ID_cr000000000000000000000278" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g33">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>外部声明显式标 unsafe。调用点检查形参，为隐式输出补初始 tile，生成 PreviewCall，并通过令牌把有副作用的调用串起来。</p>
                <p>调用处知道声明，看不见外部函数体。令牌能表达顺序，无法证明外部实现履行声明。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="6  解析外部实现" ID="ID_cr000000000000000000000279" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/G.md#g35">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>provider 校验 ABI 与输出地址，按请求汇合实现，拒绝混合架构批次，捕获回调主体可展开的 panic 并转成状态码。cuTile 确实有外部调用才链接。</p>
                <p>跨语言返回的目录还要按原分配方式回收。名称前缀能指示归属，却不能单独保证形状满足 warp 整除要求。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="7  装载与复核" ID="ID_cr000000000000000000000280" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/E.md#e35">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>驱动若拒绝命中的 cubin，按原键清条目并绕过缓存重编译。所有路径汇合后都核对本次网格及转交的启动条件。</p>
                <p>文件校验、驱动加载和跨张量形状检查各自能独立失败。可复用的是校验器，每次的判断结果要重算。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="从图捕获到计时" ID="ID_cr000000000000000000000290" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>怎么分开准备时间与设备重放时间？</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="1  捕获操作" ID="ID_cr000000000000000000000282" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b31">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>capture_on 在记录失败或可展开的 panic 后仍尝试结束捕获并清理句柄。末尾同步等待图上传。</p>
                <p>上传完成只说明可执行图已准备好。图中记录的计算还需要实际回放。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  合并访问" ID="ID_cr000000000000000000000283" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b32">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>捕获时保存缓存访问描述。按分配身份去重，同一块存储有一次写就保留写意图。</p>
                <p>去重若只取第一处读访问，会漏报后面的写。合并为写又会让部分共享机会消失。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  取输出句柄" ID="ID_cr000000000000000000000284" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b33">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>take_output 用 Option::take 交出一次捕获期产生的句柄。地址和形状能先进入主机逻辑。</p>
                <p>捕获期并未算出数值。读取设备结果仍要在一次有效回放完成以后。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  更新输入" ID="ID_cr000000000000000000000285" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b34">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>update 在图的流上排入输入更新，并把执行上下文纳入待处理集合。</p>
                <p>若改在另一条流回放，需要核对更新与读取的顺序，避免图读到上一轮的数据。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  排好依赖" ID="ID_cr000000000000000000000286" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/A.md#a35">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>consumer.join(producer) 在生产流记录事件，让消费流等待这一点。fork 为新流建立与父流既有工作的依赖。</p>
                <p>这只约束记录点之前的工作。随后提交到生产流的新写入还需要新的顺序证明。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="6  回放再登记" ID="ID_cr000000000000000000000287" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/B.md#b35">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>GraphLaunch::execute 核验上下文，保留图句柄，逐个申请捕获资源的访问，然后才发出 cuGraphLaunch。</p>
                <p>复用图减少重复描述的工作，资源检查仍要逐次执行。否则捕获结束后产生的新冲突会消失在检查之外。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="7  校验数值" ID="ID_cr000000000000000000000288" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/H.md#h24">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>一处推理基准用 f64 累积余弦相似度，另一处 MoE 示例先拒绝非有限值，再检查按参考全局幅度归一的最大误差。</p>
                <p>余弦对整体系数不敏感，全局幅度可能掩盖小值的相对误差。要结合下游需求解释两者。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="8  事件计时" ID="ID_cr000000000000000000000289" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/H.md#h23">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>MoE 样例先比较直接启动和图重放的输出，再在同一流上用事件包围多次重放，排除预热与结果检查。</p>
                <p>这个口径不含完整请求准备。若中途有提交失败，还须等待已提交工作结束才能释放资源。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="主要 crate" ID="ID_cr000000000000000000000352" POSITION="right">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>按学习主题分组，精确路径和 Cargo 依赖可在源码树检查。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="A  主机与资源" ID="ID_cr000000000000000000000298" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>从驱动入口走到显存租约。先问谁拥有资源，再问此时谁还在访问。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cuda-bindings" ID="ID_cr000000000000000000000293" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>读 cuda.h 和 curand.h 生成 Rust 声明及动态符号表，把编译时看得见的函数与驱动运行时实际提供的函数区分开。加载库失败和库中缺少个别符号走不同错误码，调用者仍要维护裸指针契约。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-core" ID="ID_cr000000000000000000000294" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把上下文、流、显存与模块组织成带所有权的对象。用同一分配身份追踪不同视图，在主机提交点核对跨流冲突。分配级保护会保守拒绝部分不相交的操作。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-core-derive" ID="ID_cr000000000000000000000295" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>让编译器逐字段检查 DeviceCopy 的要求，减少用户重复写不安全标记的机会。它解决跨设备复制资格，不能替代启动时的指针、长度或流检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-repr" ID="ID_cr000000000000000000000296" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把元素表示能否互换独立为 no_std 契约，避免设备代码为了理解表示就引入完整驱动依赖。等宽仍不足以推出有效位模式与析构规则兼容。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-toolkit-discovery" ID="ID_cr000000000000000000000297" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>统一查找 CUDA Toolkit 路径。让多个动态加载库共享查找政策，避免分别命中不同安装位置。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="B  异步与调度" ID="ID_cr000000000000000000000300" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>区分操作描述、入队、设备完成和结果交付。沿着资源所有者而非 await 的语法找边界。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cuda-async" ID="ID_cr000000000000000000000299" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把惰性描述、调度、事件唤醒和完成后资源回收分离。提前丢弃 Future 时，已入队工作必须保留分配和访问记录。用额外状态换取 CPU 不必同步等待。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="C  SIMT 线程" ID="ID_cr000000000000000000000305" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>从一行 c[i] = a[i] + b[i] 展开。调用约定传递事实，线程索引限制写入，启动配置决定是否覆盖全部输出。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cuda-device" ID="ID_cr000000000000000000000301" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将线程标识、独占写入、共享内存、线程束操作和设备指令暴露给内核。限制索引构造能把写入纪律放进类型，但仍需可信的启动几何。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-host" ID="ID_cr000000000000000000000302" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将宏推导的参数类型映射到驱动需要的指针、长度和标量，查找二进制内嵌的设备程序。负责衔接两侧表示，不判断算子数学结果。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-macros" ID="ID_cr000000000000000000000303" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>从一次 kernel 声明同时生成设备标记和主机接口，避免手工维护两份签名。宏只看到语法，还要靠编译期 trait 与运行时检查核实真实类型和值。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="reserved-oxide-symbols" ID="ID_cr000000000000000000000304" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>集中维护编译器、宏与构建工具约定的保留符号。重命名一端会使入口发现或产物关联失败，因此把这项协议与实际编译逻辑分开。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="D  编译器与优化" ID="ID_cr000000000000000000000317" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>把 Rust 里的语义尽可能保留到最后一个需要它的检查点。每次降低前先找出下一层将看不见的事实。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cargo-oxide" ID="ID_cr000000000000000000000306" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>在 Cargo 外层协调工具链、后端、目标架构与构建指纹。将影响产物的选项传给编译器，避免构建缓存复用错误版本。它是编排入口，不执行用户算法。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="rustc_codegen_cuda" ID="ID_cr000000000000000000000307" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>接触 rustc 内部接口，收集单态化后的设备可达实例，再让宿主 LLVM 后端继续编译 CPU 代码并链接设备产物。独立工作区隔离固定 rustc-dev 版本带来的构建约束。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="mir-importer" ID="ID_cr000000000000000000000308" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把 Rust 编译器提供的具体函数和类型翻译成项目可操作的 IR。翻译阶段需要保留布局、类型与设备固有函数语义，过早丢失会使后续验证无据可依。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-oxide-codegen" ID="ID_cr000000000000000000000309" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>组织从已导入 IR 到设备产物的准备、验证、降低和工具调用。接口与 rustc 分开，为其他前端复用后端留出位置，内部 IR 仍要匹配仓库修订。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="dialect-mir" ID="ID_cr000000000000000000000310" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用 Pliron 操作、类型与属性保存 Rust MIR 中的控制流、内存和类型信息。它给多个优化和检查过程提供共同表示，避免每个过程直接依赖 rustc 内部对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="mir-transforms" ID="ID_cr000000000000000000000311" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>在较高层表示仍保留循环和聚合结构时进行分析、展开与标量化。必须先证明变换前提，并限制代码量膨胀。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="mir-lower" ID="ID_cr000000000000000000000312" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把 MIR 操作逐步改写成更接近 LLVM 的操作。此处必须决定地址计算、参数布局及控制流表示，后续文本输出很难再恢复原意。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="dialect-nvvm" ID="ID_cr000000000000000000000313" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>为 GPU 专属操作提供明确的语义节点，让验证和变换能够识别特殊寄存器、同步及指令约束，避免依赖后期字符串匹配。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="nvvm-transforms" ID="ID_cr000000000000000000000314" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>根据目标与 NVVM 能接受的规则调整 LLVM 层操作。同一段中间代码在某个后端合法，不保证下一个工具能接收。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="llvm-export" ID="ID_cr000000000000000000000315" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把结构化 LLVM 方言输出成工具链消费的文本 IR。打印器负责语法和属性表示，语义变换由更早的阶段承担。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-oxide-mlir-export" ID="ID_cr000000000000000000000316" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>按输出配置映射并打印 MLIR。不同消费者只接受各自的操作与属性集合，映射失败要在交付下游前暴露。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="E  cuTile 即时编译" ID="ID_cr000000000000000000000324" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>把工作单位提高到张量分区。宏保存程序，运行时结合实际布局做特化，编译器把没能静态证明的条件交回启动器或设备。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cutile" ID="ID_cr000000000000000000000318" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>面向用户的张量、分区及启动 API，把可写输出区域转为工作网格，组织编译缓存和执行。存储是否有其他别名仍需运行时核实。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cutile-macro" ID="ID_cr000000000000000000000319" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>读取模块和入口属性，生成主机启动包装、参数与形状处理逻辑。生成代码负责把编译时决定保留的条件带到每次执行。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cutile-compiler" ID="ID_cr000000000000000000000320" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把内核语法、实参特化和目标能力转为 Tile IR，决定哪些边界检查可以消除或移到主机。编译条件和实际启动必须对应。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cutile-ir" ID="ID_cr000000000000000000000321" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用纯 Rust 表达 Tile IR 与序列化字节码，使 IR 结构测试可与 GPU 执行分开。最终可执行性仍要由工具链验证。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cutile-kernels" ID="ID_cr000000000000000000000322" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>复用逐元素、矩阵及模型算子。它给分区、布局与精度抽象提供真实调用方，不能用单个算子的性能替代整个模型表现。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-tile-rs" ID="ID_cr000000000000000000000323" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>构建上游 C++ 转换器并提供字节码解码入口。昂贵的 LLVM 构建被隔离在默认工作区成员之外。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="F  CuTe 布局" ID="ID_cr000000000000000000000329" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>从坐标出发，依次推导元素地址、线程归属和流水线时序。这里读的是本仓库的 CuTe 预览实现。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cute-layout" ID="ID_cr000000000000000000000325" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用形状和步长表达坐标到存储位置的映射，组合、切分、求逆都复用同一套代数。布局能脱离实际 GPU 测试，减少手算地址散落到内核中的机会。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cute-rs" ID="ID_cr000000000000000000000326" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>让用户用张量视图、拷贝和 MMA 原语、操作数角色与流水线类型表达硬件计算。布局错误可以提前暴露，线程集体是否全部到达仍要单独保证。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cutlass-primitives" ID="ID_cr000000000000000000000327" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>提供入口属性和接近指令的类型化原语，供显式控制硬件的代码使用。它与完整的 CuTe 张量抽象有不同的职责范围。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="dialect-cute" ID="ID_cr000000000000000000000328" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将布局和操作数角色保留到 IR，在交付 CUTLASS 前检查整个模块，避免局部类型正确的片段拼接出不兼容的计算。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="G  指令与链接" ID="ID_cr000000000000000000000341" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>一路追踪指令身份，一路追踪机器码载荷。两路都要回答名字是否正确、硬件是否支持、链接后还能否找到实现。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cuda-intrinsics-gen" ID="ID_cr000000000000000000000330" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>从上游定义和项目规则抽取指令信息，确定性地产生声明和分派表。改生成规则后可以重建多处派生文件，代价是多了一致性验收环节。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/main.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-intrinsics" ID="ID_cr000000000000000000000331" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生成底层固有函数及 ABI 目录，向不同编译阶段提供共同的指令身份。实际是否能发出该指令还取决于目标和降低路径。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-target-spec" ID="ID_cr000000000000000000000332" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>统一解析 GPU 目标和 PTX 版本下限。把硬件代号、可用指令与工具版本的约束集中起来，避免构建与加载各自猜测。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-artifact-finalizer" ID="ID_cr000000000000000000000333" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>在无需创建驱动上下文的阶段处理 NVVM IR 与 LTOIR 的收尾工作。分离链接和模块执行，便于离线构建和复用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="libnvvm-sys" ID="ID_cr000000000000000000000334" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>运行时装载 NVVM 编译接口，将 NVIDIA 编译库的存在性与主程序编译分离。此层仍需维护 C ABI 和资源释放顺序。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="nvjitlink-sys" ID="ID_cr000000000000000000000335" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>动态发现并封装 nvJitLink 符号，承接设备代码链接。构建成功并不等于运行环境有正确版本的动态库。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="oxide-artifacts" ID="ID_cr000000000000000000000336" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用架构无关的数据结构描述设备产物、目标和打包格式。默认只带元数据。本次实测中只请求 object-read 或 object-write 都会经 object 同时启用两端。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="oxide-tile-export" ID="ID_cr000000000000000000000337" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>给暴露到 Tile 库的设备函数定义可序列化描述。宏与打包工具交换这份约定，便于分开构建。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="oxide-tile-provider-sys" ID="ID_cr000000000000000000000338" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>按编译器头文件生成 Tile IR 链接提供者的 C ABI，集中处理版本与布局差异。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="oxide-tile-provider" ID="ID_cr000000000000000000000339" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>作为动态提供者接收 Tile 汇编器回调，枚举、筛选与实例化可用实现。相较提前打包所有实现，动态选择要求调用双方保持 ABI 一致。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="oxide-tilebc" ID="ID_cr000000000000000000000340" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>根据导出描述生成 Tile 库需要的字节码。接口针对导出的库，不承担全套 cuTile 用户程序的前端编译。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="H  验证与性能" ID="ID_cr000000000000000000000351" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>把一个结论拆成可以被反例推翻的命题。区分静态验证、真实执行、计时口径与本机工具链限制。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="lean-exporter" ID="ID_cr000000000000000000000342" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将受支持的标量 MIR 子集导出给 Lean 验证模型。证明范围受可翻译操作和显式前提限制，不能从单个证明推出整个程序正确。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="fuzzer" ID="ID_cr000000000000000000000343" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>通过适配器和轨迹接口比较编译结果。内部 rustlantis 是独立生成工具，不作为业务运行时的 Cargo 依赖。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="dialect-iket" ID="ID_cr000000000000000000000344" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>记录在内核中希望观察的事件及其语义，暂不绑定采样手段。后端因此可以决定消除观测点或插入具体记录动作。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="iket-lower" ID="ID_cr000000000000000000000345" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把语义事件、目标能力与兼容策略合成插桩计划，编码事件名和元数据。将测量策略与被测内核分离，便于比较不同观测开销。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="dialect-ptx" ID="ID_cr000000000000000000000346" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把 PTX 文本投影成结构化操作，在保留源码关系的同时支持指令级分析。与直接面向 Rust 的 MIR 方言处在不同阶段。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ptx-parse" ID="ID_cr000000000000000000000347" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>保留原始文本位置并解析 PTX 结构。没有变动的内容可原样回写，降低分析工具破坏汇编细节的风险。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ptx-schedule" ID="ID_cr000000000000000000000348" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>从 PTX 构建调度分析并实施可复现的指令顺序扰动。得到候选顺序后还需用真实硬件验证性能和行为。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cutile-benchmarks" ID="ID_cr000000000000000000000349" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/src/main.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把数据准备、算子调用、同步与计时条件放进基准。需要区分首次编译与稳态、算子与端到端时间。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/src/main.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cutile-examples" ID="ID_cr000000000000000000000350" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用可执行的小程序展示 API 组合、异步与互操作，阅读时先看输入和独立验收条件，再回溯生成器。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="从类型反推架构" ID="ID_cr000000000000000000000479" POSITION="right">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>分组展示字段与使用关系。每个类型的备注附带证据与关联类型。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="A  显存的身份与访问权" ID="ID_cr000000000000000000000366" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#a" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>为什么只剩一个视图，仍然不能写？</p>
              <p>看清物理分配、用户视图、在途租约各自的寿命，再追到流尾事件。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="DeviceBuffer  ·  按元素解释显存" ID="ID_cr000000000000000000000354" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t132">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceBuffer  ·  cuda-core</p>
                <p>DeviceBuffer 把 T、元素数和字节数绑定在一起，storage 留住分配。共享引用也可能对应原子写入，shared_access_writes 把这项事实传给提交层。</p>
                <p>如果所有共享引用都登记成读，内部可变的元素会绕过跨流排斥。拿到裸指针还会失去这些信息。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L165-L172</p>
                <p>DeviceBuffer  →  存储  →  RawDeviceBuffer。storage 持有字节视图，T 只存在于带类型的外层。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L165-L172</p>
                <p>DeviceBuffer  →  切片  →  DeviceBufferView。验证元素区间后构造共享同一分配的子视图。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L242-L263</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="RawDeviceBuffer  ·  字节范围与别名计数" ID="ID_cr000000000000000000000355" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t119">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>RawDeviceBuffer  ·  cuda-core</p>
                <p>起点是分配基址加累计偏移。两个 Arc 各管一件事，allocation 留住底层存储，views 专数可见视图。</p>
                <p>若改数 allocation 的强引用，后台租约会让唯一视图偶尔看起来不唯一。反过来，唯一视图也不能证明 GPU 空闲。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L132-L139</p>
                <p>DeviceBuffer  →  存储  →  RawDeviceBuffer。storage 持有字节视图，T 只存在于带类型的外层。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L165-L172</p>
                <p>RawDeviceBuffer  →  申请  →  AllocationLease。acquire 核对上下文，登记成功返回带独立编号的租约。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L274-L310</p>
                <p>RawDeviceBuffer  →  共享  →  Allocation。allocation 是 Arc，视图另有一套 views 计数。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L129-L139</p>
                <p>DeviceBufferView  →  字节视图  →  RawDeviceBuffer。借用期在类型参数里，实际的偏移与分配身份留在该字段。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1103-L1109</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="AllocationLease  ·  一次在途使用的凭据" ID="ID_cr000000000000000000000356" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t120">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>AllocationLease  ·  cuda-core</p>
                <p>分配强引用保证存储仍活着，id 使 Drop 能撤掉自己的那一项。提交后可把租约交给完成队列。</p>
                <p>在 enqueue 返回时就撤销，后续流可能在 GPU 真正写完之前读到这块内存。记录事件失败时实现宁可保留租约。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L334-L337</p>
                <p>RawDeviceBuffer  →  申请  →  AllocationLease。acquire 核对上下文，登记成功返回带独立编号的租约。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L274-L310</p>
                <p>AllocationLease  →  撤销登记  →  Accesses。按 ID 删除记录。若完成已被其他请求观察，表内也可能已无此项。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L339-L350</p>
                <p>AllocationLease  →  独立保活  →  Allocation。租约直接持有分配，不持有用户别名计数 views。计数唯一和允许访问因此可以给出不同答案。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L332-L337</p>
                <p>AllocationLease  →  托付完成  →  Event。记录流尾事件，把租约连同该事件交给独立的后台线程。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L352-L375</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L102-L107</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceBufferView  ·  约束借来的子区间" ID="ID_cr000000000000000000000357" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t133">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceBufferView  ·  cuda-core</p>
                <p>内部持有共享字节视图，同时以 PhantomData 约束父缓冲借用寿命。slice 的起点按元素算，borrow_storage 的 offset 已经是字节。</p>
                <p>偏移换算两次会定位错误。即使两段完全不重叠，登记冲突的粒度仍然是整份分配。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1104-L1109</p>
                <p>DeviceBuffer  →  切片  →  DeviceBufferView。验证元素区间后构造共享同一分配的子视图。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L242-L263</p>
                <p>DeviceBufferView  →  共享身份  →  Allocation。子视图经 RawDeviceBuffer 共享同一份 Allocation。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L253-L266</p>
                <p>DeviceBufferView  →  字节视图  →  RawDeviceBuffer。借用期在类型参数里，实际的偏移与分配身份留在该字段。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/device_buffer.rs#L1103-L1109</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Allocation  ·  底层分配的共同身份" ID="ID_cr000000000000000000000358" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t118">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Allocation  ·  cuda-core</p>
                <p>基址、容量、上下文、释放方式、访问表放在一份共享记录中。allocation_id 取活着的宿主分配对象的地址。</p>
                <p>按视图首地址建表会漏掉同一分配中起点不同的重叠窗口。两次独立导入同一裸地址也不会自动合并身份。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L86-L92</p>
                <p>RawDeviceBuffer  →  共享  →  Allocation。allocation 是 Arc，视图另有一套 views 计数。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L129-L139</p>
                <p>DeviceBufferView  →  共享身份  →  Allocation。子视图经 RawDeviceBuffer 共享同一份 Allocation。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L253-L266</p>
                <p>Allocation  →  保护  →  Accesses。每份分配有一个 Mutex 包住的活动访问表。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L86-L92</p>
                <p>Allocation  →  记录来源  →  Owner。释放策略是分配对象的字段，派生视图沿用这一策略。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L79-L92</p>
                <p>AllocationLease  →  独立保活  →  Allocation。租约直接持有分配，不持有用户别名计数 views。计数唯一和允许访问因此可以给出不同答案。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L332-L337</p>
                <p>Allocation  →  保留上下文  →  Context。延迟释放时仍需绑定最初的上下文。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L86-L92</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Accesses  ·  全分配的活动访问表" ID="ID_cr000000000000000000000359" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t116">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Accesses  ·  cuda-core</p>
                <p>在互斥锁里先删掉已经确认完成的访问，再判断当前申请与每条旧记录。新编号使用 checked_add，避免回卷后误删。</p>
                <p>用细区间可以放宽部分并发，但要处理所有偏移、重叠及间接别名。当前算法保守，逐项检查的工作量随活跃数增加。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L37-L40</p>
                <p>Allocation  →  保护  →  Accesses。每份分配有一个 Mutex 包住的活动访问表。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L86-L92</p>
                <p>AllocationLease  →  撤销登记  →  Accesses。按 ID 删除记录。若完成已被其他请求观察，表内也可能已无此项。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L339-L350</p>
                <p>Accesses  →  收录  →  Access。活动向量只按分配分组，没有表示子区间的字段。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L28-L40</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceAllocation  ·  外部存储的稳定约定" ID="ID_cr000000000000000000000360" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t114">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceAllocation  ·  cuda-core</p>
                <p>该 unsafe trait 向外部实现者索取指针、有效字节范围和上下文的稳定性。保留拥有者后可以在不发起 CUDA 调用的情况下核对长度。</p>
                <p>只保留数字地址，外部框架可能已经回收或重用它。就算保留了对象，外部裸访问仍要遵守双方的排斥协议。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L19-L26</p>
                <p>Owner  →  外部对象  →  DeviceAllocation。Foreign 变体持有实现该 trait 的动态对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L79-L84</p>
                <p>DeviceAllocation  →  提供  →  Context。context 方法给出由外部拥有者保证有效的上下文。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L19-L26</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Owner  ·  记录该由谁释放" ID="ID_cr000000000000000000000361" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t117">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Owner  ·  cuda-core</p>
                <p>四种变体分别记同步分配、流序分配、借入和外部保活。最后一份分配析构时按来源选清理路径。</p>
                <p>误把借入当成自有会两次释放。若只存一个 owned 位，还得从别处补回异步分配的原流。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L79-L84</p>
                <p>Allocation  →  记录来源  →  Owner。释放策略是分配对象的字段，派生视图沿用这一策略。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L79-L92</p>
                <p>Owner  →  外部对象  →  DeviceAllocation。Foreign 变体持有实现该 trait 的动态对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L79-L84</p>
                <p>Owner  →  分配流  →  Stream。StreamOrdered 保留原分配流，最后使用它排队释放。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L94-L126</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Access  ·  流、写意图与完成点" ID="ID_cr000000000000000000000362" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t115">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Access  ·  cuda-core</p>
                <p>一条记录有独立 ID、流、是否写、是否录图、可选完成事件。刚登记时还没有流尾事件，后续才可能填入。</p>
                <p>没有事件的记录不能直接当作已结束。若把捕获期等同于实际执行，重放时的真实冲突会被漏检。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L28-L34</p>
                <p>Accesses  →  收录  →  Access。活动向量只按分配分组，没有表示子区间的字段。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L28-L40</p>
                <p>Access  →  可选事件  →  Event。租约为提交记录事件后，把同一个 Arc 放入访问记录及后台队列。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L352-L373</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Context  ·  区分设备与执行上下文" ID="ID_cr000000000000000000000363" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t171">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Context  ·  cuda-core</p>
                <p>Context 携带原始上下文、设备与序号。Arc 维持寿命，bind_to_thread 在发驱动调用前检查并切换当前线程上的绑定。</p>
                <p>设备序号相同未必拥有相同上下文。线程池移动任务后，原线程的绑定也不会自动迁移。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L120-L127</p>
                <p>DeviceAllocation  →  提供  →  Context。context 方法给出由外部拥有者保证有效的上下文。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L19-L26</p>
                <p>Stream  →  保活  →  Context。流持有上下文，最后一份流句柄释放之前上下文仍可用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L580-L585</p>
                <p>Allocation  →  保留上下文  →  Context。延迟释放时仍需绑定最初的上下文。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L86-L92</p>
                <p>Event  →  保留上下文  →  Context。record 检查流的上下文与事件持有的上下文是否相同。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L625-L646</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Stream  ·  排队、等待与回收" ID="ID_cr000000000000000000000364" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t174">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Stream  ·  cuda-core</p>
                <p>Stream 通过 Arc 持有上下文。join 在另一流记录事件，在本流等待。析构时，繁忙句柄连同上下文和外部令牌一起延后处理。</p>
                <p>若把忙流立即放回池中，使用者会接到带有旧依赖的句柄。复用还要满足所有权和实际优先级要求。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L580-L585</p>
                <p>Owner  →  分配流  →  Stream。StreamOrdered 保留原分配流，最后使用它排队释放。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L94-L126</p>
                <p>Stream  →  保活  →  Context。流持有上下文，最后一份流句柄释放之前上下文仍可用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L580-L585</p>
                <p>Stream  →  记录并等  →  Event。consumer.join(producer) 在 producer 记录，再由 consumer 等待。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L40-L69</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Event  ·  标记一段已排队工作" ID="ID_cr000000000000000000000365" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t175">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Event  ·  cuda-core</p>
                <p>Event 记录流上的一个位置，query 区分完成、仍忙和故障。测时还要求事件启用计时，流间顺序只需完成信号。</p>
                <p>驱动出错时没有完成证据。新建还未记录的事件也不能替未来的提交证明完成。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L625-L628</p>
                <p>Access  →  可选事件  →  Event。租约为提交记录事件后，把同一个 Arc 放入访问记录及后台队列。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L352-L373</p>
                <p>Stream  →  记录并等  →  Event。consumer.join(producer) 在 producer 记录，再由 consumer 等待。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/stream.rs#L40-L69</p>
                <p>Event  →  保留上下文  →  Context。record 检查流的上下文与事件持有的上下文是否相同。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/runtime.rs#L625-L646</p>
                <p>AllocationLease  →  托付完成  →  Event。记录流尾事件，把租约连同该事件交给独立的后台线程。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L352-L375</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L102-L107</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="B  任务、通知与图重放" ID="ID_cr000000000000000000000382" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#b" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>放下 Future 之后，设备为何还能继续？</p>
              <p>从 DeviceFuture 向上找通知，向下找资源。最后两行说明如何把相同的协议复用到每一轮图重放。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="SlotTable  ·  发布载荷并回收槽位" ID="ID_cr000000000000000000000367" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t86">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>SlotTable  ·  cuda-async</p>
                <p>active 表示已有可见载荷，flags 表示设备已完成，n_armed 决定扫描线程能否休眠。先写载荷、加计数，最后以 Release 发布活跃位。</p>
                <p>如果先公布活跃位，扫描者可能拿到未完成的载荷，甚至在登记加一以前减计数。空闲槽的分配和回收仍需互斥。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L45-L60</p>
                <p>Reactor  →  持有表  →  SlotTable。table 的具体载荷是 Registration，完成标志后端是映射内存 CudaFlags。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L82-L87</p>
                <p>SlotTable  →  收下载荷  →  Registration。在 Reactor 这一实例中，泛型 P 是 Registration，成员存进独占槽格。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L82-L87</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L45-L60</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Reactor  ·  集中接收设备完成标志" ID="ID_cr000000000000000000000368" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t79">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Reactor  ·  cuda-async</p>
                <p>进程共享一份页锁定标志区和一个扫描者。正常路径读本地映射，停滞后才按不同流去重并探测故障。</p>
                <p>每次注册都唤醒线程可能让多个 CPU 核竞争同一处状态。永不休眠也有成本，不能只比较吞吐峰值。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L82-L87</p>
                <p>Reactor  →  持有表  →  SlotTable。table 的具体载荷是 Registration，完成标志后端是映射内存 CudaFlags。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L82-L87</p>
                <p>Reactor  →  建登记项  →  Registration。登记函数领槽，排入设备写，再将唤醒状态与流封装交给表。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L225-L258</p>
                <p>DeviceFuture  →  尝试注册  →  Reactor。运行时未显式指定主机通知方式，且短查询未完成，才可能走这条路径。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L201-L237</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Registration  ·  一份未完成的通知" ID="ID_cr000000000000000000000369" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t78">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Registration  ·  cuda-async</p>
                <p>一份载荷同时保留最新唤醒状态的共享入口与实际流。即使主机 Future 提前消失，扫描者仍可识别当时的流。</p>
                <p>只记完成位会丢掉应该叫醒谁。只留任务地址又难以辨别流是否已出错、标志是否永远不会到达。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L77-L80</p>
                <p>Reactor  →  建登记项  →  Registration。登记函数领槽，排入设备写，再将唤醒状态与流封装交给表。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L225-L258</p>
                <p>Registration  →  保留通知  →  StreamCallbackState。即使等待者发生变化，扫描线程访问的还是同一份共享回调状态。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L75-L80</p>
                <p>SlotTable  →  收下载荷  →  Registration。在 Reactor 这一实例中，泛型 P 是 Registration，成员存进独占槽格。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L82-L87</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L45-L60</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceFutureState  ·  轮询的四种状态" ID="ID_cr000000000000000000000370" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t17">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceFutureState  ·  cuda-async</p>
                <p>Failed 保存初始错误，Idle 尚可取走操作，Executing 等待通知，Complete 不允许再次交付。内联探测可能从 Idle 直接到终态。</p>
                <p>Complete 同样用于返回错误之后。把状态名解释为设备工作成功，会在故障路径上提前释放资源。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L38-L52</p>
                <p>DeviceFuture  →  跟踪  →  DeviceFutureState。state 决定是否还能消费操作、是否应当重新检查完成。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceFuture  ·  一次执行与结果交付" ID="ID_cr000000000000000000000371" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t20">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceFuture  ·  cuda-async</p>
                <p>操作、执行上下文、输出与错误分别用 Option 保存。首次轮询取走操作，后续检查完成。丢弃时输出可以消失，资源另由提交对象保活。</p>
                <p>如果资源只能通过输出保活，组合器投影、取消或忘记 Future 都会使资源安全依赖调用者是否记得等待。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147</p>
                <p>DeviceFuture  →  尝试注册  →  Reactor。运行时未显式指定主机通知方式，且短查询未完成，才可能走这条路径。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L201-L237</p>
                <p>DeviceFuture  →  跟踪  →  DeviceFutureState。state 决定是否还能消费操作、是否应当重新检查完成。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147</p>
                <p>DeviceFuture  →  共享  →  StreamCallbackState。首次需要时建立 Arc，等待者和通知方都持有它。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L304-L309</p>
                <p>DeviceFuture  →  保留环境  →  ExecutionContext。scheduled 接收既有的执行环境时，为自身建立独立提交。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L155-L169</p>
                <p>DeviceFuture  →  消费操作  →  DeviceOp。Option 中的具体 DO 必须实现 DeviceOp，take 阻止第二次执行。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L238-L252</p>
                <p>DeviceOp  →  选择流  →  DeviceFuture。schedule 把操作和选好的流放入 Future。操作执行要等首次轮询。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L366-L376</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="StreamCallbackState  ·  区分唤醒与完成" ID="ID_cr000000000000000000000372" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t18">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>StreamCallbackState  ·  cuda-async</p>
                <p>signal 先以 Release 置完成位，再 wake。纯 wake 允许轮询者去读故障。新 waker 注册后再用 Acquire 查一次，覆盖旧 waker 刚被唤醒的窗口。</p>
                <p>漏掉复查可能失去唯一的通知。若把任何唤醒都当成成功，错误也会冒充完成。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L56-L59</p>
                <p>Registration  →  保留通知  →  StreamCallbackState。即使等待者发生变化，扫描线程访问的还是同一份共享回调状态。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/reactor.rs#L75-L80</p>
                <p>DeviceFuture  →  共享  →  StreamCallbackState。首次需要时建立 Arc，等待者和通知方都持有它。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L304-L309</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceOp  ·  可组合的待执行工作" ID="ID_cr000000000000000000000373" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t29">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceOp  ·  cuda-async</p>
                <p>execute 消费一次操作，承诺输出立刻可以正常析构，同时要求入队前独立登记资源。then 和 zip 在相同上下文内串接各项。</p>
                <p>能拿到结果句柄只说明主机已构建它。组合器里的闭包在提交阶段执行，读取 GPU 尚未写完的内容需要另一份顺序证明。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L337-L596</p>
                <p>DeviceOp  →  借用  →  ExecutionContext。execute 得到上下文的共享借用，在排队以前登记所有者。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L337-L365</p>
                <p>GraphLaunch  →  实现  →  DeviceOp。GraphLaunch 是 DeviceOp，用户可以复用常规调度、组合和等待路径。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L396-L417</p>
                <p>DeviceFuture  →  消费操作  →  DeviceOp。Option 中的具体 DO 必须实现 DeviceOp，take 阻止第二次执行。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L140-L147</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L238-L252</p>
                <p>DeviceOp  →  选择流  →  DeviceFuture。schedule 把操作和选好的流放入 Future。操作执行要等首次轮询。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L366-L376</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ExecutionContext  ·  一次执行使用的环境" ID="ID_cr000000000000000000000374" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t28">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ExecutionContext  ·  cuda-async</p>
                <p>把设备、流、可选池、录图标志和 Submission 集合在一起。复制上下文可共享一次提交，fresh_submission 则保留运行资源并重开登记。</p>
                <p>若两个独立任务共享同一个可结束的提交，其中一个提前完成会撤销另一个仍需要的保活。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L126-L133</p>
                <p>DeviceFuture  →  保留环境  →  ExecutionContext。scheduled 接收既有的执行环境时，为自身建立独立提交。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L155-L169</p>
                <p>DeviceOp  →  借用  →  ExecutionContext。execute 得到上下文的共享借用，在排队以前登记所有者。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L337-L365</p>
                <p>ExecutionContext  →  共同保活  →  Submission。普通 Clone 保留 Arc，fresh_submission 会新建提交对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L125-L147</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L206-L212</p>
                <p>GraphExecHandle  →  保存环境  →  ExecutionContext。capture_ctx 保存捕获上下文，pending 暂存更新操作的上下文。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L85-L98</p>
                <p>ExecutionContext  →  构造描述  →  BufferAccess。retain_buffer 先申请，再按录图标记决定是否还需保存描述。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L163-L176</p>
                <p>Scope  →  录制环境  →  ExecutionContext。record 要求 GraphNode，实际调用同一上下文的 execute。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L564-L592</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Submission  ·  保留登记直到能回收" ID="ID_cr000000000000000000000375" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t96">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Submission  ·  cuda-async</p>
                <p>把普通所有者和专用租约与输出分开。最后一个引用消失时，忙流经完成事件退休，空闲流直接释放，无法确认时保留资源。</p>
                <p>事件记录失败时不能用“调用失败”推定此前什么都没入队。保留可能占住内存，过早释放却会失去访问保障。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L84-L88</p>
                <p>ExecutionContext  →  共同保活  →  Submission。普通 Clone 保留 Arc，fresh_submission 会新建提交对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L125-L147</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L206-L212</p>
                <p>Submission  →  录图记录  →  ReplayResource。录图期间收集各个重放描述，之后整组交给图实例。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L84-L88</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L119-L130</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="GraphLaunch  ·  延迟到真正选择的流" ID="ID_cr000000000000000000000376" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>GraphLaunch  ·  cuda-async</p>
                <p>每次 launch 得到一个可单独调度的对象。执行时先查上下文，保留图和访问，再把图交给当前流。</p>
                <p>捕获流和回放流不一定相同。若只按调用 update 与 launch 的宿主先后顺序推断结果，可能漏掉不同流的依赖。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L396-L398</p>
                <p>GraphLaunch  →  实现  →  DeviceOp。GraphLaunch 是 DeviceOp，用户可以复用常规调度、组合和等待路径。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L396-L417</p>
                <p>GraphLaunch  →  共享实例  →  GraphExecHandle。待执行启动只需持有执行句柄的 Arc，实际流到执行时才能确定。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L390-L398</p>
                <p>CudaGraph  →  产生  →  GraphLaunch。得到待重放操作时只克隆句柄。此刻不会去驱动提交图。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L356-L382</p>
                <p>GraphLaunch  →  重新申请  →  ReplayResource。逐个重取访问后才发 cuGraphLaunch。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L431</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="GraphExecHandle  ·  共享实例与捕获资源" ID="ID_cr000000000000000000000377" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t1">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>GraphExecHandle  ·  cuda-async</p>
                <p>图实例和原始图一起保留。只写一次的捕获上下文和去重资源说明对应整张图，pending 则收集此轮未接走的更新上下文。</p>
                <p>若只把裸执行句柄复制进延迟任务，先放下原图就可能让随后启动引用已经销毁的实例。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L85-L98</p>
                <p>GraphLaunch  →  共享实例  →  GraphExecHandle。待执行启动只需持有执行句柄的 Arc，实际流到执行时才能确定。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L390-L398</p>
                <p>GraphExecHandle  →  保存环境  →  ExecutionContext。capture_ctx 保存捕获上下文，pending 暂存更新操作的上下文。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L85-L98</p>
                <p>GraphExecHandle  →  去重保存  →  ReplayResource。捕获结束后按存储身份保留描述，写覆盖读。后续启动不再重建整份记录表。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L85-L98</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L142-L165</p>
                <p>Scope  →  移交录制  →  GraphExecHandle。发生在 scope 的收尾。录制上下文由实例接管，跨过录制闭包的词法作用域。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L630-L637</p>
                <p>CudaGraph  →  共享实例  →  GraphExecHandle。图和延迟启动都可以持有同一份执行句柄。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L71-L75</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ReplayResource  ·  每轮重新申请访问" ID="ID_cr000000000000000000000378" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t26">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ReplayResource  ·  cuda-async</p>
                <p>replay_identity 给出存储身份和写意图，retain_for_launch 按本次执行上下文获得实际访问。对同一身份有一次写就按写合并。</p>
                <p>存储在图寿命内仍有效，并不代表将来每次回放都有权写它。不同流上可能已经有新的使用者。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L102-L107</p>
                <p>Submission  →  录图记录  →  ReplayResource。录图期间收集各个重放描述，之后整组交给图实例。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L84-L88</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L119-L130</p>
                <p>GraphExecHandle  →  去重保存  →  ReplayResource。捕获结束后按存储身份保留描述，写覆盖读。后续启动不再重建整份记录表。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L85-L98</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L142-L165</p>
                <p>BufferAccess  →  实现  →  ReplayResource。以分配 ID 描述身份，按写意图重新获得本次需要的租约。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L109-L123</p>
                <p>GraphLaunch  →  重新申请  →  ReplayResource。逐个重取访问后才发 cuGraphLaunch。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L403-L431</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CudaGraph  ·  记录完成之后持有什么" ID="ID_cr000000000000000000000379" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t0">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CudaGraph  ·  cuda-async</p>
                <p>CudaGraph 持有捕获流、共享执行句柄和一次可取的输出。上传完成后可以取形状和地址，再把输入更新与重放安排在同一流。</p>
                <p>主机拿到输出结构时，设备还没执行记录下来的计算。对同一张图重复 take_output 也不会重新生成输出。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L71-L75</p>
                <p>CudaGraph  →  产生  →  GraphLaunch。得到待重放操作时只克隆句柄。此刻不会去驱动提交图。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L356-L382</p>
                <p>CudaGraph  →  创建作用域  →  Scope。CudaGraph::scope 在调用线程内建 Scope，调用者在闭包里逐个 record。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L624-L642</p>
                <p>CudaGraph  →  共享实例  →  GraphExecHandle。图和延迟启动都可以持有同一份执行句柄。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L71-L75</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Scope  ·  只在本线程内录制" ID="ID_cr000000000000000000000380" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Scope  ·  cuda-async</p>
                <p>Scope 持有标为录图的上下文，用 PhantomData&lt;*const ()&gt; 约束跨线程移动。record 每次消费一个 GraphNode，下一次可以重新借用缓冲。</p>
                <p>普通 Rust 借用在每个节点结束后就能释放，录图结束之后的地址有效性仍依赖图保留登记和每次回放重新申请。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L564-L567</p>
                <p>CudaGraph  →  创建作用域  →  Scope。CudaGraph::scope 在调用线程内建 Scope，调用者在闭包里逐个 record。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L624-L642</p>
                <p>Scope  →  移交录制  →  GraphExecHandle。发生在 scope 的收尾。录制上下文由实例接管，跨过录制闭包的词法作用域。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L630-L637</p>
                <p>Scope  →  录制环境  →  ExecutionContext。record 要求 GraphNode，实际调用同一上下文的 execute。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L564-L592</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="BufferAccess  ·  把字节范围变成访问描述" ID="ID_cr000000000000000000000381" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t27">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>BufferAccess  ·  cuda-async</p>
                <p>保存原始视图与写意图。每次申请用执行流取得 allocation 的访问租约，去重时取同一分配的身份。</p>
                <p>只保留某个切片起点，两个别名就可能被当成两项互不相干的资源。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L109-L112</p>
                <p>BufferAccess  →  实现  →  ReplayResource。以分配 ID 描述身份，按写意图重新获得本次需要的租约。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L109-L123</p>
                <p>ExecutionContext  →  构造描述  →  BufferAccess。retain_buffer 先申请，再按录图标记决定是否还需保存描述。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L163-L176</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="C  从内核签名到一次安全写入" ID="ID_cr000000000000000000000398" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#c" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>谁证明线程足够，谁证明它可以写？</p>
              <p>上面三行读宏与主机，下面两行读设备。跨过边界的是同一份契约表达的事实，作用域不会占用参数槽。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="CudaModuleParam  ·  一个实参的多种表示" ID="ID_cr000000000000000000000383" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t938">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CudaModuleParam  ·  cuda-macros</p>
                <p>保存设备原类型、同步借用、异步借用与打包分类。每个参数既要能生成主机接口，也得能在后续检查中找到原始名字与元素类型。</p>
                <p>过程宏凭语法会遇到别名。需要把真实类型再放到封闭 trait 的约束里，才能让 rustc 抓到藏起来的行宽。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L44-L66</p>
                <p>CudaModuleKernel  →  按序保存  →  CudaModuleParam。params 逐项对应签名，生成实参表和检查表达式都从这里取名字及类型。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L16-L45</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L122-L174</p>
                <p>CudaModuleParam  →  核对布局  →  DisjointSlice。宏利用拼写选择是否有宽度槽，封闭 trait 再核对声明的实际设备类型与启动域。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L349-L407</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L273-L306</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CudaModuleKernel  ·  一份内核的展开模型" ID="ID_cr000000000000000000000384" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t937">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CudaModuleKernel  ·  cuda-macros</p>
                <p>收拢参数、作用域、特化、可见性和启动方式。内核自己的 cfg 留给同级方法，祖先的 cfg 也要带进根模块中生成的产物引用。</p>
                <p>设备函数可安全调用，无法单独推出生成的主机接口也安全。按值传入的描述符还可能指向别处。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L16-L42</p>
                <p>CudaModuleKernel  →  按序保存  →  CudaModuleParam。params 逐项对应签名，生成实参表和检查表达式都从这里取名字及类型。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L16-L45</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L122-L174</p>
                <p>CudaModuleKernel  →  可选契约  →  CudaModuleLaunchContract。无契约时生成旧的原始启动方法，存在声明才有准备路径。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L31-L42</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L314-L333</p>
                <p>CudaModuleKernel  →  生成方法  →  PreparedLaunch。受检同步方法的参数是特定标记的 PreparedLaunch。先检查流与关系，再按原始顺序打包。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L630-L691</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CudaModuleLaunchContract  ·  合并几处属性声明" ID="ID_cr000000000000000000000385" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t931">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CudaModuleLaunchContract  ·  cuda-macros</p>
                <p>把固定形状与最大线程数、动态内存区间、对齐、维数、窄坐标和大小关系放在一起。某些信息要等泛型特化才能求值。</p>
                <p>只看 launch_contract 会漏掉 launch_bounds 的上限。只看线程上限又不能推出块的每一轴。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L30-L42</p>
                <p>CudaModuleKernel  →  可选契约  →  CudaModuleLaunchContract。无契约时生成旧的原始启动方法，存在声明才有准备路径。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L31-L42</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L314-L333</p>
                <p>CudaModuleLaunchContract  →  生成实现  →  KernelLaunchContract。domain 决定关联类型，固定块、架构和坐标等条件被写入实现的 SPEC。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L189-L220</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L259-L286</p>
                <p>CudaModuleLaunchContract  →  同源生成  →  LaunchContext。模块宏汇总主机侧契约。内核宏独立读取相同属性或展开后的标记，选出设备侧作用域类型，二者没有运行时传参。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L30-L42</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L462-L490</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="LaunchConfig  ·  待核对的三轴数值" ID="ID_cr000000000000000000000386" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t149">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LaunchConfig  ·  cuda-core</p>
                <p>grid 按块计，block 按线程计，shared_mem_bytes 按每块字节计。for_num_elems 将一维元素数向上取整为若干个 256 线程块。</p>
                <p>即使只有一个输出，也会生成一整块。这个助手不知道算法是每线程、每 warp 还是每 tile 写一个值。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L26-L33</p>
                <p>PreparedLaunch  →  保留副本  →  LaunchConfig。内部存的是校验后的三维数值。__raw_config 取出副本，无法借此变更已准备的对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L864-L882</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1038-L1057</p>
                <p>BlockRequirement  →  检查实值  →  LaunchConfig。验证器把声明中的条件作用于配置的 block_dim，原始配置本身没有指定内核。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1090-L1111</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1532-L1564</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="PreparedLaunch  ·  保存已验证的函数与配置" ID="ID_cr000000000000000000000387" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t164">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>PreparedLaunch  ·  cuda-core</p>
                <p>持有编译后的 Function、校验过的原始配置和内核标记。将设备与函数上限、共享内存和驻留查询放进准备阶段以便复用。</p>
                <p>调用时先复核流上下文，再检查当次长度。即使准备对象完全没变，也可以让三次调用分别成功、关系失败、算术溢出。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L869-L873</p>
                <p>CudaModuleKernel  →  生成方法  →  PreparedLaunch。受检同步方法的参数是特定标记的 PreparedLaunch。先检查流与关系，再按原始顺序打包。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L630-L691</p>
                <p>PreparedLaunch  →  保留副本  →  LaunchConfig。内部存的是校验后的三维数值。__raw_config 取出副本，无法借此变更已准备的对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L864-L882</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1038-L1057</p>
                <p>PreparedLaunch  →  受约束  →  KernelLaunchContract。C 指定哪份契约有效。准备入口只接受 C::Config，转换后与 C::SPEC 配对检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L864-L873</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L885-L905</p>
                <p>PreparedLaunch  →  按表校验  →  LaunchContractSpec。先确认声明与形状，再核对设备和函数。准备对象通过类型关联访问 SPEC，无需拷贝一份完整契约。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L899-L930</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1075-L1098</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="KernelLaunchContract  ·  内核身份对应一种配置" ID="ID_cr000000000000000000000388" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t159">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>KernelLaunchContract  ·  cuda-core</p>
                <p>通过 Config 把 1D、2D 或 3D 配置绑到具体内核标记，通过 SPEC 提供这一实例的限制。类型相同才能交给对应的受检方法。</p>
                <p>这个 trait 有公开接口，真实函数和描述的对应仍由宏与隐藏的 unsafe 准备入口负责。不能靠拼出一个相同名字获得保证。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L335-L341</p>
                <p>CudaModuleLaunchContract  →  生成实现  →  KernelLaunchContract。domain 决定关联类型，固定块、架构和坐标等条件被写入实现的 SPEC。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L189-L220</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L259-L286</p>
                <p>PreparedLaunch  →  受约束  →  KernelLaunchContract。C 指定哪份契约有效。准备入口只接受 C::Config，转换后与 C::SPEC 配对检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L864-L873</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L885-L905</p>
                <p>KernelLaunchContract  →  生成条件  →  CoordinateRequirement。生成的实现选择是否调用 with_u32_coordinates，给对应的主机检查附加逐轴范围条件。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L266-L285</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L286-L295</p>
                <p>KernelLaunchContract  →  关联常量  →  LaunchContractSpec。SPEC 的类型是 LaunchContractSpec。它没有以一个实例字段的形式塞进所有准备对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L333-L341</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L270-L286</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="BlockRequirement  ·  固定形状或总数上限" ID="ID_cr000000000000000000000389" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t155">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>BlockRequirement  ·  cuda-core</p>
                <p>Exact 比较三元组，MaxThreads 比较乘积。相同的 256 个线程可以排成一行、十六行或者八乘八的四层。</p>
                <p>只用 X 轴编号会忽略 Y 和 Z。相同线程总数的程序可以具备完全不同的写入冲突性质。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L171-L186</p>
                <p>LaunchContractSpec  →  块要求  →  BlockRequirement。block 是枚举值。固定形状逐轴相等和限制乘积走两个不同分支。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L236-L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1090-L1111</p>
                <p>BlockRequirement  →  检查实值  →  LaunchConfig。验证器把声明中的条件作用于配置的 block_dim，原始配置本身没有指定内核。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1090-L1111</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1532-L1564</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="LaunchContractSpec  ·  可重用的启动前提" ID="ID_cr000000000000000000000390" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t158">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LaunchContractSpec  ·  cuda-core</p>
                <p>主机按内核名、块、动态共享要求、簇、协作、架构与坐标范围核对一次。共享区间按承诺上界核对容量，具体占用用实际请求求值。</p>
                <p>静态检查通过，设备仍可能放不下这个函数。缓冲区长度也不会保存在这份常量里，实际参数只能在每次调用时检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L236-L244</p>
                <p>PreparedLaunch  →  按表校验  →  LaunchContractSpec。先确认声明与形状，再核对设备和函数。准备对象通过类型关联访问 SPEC，无需拷贝一份完整契约。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L899-L930</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1075-L1098</p>
                <p>LaunchContractSpec  →  块要求  →  BlockRequirement。block 是枚举值。固定形状逐轴相等和限制乘积走两个不同分支。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L236-L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1090-L1111</p>
                <p>LaunchContractSpec  →  坐标要求  →  CoordinateRequirement。coordinates 决定是否额外执行 validate_u32_coordinates。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L236-L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1086-L1088</p>
                <p>KernelLaunchContract  →  关联常量  →  LaunchContractSpec。SPEC 的类型是 LaunchContractSpec。它没有以一个实例字段的形式塞进所有准备对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L333-L341</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L270-L286</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CoordinateRequirement  ·  允许 32 位坐标运算" ID="ID_cr000000000000000000000391" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t157">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CoordinateRequirement  ·  cuda-core</p>
                <p>U32 模式要求针对每一轴，网格数乘块宽不大于 2³²。位置从零起算，最后一项最多是 u32 的最大值。</p>
                <p>两个坐标分别可表示，不保证它们的展平地址、还要乘元素字节数的偏移也适合 u32。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L222-L228</p>
                <p>KernelLaunchContract  →  生成条件  →  CoordinateRequirement。生成的实现选择是否调用 with_u32_coordinates，给对应的主机检查附加逐轴范围条件。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L266-L285</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L286-L295</p>
                <p>LaunchContractSpec  →  坐标要求  →  CoordinateRequirement。coordinates 决定是否额外执行 validate_u32_coordinates。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L236-L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1086-L1088</p>
                <p>CoordinateRequirement  →  提供前提  →  ThreadIndex32。主机完成逐轴核对，设备另一条展开路径要求窄坐标作用域。两边共享条件，没有传递这个枚举对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1168-L1188</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L771-L784</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="IndexFormula  ·  按作用域生成索引" ID="ID_cr000000000000000000000392" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t404">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>IndexFormula  ·  cuda-device</p>
                <p>只有固定一维和常量行宽二维实现了这条一步访问路径。from_scope 先生成本线程的候选索引，在没有位置时返回 None。</p>
                <p>运行期行宽存在切片里，单凭作用域没有这份值。warp 槽虽是线性下标，也不能仅凭是否线性就推断实现了本 trait。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L112-L119</p>
                <p>IndexFormula  →  借用  →  LaunchContext。两个 from_scope 实现接收相同形态的作用域引用，按索引空间进入相应的内部函数。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L103-L144</p>
                <p>IndexFormula  →  可选返回  →  ThreadIndex。一步访问先调用 from_scope 取得本线程位置，在有效时返回引用和同一份索引。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L112-L144</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L636-L655</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="LaunchContext  ·  内核局部的启动事实" ID="ID_cr000000000000000000000393" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t406">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LaunchContext  ·  cuda-device</p>
                <p>宏按启动属性生成 Domain 和 Coordinates，生命期绑定到函数内局部值。设备 helper 的新作用域会回到未知维数和普通坐标。</p>
                <p>给没有主机准备边界的函数凭空构造窄坐标，会绕过保证乘加可表示的前提。可由调用者传入已经检查的索引。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L175-L184</p>
                <p>IndexFormula  →  借用  →  LaunchContext。两个 from_scope 实现接收相同形态的作用域引用，按索引空间进入相应的内部函数。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L103-L144</p>
                <p>ThreadIndex32  →  要求一维  →  LaunchContext。ThreadIndex32 的私有构造函数只接受携带特定域与位宽的局部上下文引用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L428-L439</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L847-L869</p>
                <p>ThreadIndex  →  借用期限  →  LaunchContext。new 的签名令凭据无法活过局部作用域。结构中存的是标记，并没有保存指向作用域的运行期地址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L294-L321</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L394-L429</p>
                <p>CudaModuleLaunchContract  →  同源生成  →  LaunchContext。模块宏汇总主机侧契约。内核宏独立读取相同属性或展开后的标记，选出设备侧作用域类型，二者没有运行时传参。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L30-L42</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L462-L490</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ThreadIndex32  ·  把乘加留在 32 位" ID="ID_cr000000000000000000000394" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t409">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ThreadIndex32  ·  cuda-device</p>
                <p>一维窄坐标 API 要求 Domain1 和 U32Coordinates。最坏情况已经由主机检查，设备可用 32 位乘加计算完整的数学结果。</p>
                <p>索引不溢出与它小于某个数组长度仍是两件事。申请元素时还要看目标。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L422-L426</p>
                <p>CoordinateRequirement  →  提供前提  →  ThreadIndex32。主机完成逐轴核对，设备另一条展开路径要求窄坐标作用域。两边共享条件，没有传递这个枚举对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/launch.rs#L1168-L1188</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L771-L784</p>
                <p>ThreadIndex32  →  要求一维  →  LaunchContext。ThreadIndex32 的私有构造函数只接受携带特定域与位宽的局部上下文引用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L428-L439</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L847-L869</p>
                <p>DisjointSlice  →  申请元素  →  ThreadIndex32。一维视图另有 element_thread32，核对目标范围之后返回和父借用绑定的 InBoundsMut32。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/view.rs#L1131-L1149</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Runtime2DIndex  ·  保存行列，延后展平" ID="ID_cr000000000000000000000395" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t405">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Runtime2DIndex  ·  cuda-device</p>
                <p>行列各占 32 位。生成时先检查来源切片的行宽，实际取值时再按目标切片的行宽计算。这个空间没有暴露普通扁平 get。</p>
                <p>生成时若直接展平，行宽 5 的第 1 行第 0 列和行宽 100 的第 0 行第 5 列都会得到 5。两份凭据交给同一目标就会相撞。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L165</p>
                <p>ThreadIndex  →  特化解包  →  Runtime2DIndex。当 IndexSpace 是 Runtime2DIndex 时，提供 row 和 col 来解释压在同一字里的坐标。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L371-L402</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L737-L769</p>
                <p>DisjointSlice  →  按目标宽  →  Runtime2DIndex。只有列在行内时才按目标自己的宽度计算偏移，最后还要查元素总数。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L517-L571</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L709-L724</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ThreadIndex  ·  带来源的线程位置" ID="ID_cr000000000000000000000396" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t408">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ThreadIndex  ·  cuda-device</p>
                <p>只有 raw 携带运行值。另用索引空间、作用域和线程限制约束它的使用。普通路径用 usize 最大值标记无效。一部分空间存坐标，一部分空间存线性下标。</p>
                <p>get 可以拿到裸整数，包含无效哨兵。对另一个输入做下标访问时仍需证明长度。warp 只允许每组 lane 0 取得写位置。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L294-L299</p>
                <p>ThreadIndex  →  借用期限  →  LaunchContext。new 的签名令凭据无法活过局部作用域。结构中存的是标记，并没有保存指向作用域的运行期地址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L294-L321</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L394-L429</p>
                <p>ThreadIndex  →  特化解包  →  Runtime2DIndex。当 IndexSpace 是 Runtime2DIndex 时，提供 row 和 col 来解释压在同一字里的坐标。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L371-L402</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L737-L769</p>
                <p>DisjointSlice  →  消费索引  →  ThreadIndex。必须先有与空间匹配的凭据，再由当前视图检查，成功才得到临时独占引用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L583</p>
                <p>IndexFormula  →  可选返回  →  ThreadIndex。一步访问先调用 from_scope 取得本线程位置，在有效时返回引用和同一份索引。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/thread.rs#L112-L144</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L636-L655</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DisjointSlice  ·  真正构造独占引用的地方" ID="ID_cr000000000000000000000397" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t365">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DisjointSlice  ·  cuda-device</p>
                <p>保留底层指针、元素数、可选布局信息与可变借用。只有元素非零大小、凭据有效且位置落在范围内才形成引用。动态二维还要先检查列界。</p>
                <p>索引唯一只保障这一份视图内的分工。重叠视图、释放过早和跨流写冲突还需分别由构造端和运行时处理。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L179-L188</p>
                <p>DisjointSlice  →  消费索引  →  ThreadIndex。必须先有与空间匹配的凭据，再由当前视图检查，成功才得到临时独占引用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L487-L500</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L553-L583</p>
                <p>DisjointSlice  →  申请元素  →  ThreadIndex32。一维视图另有 element_thread32，核对目标范围之后返回和父借用绑定的 InBoundsMut32。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/view.rs#L1131-L1149</p>
                <p>CudaModuleParam  →  核对布局  →  DisjointSlice。宏利用拼写选择是否有宽度槽，封闭 trait 再核对声明的实际设备类型与启动域。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L349-L407</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L273-L306</p>
                <p>DisjointSlice  →  按目标宽  →  Runtime2DIndex。只有列在行内时才按目标自己的宽度计算偏移，最后还要查元素总数。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L517-L571</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L709-L724</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="D  编译器怎样交接一份内核" ID="ID_cr000000000000000000000414" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#d" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>两个 CollectedFunction 同名，跨过接口时多带了什么？</p>
              <p>从最上排分出主机与设备。中间两项同名，分别属于 rustc 后端和导入器。最后一排把磁盘上的产物变成待嵌入的字节。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="CudaCodegenConfig  ·  整次编译的入口设置" ID="ID_cr000000000000000000000399" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3134">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CudaCodegenConfig  ·  rustc_codegen_cuda</p>
                <p>从环境读取后端选择、输出目录、调试开关和负责产出设备包的 crate 名单。把选择器错误也保留，等到 rustc 能报告诊断时再取出。</p>
                <p>作用域缓存协议和目标的指针宽度检查要在过滤前完成。否则一个暂时跳过的 crate 可能在下次构建中被错误复用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L383-L403</p>
                <p>CudaCodegenBackend  →  读取配置  →  CudaCodegenConfig。插件初始化时一同保存编译设置与宿主 LLVM 后端。后续按当前 crate 选择是否出设备包。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L365-L369</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1473-L1487</p>
                <p>CudaCodegenConfig  →  具体化  →  DeviceCodegenConfig。重用开关和后端选择，加入本 crate 的输出名字和具体目录。owner 筛选已经完成。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L776-L790</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L349-L368</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CudaCodegenBackend  ·  拦截后再交回宿主" ID="ID_cr000000000000000000000400" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3132">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CudaCodegenBackend  ·  rustc_codegen_cuda</p>
                <p>编译器插件持有原生 LLVM 后端。共用宿主的类型检查和优化 MIR，先处理设备路径，再委托宿主。最终由 join_codegen 追加用于嵌入的对象。</p>
                <p>宿主目标的布局和部分 MIR 优化已生效。设备编译失败必须传给 rustc，否则宿主链接可能成功而设备代码已过期。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L365-L369</p>
                <p>CudaCodegenBackend  →  读取配置  →  CudaCodegenConfig。插件初始化时一同保存编译设置与宿主 LLVM 后端。后续按当前 crate 选择是否出设备包。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L365-L369</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1473-L1487</p>
                <p>CudaCodegenBackend  →  装箱返回  →  CudaOngoingCodegen。codegen_crate 保存 LLVM 的进行中任务与对象列表。join_codegen 取回原类型，先等 LLVM，后追加普通对象模块。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L953-L996</p>
                <p>CudaCodegenBackend  →  发现根  →  DeviceCollector。先统计 CGU 中的设备符号，再通过 collect_device_functions 新建工作队列。后端本身不长期持有收集器。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L639-L659</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L744-L749</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1252</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CudaOngoingCodegen  ·  两条路径在链接前汇合" ID="ID_cr000000000000000000000401" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3133">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CudaOngoingCodegen  ·  rustc_codegen_cuda</p>
                <p>一个类型擦除的宿主任务，外加一组需要链接的对象路径。等标准后端生成完原有模块，再把额外对象作为普通模块追加进去。</p>
                <p>拿到对象路径还要解决库归档成员会不会被抽取的问题。锚点要在写对象时就和生成的加载入口配对。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L371-L374</p>
                <p>CudaCodegenBackend  →  装箱返回  →  CudaOngoingCodegen。codegen_crate 保存 LLVM 的进行中任务与对象列表。join_codegen 取回原类型，先等 LLVM，后追加普通对象模块。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L953-L996</p>
                <p>DeviceCodegenResult  →  嵌入对象  →  CudaOngoingCodegen。载荷经设备包序列化后写成宿主可链接对象。跨到 join 阶段的是对象文件路径，设备模块尚未在运行时加载。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L883-L903</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L953-L961</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1108-L1124</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceCodegenConfig  ·  本 crate 的设备输出" ID="ID_cr000000000000000000000402" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3127">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceCodegenConfig  ·  rustc_codegen_cuda</p>
                <p>输出名、目录和几个观察点都已具体化。桥接代码再从 rustc 会话补上调试策略，读取浮点和目标选项，交给导入器。</p>
                <p>两个 rustc 进程可能共用一个输出名。输出锁要跨过写出到读回的整个区间，单独保护一次 write 无法防止中途覆盖。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L349-L368</p>
                <p>CudaCodegenConfig  →  具体化  →  DeviceCodegenConfig。重用开关和后端选择，加入本 crate 的输出名字和具体目录。owner 筛选已经完成。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L776-L790</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L349-L368</p>
                <p>DeviceCodegenConfig  →  补充策略  →  PipelineConfig。从当前编译会话和环境补上设备架构、调试和数值语义。加入本次 crate 的全局命名区分值。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1032-L1046</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1246-L1285</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceCollector  ·  追踪被设备调用的实例" ID="ID_cr000000000000000000000403" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3121">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceCollector  ·  rustc_codegen_cuda</p>
                <p>用待办队列和已见符号处理重复及递归。另存已用导出名和首次发现位置，让重复实例判断、外部命名和错误归属各有依据。</p>
                <p>泛型函数的同一个 DefId 能有多个具体实例。用 DefId 去重会漏掉实际需要的代码。没有调用边的显式导出还要另外加根。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1629-L1657</p>
                <p>CudaCodegenBackend  →  发现根  →  DeviceCollector。先统计 CGU 中的设备符号，再通过 collect_device_functions 新建工作队列。后端本身不长期持有收集器。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L639-L659</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L744-L749</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1224-L1252</p>
                <p>DeviceCollector  →  完成收集  →  CollectionResult。collect 消费收集器并移出结果。外围再补跨包合并标志与 Tile 描述。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1746</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1816-L1838</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1443-L1447</p>
                <p>DeviceCollector  →  排队处理  →  CollectedFunction。worklist 和 result 都存收集器版本的函数。诊断来源使用与去重相同的符号身份。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1629-L1645</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1745</p>
                <p>DeviceCollector  →  另行去重  →  DeviceExternDecl。收集的 extern 以 DefId 去重，再用定义查不可展开栈的 C 调用约定、参数和返回类型。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1644-L1649</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L970-L1007</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CollectionResult  ·  要生成哪些定义与声明" ID="ID_cr000000000000000000000404" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3116">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CollectionResult  ·  rustc_codegen_cuda</p>
                <p>除了可达函数与外部声明，还保存延迟合并需求和 Tile 导出描述。它们决定能否提前变成最终二进制，哪些数据另写给 tilelib。</p>
                <p>局部实例已经齐备，仍可能依赖其他包。太早把它们各自封成最终 cubin，就失去了后续合并和解析符号的机会。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L528-L548</p>
                <p>DeviceCollector  →  完成收集  →  CollectionResult。collect 消费收集器并移出结果。外围再补跨包合并标志与 Tile 描述。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1746</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1816-L1838</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1443-L1447</p>
                <p>CollectionResult  →  外部声明  →  DeviceExternDecl。设备外部定义可能还在别处。只要这组声明非空就要传给提前编译的条件检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L486-L495</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L528-L548</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L751-L760</p>
                <p>CollectionResult  →  可达定义  →  CollectedFunction。functions 持有全部已收集实例。标记为 kernel 的那部分还将成为预期可加载的入口。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L528-L548</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L773-L778</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="PipelineConfig  ·  导入器接收的完整策略" ID="ID_cr000000000000000000000405" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2446">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>PipelineConfig  ·  mir-importer</p>
                <p>以本次生成的设置为基础，加入架构及来源、FMA 策略、调试静态量和模块区分值。决定应该输出哪种产物，也决定哪些信息还能留给下一步。</p>
                <p>只靠函数名给全局量命名不够。共享依赖在不同 crate 中各生成一份时，加载器可能要把两份 PTX 拼在一起。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L190-L271</p>
                <p>DeviceCodegenConfig  →  补充策略  →  PipelineConfig。从当前编译会话和环境补上设备架构、调试和数值语义。加入本次 crate 的全局命名区分值。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1032-L1046</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1246-L1285</p>
                <p>PipelineConfig  →  决定输出  →  CompilationResult。同一组输出候选路径会随编译策略选中不同产物。返回时路径与类别成对出现。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L677-L719</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L729-L749</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CollectedFunction  ·  收集器中的具体函数" ID="ID_cr000000000000000000000406" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3113">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CollectedFunction  ·  rustc_codegen_cuda</p>
                <p>第一份同名类型仍握着带编译上下文生命期的 rustc_middle 实例、是否是 kernel 和导出名。后两项分别控制入口类别和外部身份。</p>
                <p>宿主为了让收集器看见泛型实例而设置的禁止内联，若原样带到设备端，会限制设备优化。桥接层要分辨属性的意图。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L461-L479</p>
                <p>DeviceCollector  →  排队处理  →  CollectedFunction。worklist 和 result 都存收集器版本的函数。诊断来源使用与去重相同的符号身份。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1629-L1645</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1730-L1745</p>
                <p>CollectedFunction  →  换实例  →  CollectedFunction。rustc_internal::stable 转换实例。连同导出名和 kernel 标记加入作用域、语句、后继和内联意图。无实际作用的析构 shim 在这里还有一道过滤。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1178-L1231</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L73-L105</p>
                <p>CollectionResult  →  可达定义  →  CollectedFunction。functions 持有全部已收集实例。标记为 kernel 的那部分还将成为预期可加载的入口。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L528-L548</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L773-L778</p>
                <p>CollectedFunction  →  按实例算  →  DeviceMonoReachability。转换之前仍能取得每个实例的 rustc MIR，据此计算分支。不同泛型特化的后继可以不同。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L201-L219</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1124-L1127</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceExternDecl  ·  外部设备函数的承诺" ID="ID_cr000000000000000000000407" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3114">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceExternDecl  ·  rustc_codegen_cuda</p>
                <p>声明只记录 DefId、导出名和效果。桥接时仍有 TyCtxt，可以检查调用约定、递归剥离透明类型，并按参数、返回和所指内存区分表示。</p>
                <p>同为布尔值，按值时在此路径用带零扩展的 i1，作为内存里的值则用 i8。这里讨论的是外部设备调用，启动入口另有打包规则。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L486-L495</p>
                <p>CollectionResult  →  外部声明  →  DeviceExternDecl。设备外部定义可能还在别处。只要这组声明非空就要传给提前编译的条件检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L486-L495</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L528-L548</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L751-L760</p>
                <p>DeviceCollector  →  另行去重  →  DeviceExternDecl。收集的 extern 以 DefId 去重，再用定义查不可展开栈的 C 调用约定、参数和返回类型。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1644-L1649</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L970-L1007</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CompilationResult  ·  明确写出要消费的文件" ID="ID_cr000000000000000000000408" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2445">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CompilationResult  ·  mir-importer</p>
                <p>导入器交还的关键是一对产物类别和确切路径。另有目标、启动上限、警告及浮点策略。展开下方的混合参数例子，可以对照两种实际入口。</p>
                <p>.ptx 路径字段可能仍有值而文件并不存在。按候选文件名猜测会误拿旧 PTX。IR 模式先发选项与预期内核，最后发布目标记录。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L168-L187</p>
                <p>PipelineConfig  →  决定输出  →  CompilationResult。同一组输出候选路径会随编译策略选中不同产物。返回时路径与类别成对出现。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L677-L719</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L729-L749</p>
                <p>CollectedFunction  →  逐一翻译  →  CompilationResult。输入函数依次被翻译、验证、收拢到模块。输出按入口名保留源 launch bounds，用于稍后的资源报告。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L594-L635</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L653-L666</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L706-L727</p>
                <p>CompilationResult  →  返回结果  →  DeviceCodegenResult。内层成功后从确切路径读取字节，保留策略和警告，只有 PTX 另行尝试 UTF-8 解码。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1311-L1326</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1343-L1353</p>
                <p>CompilationResult  →  按路径读  →  DeviceCodegenArtifact。先映射格式再读 artifact_path。回归测试在同一目录保留旧 PTX，确认实际选中声明的 NVVM IR。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1402-L1425</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1479-L1505</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CollectedFunction  ·  导入器中的具体函数" ID="ID_cr000000000000000000000409" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2439">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CollectedFunction  ·  mir-importer</p>
                <p>第二份同名类型拥有 rustc_public 实例。另有块数、实际后继边、内联意图、作用域和语句调试记录。这样导入器无需重新执行 rustc 的全部判断。</p>
                <p>桥接两边的块和语句编号必须对应。参数进入 LLVM 前又要换一次编号。下面选一个 Rust 参数，追踪它占据的物理位置。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L73-L105</p>
                <p>CollectedFunction  →  换实例  →  CollectedFunction。rustc_internal::stable 转换实例。连同导出名和 kernel 标记加入作用域、语句、后继和内联意图。无实际作用的析构 shim 在这里还有一道过滤。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1178-L1231</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L73-L105</p>
                <p>DeviceMonoReachability  →  复制后继  →  CollectedFunction。导入器取得块数和各块后继列表的副本。原始结构本身没有作为字段嵌进去。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L181-L219</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1124-L1127</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1219-L1228</p>
                <p>CollectedFunction  →  逐一翻译  →  CompilationResult。输入函数依次被翻译、验证、收拢到模块。输出按入口名保留源 launch bounds，用于稍后的资源报告。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L594-L635</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L653-L666</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L706-L727</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceMonoReachability  ·  带上允许通过的边" ID="ID_cr000000000000000000000410" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3110">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceMonoReachability  ·  rustc_codegen_cuda</p>
                <p>记录原始块数和每个块在本次特化下的后继。对运行期检查按设备策略另选目标。导入器可以交叉核对，再按具体设备能力收窄。</p>
                <p>只看通用函数体的所有分支，会把明知不可达的调用当成设备依赖。只带可达块集合又会丢掉哪个前驱能走到哪个后继。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L176-L179</p>
                <p>DeviceMonoReachability  →  复制后继  →  CollectedFunction。导入器取得块数和各块后继列表的副本。原始结构本身没有作为字段嵌进去。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L181-L219</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1124-L1127</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1219-L1228</p>
                <p>CollectedFunction  →  按实例算  →  DeviceMonoReachability。转换之前仍能取得每个实例的 rustc MIR，据此计算分支。不同泛型特化的后继可以不同。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L201-L219</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1124-L1127</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceCodegenResult  ·  将代码与诊断交还插件" ID="ID_cr000000000000000000000411" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3124">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceCodegenResult  ·  rustc_codegen_cuda</p>
                <p>除了可选载荷，还要保存导出的调试级别、FMA 策略、上限和循环注解警告。提前编译时资源用量能够重新关联到源码里的内核。</p>
                <p>路径只是记录。若文件不存在，读回阶段可以返回空载荷，但必须出包的外层会在宿主编译前拒绝它。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L289-L330</p>
                <p>CompilationResult  →  返回结果  →  DeviceCodegenResult。内层成功后从确切路径读取字节，保留策略和警告，只有 PTX 另行尝试 UTF-8 解码。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1311-L1326</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1343-L1353</p>
                <p>DeviceCodegenResult  →  可选载荷  →  DeviceCodegenArtifact。文件不存在时内部结果可以没有 artifact。这个可选性到要求设备包的外层就结束了。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L309-L329</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L883-L914</p>
                <p>DeviceCodegenResult  →  嵌入对象  →  CudaOngoingCodegen。载荷经设备包序列化后写成宿主可链接对象。跨到 join 阶段的是对象文件路径，设备模块尚未在运行时加载。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L883-L903</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L953-L961</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1108-L1124</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceCodegenArtifact  ·  携带实际待嵌入字节" ID="ID_cr000000000000000000000412" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3126">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceCodegenArtifact  ·  rustc_codegen_cuda</p>
                <p>选中一个产物之后把它读入内存，保留文件名和格式。外层决定原样封装或经严格检查再替换为提前编译的 cubin。</p>
                <p>若磁盘上有同名的旧 PTX，读回逻辑只看流水线声明的路径。这个约束有放置旧文件的专门回归测试。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L340-L344</p>
                <p>DeviceCodegenResult  →  可选载荷  →  DeviceCodegenArtifact。文件不存在时内部结果可以没有 artifact。这个可选性到要求设备包的外层就结束了。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L309-L329</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L883-L914</p>
                <p>DeviceCodegenArtifact  →  格式标签  →  DeviceCodegenArtifactKind。kind 与字节同在。由它选择包内的 payload 类型，不用识别扩展名。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L332-L344</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1063-L1074</p>
                <p>CompilationResult  →  按路径读  →  DeviceCodegenArtifact。先映射格式再读 artifact_path。回归测试在同一目录保留旧 PTX，确认实际选中声明的 NVVM IR。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1402-L1425</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1479-L1505</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="DeviceCodegenArtifactKind  ·  区分文本、中间码与成品" ID="ID_cr000000000000000000000413" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3125">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>DeviceCodegenArtifactKind  ·  rustc_codegen_cuda</p>
                <p>四个格式标签是下游共用的词汇。这里把导入器的类别映射成插件自己的类别，再交给打包和加载协议。</p>
                <p>枚举含四项并不表示每条编译路径都能直接生成四种文件。当前 run_pipeline 返回分支列出 PTX、NVVM IR 和 cubin。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L333-L338</p>
                <p>DeviceCodegenArtifact  →  格式标签  →  DeviceCodegenArtifactKind。kind 与字节同在。由它选择包内的 payload 类型，不用识别扩展名。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L332-L344</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1063-L1074</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="E  张量、特化与启动检查" ID="ID_cr000000000000000000000430" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#e" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>同样大小的输入会编译三次，大小不同的输入却能共用一个键？</p>
              <p>先从视图找真实地址，向右看特化条件。下方的缓存同时交回代码和条件。最底一排含可选的 CPU 准备流程。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="StorageHandle  ·  能写之前先查底层别名" ID="ID_cr000000000000000000000415" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4490">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>StorageHandle  ·  cutile</p>
                <p>同一个存储句柄内部有实际存储和独立的用户所有者计数。即便另一个视图有自己的形状，存储仍可能共享。</p>
                <p>异步保活的内部引用也会增加一些计数。仅凭外层 Arc 剩一个持有人，无法证明当前可以独占底层分配。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L546-L549</p>
                <p>Tensor  →  持有  →  StorageHandle。张量把 StorageHandle 放在自己里面，内部可共享分配。再查存储是否唯一，才能交出可写分区。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L536-L585</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L859-L865</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Tensor  ·  把数据位置和解释绑在一起" ID="ID_cr000000000000000000000416" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4495">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Tensor  ·  cutile</p>
                <p>存储、形状、步长和特化信息同时移动。把元素个数和布局分开，使连续变形与带洞切片能有不同的准入条件。</p>
                <p>长度四、步长十的 f32 在逻辑上只有 16 字节，最后一个元素的末尾却在第 124 字节。外部所有者要提供后一个范围。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L859-L865</p>
                <p>Tensor  →  持有  →  StorageHandle。张量把 StorageHandle 放在自己里面，内部可共享分配。再查存储是否唯一，才能交出可写分区。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L536-L585</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L859-L865</p>
                <p>Partition  →  包住输出  →  Tensor。Partition 的 object 是泛型字段。这里选取自有 Tensor 或可变借用 Tensor 的实例，不要求所有分区都拥有整张表。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L259-L269</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1770-L1800</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1829-L1843</p>
                <p>TensorView  →  借用基底  →  Tensor。视图借用 base。提交时保活基存储，实际地址却是基指针加本视图的累计偏移。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1615-L1621</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2510-L2536</p>
                <p>Tensor  →  自带提示  →  SpecializationBits。自有张量也带一份 spec。带偏移的视图不能直接照搬这份记录。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L859-L865</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1028-L1060</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Partition  ·  输出覆盖了哪些块" ID="ID_cr000000000000000000000417" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4485">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Partition  ·  cutile</p>
                <p>在原对象外面保留分区形状、分区步长和覆盖约束。普通分区提供确切网格，前缀分区只提供每轴上界。</p>
                <p>部分覆盖允许保留未写区域。若把上界自动当网格，就替调用者扩大了写入范围。只有前缀约束时推断会拒绝。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L259-L269</p>
                <p>Partition  →  包住输出  →  Tensor。Partition 的 object 是泛型字段。这里选取自有 Tensor 或可变借用 Tensor 的实例，不要求所有分区都拥有整张表。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L259-L269</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1770-L1800</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1829-L1843</p>
                <p>Partition  →  借取提示  →  SpecializationBits。分区从内层输出借到 spec，按是否单位步长产生 1 或 −1 提示。分区向量还另有用途。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2149-L2159</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2209-L2224</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="LaunchSite  ·  记住最近的一次解析" ID="ID_cr000000000000000000000418" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4514">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LaunchSite  ·  cutile</p>
                <p>每个生成的启动位置只存最近一项，读锁下比较变化的条件。相同就取函数和校验器，省去构造完整键、查询工具链和编译的成本。</p>
                <p>来回切换两种特化会不断更换这一项，进程内共享缓存仍可命中。已热的启动点也不会逐次重读工具链环境。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L459-L461</p>
                <p>LaunchSite  →  只存一项  →  SiteResolution。一个读写锁包住 Option 和 Arc。读取查世代与实际条件。替换只改本站点，其他线程仍可从全局找到各自特化。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L459-L482</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L520-L553</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L42-L91</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="TensorView  ·  从起点算对齐" ID="ID_cr000000000000000000000419" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4498">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>TensorView  ·  cutile</p>
                <p>视图借用基张量，拥有自己的形状、步长、累计字节偏移与特化信息。继续切片或变形后，实际传给设备的指针与产生对齐提示的指针必须相同。</p>
                <p>固定 128×128 输出，输入只移一个 f32，原先 16 字节的对齐就只剩 4 字节。换到第 3 个偏移，又会与第 1 个共用一类。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1615-L1621</p>
                <p>TensorView  →  借用基底  →  Tensor。视图借用 base。提交时保活基存储，实际地址却是基指针加本视图的累计偏移。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1615-L1621</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2510-L2536</p>
                <p>TensorView  →  保存提示  →  SpecializationBits。1、3、5 个 f32 的偏移都让地址只剩 4 字节对齐，视图按实际偏移重算这份记录。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1615-L1621</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1655-L1709</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L151-L171</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="SpecializationBits  ·  只留下代码用得到的差异" ID="ID_cr000000000000000000000420" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4159">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>SpecializationBits  ·  cutile-compiler</p>
                <p>长度、步长的整除性按元素算，地址整除性按字节算。还记录哪些轴的步长为一以及元素间是否有不重叠保证。</p>
                <p>对齐提示封顶为 16，能合并一批地址，却不能据此保证跨张量访问合法。视图的实际长度和入口检查仍要保留。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L92-L105</p>
                <p>TensorView  →  保存提示  →  SpecializationBits。1、3、5 个 f32 的偏移都让地址只剩 4 字节对齐，视图按实际偏移重算这份记录。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1615-L1621</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1655-L1709</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L151-L171</p>
                <p>Partition  →  借取提示  →  SpecializationBits。分区从内层输出借到 spec，按是否单位步长产生 1 或 −1 提示。分区向量还另有用途。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2149-L2159</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L2209-L2224</p>
                <p>TileFunctionKey  →  按名保存  →  SpecializationBits。完整键含命名的 spec_args。另有 scalar_hints 和 stride_args。原始张量地址不作为逐次变化的身份。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L123-L131</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L412-L421</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L91-L105</p>
                <p>Tensor  →  自带提示  →  SpecializationBits。自有张量也带一份 spec。带偏移的视图不能直接照搬这份记录。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L859-L865</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tensor.rs#L1028-L1060</p>
                <p>SiteResolution  →  比较提示  →  SpecializationBits。按向量长度和每一项相等进行检查，步长是否为一也包含在内。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L465-L481</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L532-L540</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="SiteResolution  ·  缓存命中要取回什么" ID="ID_cr000000000000000000000421" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4515">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>SiteResolution  ·  cutile</p>
                <p>把同次解析所得函数和校验器放进同一份记录。另存设备、世代、特化条件、选项和库快照。一个命中就能拿到配对的两份结果。</p>
                <p>缓存清理须在执行静止后进行，世代变化只会使下次查询失效。它不会阻塞正在运行的 GPU 工作。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L465-L482</p>
                <p>LaunchSite  →  只存一项  →  SiteResolution。一个读写锁包住 Option 和 Arc。读取查世代与实际条件。替换只改本站点，其他线程仍可从全局找到各自特化。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L459-L482</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L520-L553</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/launch_site.rs#L42-L91</p>
                <p>SiteResolution  →  检查变化  →  TileLibrarySnapshot。有链接时核对各文件与库世代，没有链接时可丢弃文件列表，只查世代。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L477-L481</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L530-L543</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L428-L452</p>
                <p>SiteResolution  →  复用条件  →  Validator。启动点交回校验器。保留的是检查规则，实际判断使用此次形状和网格。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L479-L482</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L534-L543</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1332-L1356</p>
                <p>SiteResolution  →  比较提示  →  SpecializationBits。按向量长度和每一项相等进行检查，步长是否为一也包含在内。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L465-L481</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L532-L540</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="TileLibrarySnapshot  ·  让查键与链接使用同一批库" ID="ID_cr000000000000000000000422" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4173">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>TileLibrarySnapshot  ·  cutile-compiler</p>
                <p>保存默认库世代和按路径解析过的依赖。内存键用摘要，真正调用外部函数时再取链接列表。编译结束还要检查文件是否发生变化。</p>
                <p>检查依赖文件戳。Windows 分支拿不到 Unix 的设备号、inode 和变化时间。只对比文件戳不能证明任意两份内容相同。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L388-L396</p>
                <p>SiteResolution  →  检查变化  →  TileLibrarySnapshot。有链接时核对各文件与库世代，没有链接时可丢弃文件列表，只查世代。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L477-L481</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L530-L543</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L428-L452</p>
                <p>TileLibrarySnapshot  →  提供摘要  →  TileFunctionKey。构键时从选项里移除原始库列表，另收归并后的摘要。相同内容的同一规范路径不会因不同写法制造两次安装。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L396-L427</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L403-L418</p>
                <p>TileLibrarySnapshot  →  按需链接  →  KernelBinary。模块真正有外部调用才需要链接列表。所选列表进入 TileirasOptions，二进制另存是否实际链接。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L901-L924</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L346</p>
                <p>Specialization  →  保存快照  →  TileLibrarySnapshot。完整键用摘要，特化对象本身保留解析后的快照，避免编译阶段又去解析出不同结果。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L310-L319</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L402-L432</p>
                <p>PreparedKernel  →  再次核对  →  TileLibrarySnapshot。在耗时的准备到前台安装之间，重新构建过的库可能使结果失效。安装后还有一次校验。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L134-L155</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L185-L193</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="TileFunctionKey  ·  进程内判等的完整依据" ID="ID_cr000000000000000000000423" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4511">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>TileFunctionKey  ·  cutile</p>
                <p>完整键含模块与入口、泛型、张量与标量提示、常量网格、选项、设备和工具身份。用整个结构判等。相同提示下原始尺寸能变化。</p>
                <p>模块源摘要不包含任意依赖模块的内容。跨进程保存结果时还要对照实际序列化字节码、目标和链接输入。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L123-L151</p>
                <p>TileLibrarySnapshot  →  提供摘要  →  TileFunctionKey。构键时从选项里移除原始库列表，另收归并后的摘要。相同内容的同一规范路径不会因不同写法制造两次安装。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L396-L427</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L403-L418</p>
                <p>TileFunctionKey  →  按名保存  →  SpecializationBits。完整键含命名的 spec_args。另有 scalar_hints 和 stride_args。原始张量地址不作为逐次变化的身份。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L123-L131</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L412-L421</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/specialization.rs#L91-L105</p>
                <p>Specialization  →  保存键  →  TileFunctionKey。读取已有的 L1 结构时完全不调用 AST 提供者。该性质有一个遇调用就 panic 的反例测试。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L310-L330</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L2380-L2395</p>
                <p>TileFunctionKey  →  索引全局表  →  CompiledKernel。表按整个键定位共享槽，槽完成后才能取已安装内核。显示用短摘要不充当表的真实键。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L562-L594</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L708-L727</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1162-L1166</p>
                <p>PreparedKernel  →  安装身份  →  TileFunctionKey。准备与安装都按同一键。不能拿一个已准备的 cubin 去填另一种特化的槽。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L134-L144</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L167-L175</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Validator  ·  把证明留到实参到齐" ID="ID_cr000000000000000000000424" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t12">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Validator  ·  cuda-async</p>
                <p>参数约束和主机启动谓词一起交回。重复用同一段代码时，把本次根形状、内核可见视图和真实网格代入。</p>
                <p>下方 36 对形状都使用同一个缓存键。其中 15 对没有足够的行块。上一组通过检查，不能让下一组免检。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L83-L90</p>
                <p>SiteResolution  →  复用条件  →  Validator。启动点交回校验器。保留的是检查规则，实际判断使用此次形状和网格。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L479-L482</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L534-L543</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1332-L1356</p>
                <p>KernelBinary  →  携带条件  →  Validator。完成前端编译后才取校验器。部分需要主机在启动时执行的检查，直到编译具体访问时才能发现。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L789-L800</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L852-L869</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L913-L924</p>
                <p>CompiledKernel  →  同次加载  →  Validator。模块与函数随校验器一起缓存。把这份对象的定义与索引位置分开，避免下层依赖上游编译器类型。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L120-L130</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1026-L1033</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="KernelBinary  ·  主机上已经有可加载字节" ID="ID_cr000000000000000000000425" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4516">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>KernelBinary  ·  cutile</p>
                <p>先保存 cubin、字节码、有效参数、目标能力、第二阶段来源和校验器。普通启动与实验性准备任务都能使用这份结构。</p>
                <p>从磁盘读出的 cubin 仍可能被驱动拒绝。保留原字节码才有机会删除准确的条目并绕过读缓存再编译一次。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L789-L800</p>
                <p>KernelBinary  →  携带条件  →  Validator。完成前端编译后才取校验器。部分需要主机在启动时执行的检查，直到编译具体访问时才能发现。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L789-L800</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L852-L869</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L913-L924</p>
                <p>TileLibrarySnapshot  →  按需链接  →  KernelBinary。模块真正有外部调用才需要链接列表。所选列表进入 TileirasOptions，二进制另存是否实际链接。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L901-L924</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L346</p>
                <p>Specialization  →  未命中编译  →  KernelBinary。普通流程在 OnceCell 的初始化闭包内才恢复模块并求二进制。启用实验特性后可以加入相同键的 CPU 任务。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1146-L1195</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L913-L924</p>
                <p>PreparedKernel  →  共享产物  →  KernelBinary。SharedBinary 是携带租约的 Artifact。主机产物在准备结果被持有时仍可由普通启动使用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L11-L23</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L127-L139</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L85-L96</p>
                <p>KernelBinary  →  加载模块  →  CompiledKernel。根据来源选择是否重试，在正确的设备加载并查入口，交还模块、函数和原校验器。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L928-L951</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L961-L1007</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1026-L1033</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Specialization  ·  先解决身份，按需恢复源码" ID="ID_cr000000000000000000000426" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4513">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Specialization  ·  cutile</p>
                <p>保存 L1 键、可延后调用的模块 AST 构造函数、设置和库快照。只看已有特化的 L1 键，不需要跑前端。</p>
                <p>对启动器求键仍可能执行输入操作。对已有特化求 L2 键还要跑前端生成字节码。三个入口的成本要分开估算。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L310-L319</p>
                <p>Specialization  →  保存键  →  TileFunctionKey。读取已有的 L1 结构时完全不调用 AST 提供者。该性质有一个遇调用就 panic 的反例测试。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L310-L330</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L2380-L2395</p>
                <p>Specialization  →  未命中编译  →  KernelBinary。普通流程在 OnceCell 的初始化闭包内才恢复模块并求二进制。启用实验特性后可以加入相同键的 CPU 任务。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1146-L1195</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L913-L924</p>
                <p>KernelCompileJob  →  捕获输入  →  Specialization。前台核对架构和汇编器身份，捕获有效选项。真正 AST 的创建留给赢得编译权的那一个线程。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L25-L58</p>
                <p>Specialization  →  保存快照  →  TileLibrarySnapshot。完整键用摘要，特化对象本身保留解析后的快照，避免编译阶段又去解析出不同结果。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L310-L319</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L402-L432</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CompiledKernel  ·  把已加载模块和检查放在一起" ID="ID_cr000000000000000000000427" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t13">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CompiledKernel  ·  cuda-async</p>
                <p>cuda-async 定义已加载模块、函数和校验器的组合，cuTile 持有按键索引它的表。这样共享运行时无需依赖上层编译器自己的键类型。</p>
                <p>装载成功只证明取得了可查询的模块和入口。每次提交前的网格、实参、保活和跨流访问仍要重新处理。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L126-L130</p>
                <p>CompiledKernel  →  同次加载  →  Validator。模块与函数随校验器一起缓存。把这份对象的定义与索引位置分开，避免下层依赖上游编译器类型。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L120-L130</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1026-L1033</p>
                <p>PreparedKernel  →  按键安装  →  CompiledKernel。安装前再核实环境，进入同一个全局槽。已有结果时会复用，真正安装才增加计数。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L167-L204</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L185-L213</p>
                <p>TileFunctionKey  →  索引全局表  →  CompiledKernel。表按整个键定位共享槽，槽完成后才能取已安装内核。显示用短摘要不充当表的真实键。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L562-L594</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L708-L727</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1162-L1166</p>
                <p>KernelBinary  →  加载模块  →  CompiledKernel。根据来源选择是否重试，在正确的设备加载并查入口，交还模块、函数和原校验器。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L928-L951</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L961-L1007</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1026-L1033</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="PreparedKernel  ·  准备好，尚可选择何时安装" ID="ID_cr000000000000000000000428" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4534">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>PreparedKernel  ·  cutile</p>
                <p>实验特性下，准备者保留共享二进制、原键、有效选项和库快照。可以显式安装，也可以保留它直到一次普通启动接手。</p>
                <p>install 返回 true 表示已有安装可复用。为 false 时恰好是本次完成安装。CPU 结果被丢弃也不代表已加载的设备模块同时卸载。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L134-L139</p>
                <p>PreparedKernel  →  共享产物  →  KernelBinary。SharedBinary 是携带租约的 Artifact。主机产物在准备结果被持有时仍可由普通启动使用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L11-L23</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L127-L139</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/compilation_flights.rs#L85-L96</p>
                <p>KernelCompileJob  →  准备完成  →  PreparedKernel。成功后得到一个未必已装入 GPU 的结果。测试在独立工作线程的两次上下文查询都得到空。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L79-L118</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L161-L183</p>
                <p>PreparedKernel  →  按键安装  →  CompiledKernel。安装前再核实环境，进入同一个全局槽。已有结果时会复用，真正安装才增加计数。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L167-L204</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L185-L213</p>
                <p>PreparedKernel  →  安装身份  →  TileFunctionKey。准备与安装都按同一键。不能拿一个已准备的 cubin 去填另一种特化的槽。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L134-L144</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L167-L175</p>
                <p>PreparedKernel  →  再次核对  →  TileLibrarySnapshot。在耗时的准备到前台安装之间，重新构建过的库可能使结果失效。安装后还有一次校验。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L134-L155</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L185-L193</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="KernelCompileJob  ·  将 CPU 编译交给工作线程" ID="ID_cr000000000000000000000429" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t4533">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>KernelCompileJob  ·  cutile</p>
                <p>前台先从实际设备取得目标信息与特化。工作线程可按完整键与普通启动共享同一次 CPU 编译，不必接管 CUDA 上下文。</p>
                <p>实验特性才有这条路。等待者取消不应终止负责人的工作。负责人中断时仍在等待的线程可以用自己的闭包接手。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L32-L36</p>
                <p>KernelCompileJob  →  捕获输入  →  Specialization。前台核对架构和汇编器身份，捕获有效选项。真正 AST 的创建留给赢得编译权的那一个线程。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L25-L58</p>
                <p>KernelCompileJob  →  准备完成  →  PreparedKernel。成功后得到一个未必已装入 GPU 的结果。测试在独立工作线程的两次上下文查询都得到空。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel/preparation.rs#L79-L118</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/pipeline_preparation.rs#L161-L183</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="F  线程分工与真实访存" ID="ID_cr000000000000000000000446" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#f" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>线程拿到的四个格子都不相邻，为什么仍能一次搬完？</p>
              <p>先从左上沿线程任务走到中间的验证计划。底部两行解释地址，右边追到实际导出的指令。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="TiledCopy  ·  把全块分工写进类型" ID="ID_cr000000000000000000000431" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3191">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>TiledCopy  ·  cute-rs</p>
                <p>指令宽度、线程布局、值布局和源块布局都进入泛型。计划值不占运行时空间。目的布局留给调用时的共享张量。</p>
                <p>new 没有创建一张经过验证的表。只有实际组合确定并进入编译器后，才有足够信息检查两侧物理地址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L160-L163</p>
                <p>TiledCopy  →  选择线程  →  ThrCopy。计划被借用，给出的线程号存在返回值里。测试分别检查零大小、u32 大小和编号原样保留。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L160-L192</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L216-L221</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L384-L410</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="GlobalCopyTensor  ·  给源存储标出元素和角色" ID="ID_cr000000000000000000000432" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3189">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>GlobalCopyTensor  ·  cute-rs</p>
                <p>一个存储单元可装多个逻辑值。用独立的 Element、T 表达编码和底层位容器，再给 A 和 B 分配不同的 Role。</p>
                <p>角色只在带标签的接口上能帮忙。直接使用下方的底层载体，调用者仍要核对数据含义。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L45-L50</p>
                <p>GlobalCopyTensor  →  保存矩阵  →  GmemMatrix。carrier 是一份 GmemMatrix，源端的 PhantomData 令逻辑元素和角色参与静态类型检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L45-L60</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L67-L77</p>
                <p>GlobalCopyTensor  →  匹配角色  →  SharedTensor。同一个 copy 签名要求输入输出共享 Element、T 和 Role。全局行距和共享布局仍可各自表达。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L255</p>
                <p>ThrCopy  →  读取  →  GlobalCopyTensor。源视图按共享引用传入，复制调用只借出其 GmemMatrix。目标则需要可写借用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L263</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="GmemMatrix  ·  列数与行距各管一件事" ID="ID_cr000000000000000000000433" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3186">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>GmemMatrix  ·  cute-rs</p>
                <p>逻辑列数决定到哪里必须停止读取，物理行距决定下一行的起点。布局类型还能把行距的整除承诺交给编译器。</p>
                <p>最后一行即使有额外分配，也不能把 padding 读作矩阵内容。实际传入的行距必须满足类型承诺。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L68-L77</p>
                <p>GlobalCopyTensor  →  保存矩阵  →  GmemMatrix。carrier 是一份 GmemMatrix，源端的 PhantomData 令逻辑元素和角色参与静态类型检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L45-L60</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L67-L77</p>
                <p>CuteCopyG2SOp  →  展开源端  →  GmemMatrix。base、rows、cols、leading_dim 是四个单独的值。后端无需追踪构造函数才能计算地址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L350-L361</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L395-L407</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L37-L53</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ThrCopy  ·  选定一个线程的任务" ID="ID_cr000000000000000000000434" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3192">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ThrCopy  ·  cute-rs</p>
                <p>get_slice 留下一个 u32。copy 用同一组逻辑元素、存储类型与角色约束源和目的，再向下交出四个参数。</p>
                <p>get_slice 原样记下编号。两个线程误传同一编号时，编译器对理想分工的静态证明仍可通过。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L216-L221</p>
                <p>TiledCopy  →  选择线程  →  ThrCopy。计划被借用，给出的线程号存在返回值里。测试分别检查零大小、u32 大小和编号原样保留。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L160-L192</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L216-L221</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L384-L410</p>
                <p>ThrCopy  →  写入  →  SharedTensor。从目的视图借出可写的 SmemTile，向下传本线程编号。源和目的都不会被复制成额外的中间张量。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L263</p>
                <p>ThrCopy  →  导入操作  →  CuteCopyG2SOp。依次经过 copy_g2s 的具名编译入口与 emit_copy_g2s。后者形成一个有九个操作数的方言操作，没有在这一站算完设备地址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L257-L262</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L467-L483</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L311-L331</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L395-L418</p>
                <p>ThrCopy  →  读取  →  GlobalCopyTensor。源视图按共享引用传入，复制调用只借出其 GmemMatrix。目标则需要可写借用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L263</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="SharedTensor  ·  给既有共享区加上布局" ID="ID_cr000000000000000000000435" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3190">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>SharedTensor  ·  cute-rs</p>
                <p>把地址、容量和布局与逻辑元素及角色组合。编译器可以从 shared_tensor_overlay 识别这份视图的来源。</p>
                <p>封装不会申请共享空间。重用同一段区域前，要等前一次写入和消费都结束，且没有冲突的别名。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L84-L89</p>
                <p>GlobalCopyTensor  →  匹配角色  →  SharedTensor。同一个 copy 签名要求输入输出共享 Element、T 和 Role。全局行距和共享布局仍可各自表达。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L255</p>
                <p>ThrCopy  →  写入  →  SharedTensor。从目的视图借出可写的 SmemTile，向下传本线程编号。源和目的都不会被复制成额外的中间张量。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L263</p>
                <p>SharedTensor  →  保存视图  →  SmemTile。覆盖构造入口把 base 和 capacity 放在同一个 SmemTile。导入时也将这两个值从同一操作的结果取回。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L84-L89</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L131-L143</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/emit.rs#L525-L557</p>
                <p>SharedTensor  →  给出目标图  →  CooperativeCopyPlan。共享布局由目的的泛型实参提供。解码明确标为元素单位，和其他静态参数一起交给验证器。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L263</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L460-L481</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L492-L519</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="SmemTile  ·  有多少位置可以用" ID="ID_cr000000000000000000000436" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3187">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>SmemTile  ·  cute-rs</p>
                <p>基址和按元素算的容量进入运行时，布局只占类型位置。可以从环形缓冲区的槽号与布局计算当前片段，也能借出一行逐项规约。</p>
                <p>复制该描述会指向同一块共享内存。容量必须足以容纳布局里的固定偏移、空洞和重排后的最后一个字节。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L92-L99</p>
                <p>SharedTensor  →  保存视图  →  SmemTile。覆盖构造入口把 base 和 capacity 放在同一个 SmemTile。导入时也将这两个值从同一操作的结果取回。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L84-L89</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L131-L143</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/emit.rs#L525-L557</p>
                <p>SmemTile  →  提供目标址  →  CopyTranslation。共享指针和容量分别位于第 6 与 7 号操作数。导出使用前者建指针，代码没有依据第 7 项插入运行时边界检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L375-L407</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L64-L66</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L102-L103</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CuteCopyG2SOp  ·  固定四个实参的展开方式" ID="ID_cr000000000000000000000437" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3529">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CuteCopyG2SOp  ·  dialect-cute</p>
                <p>导入时展开为九个运行时操作数，另外七个属性保留静态条件。后端无需从 Rust 结构体在内存中的字节排列猜回原意。</p>
                <p>这里只检查传入容量的类型，没有生成容量足够的运行时断言。commit、wait 和屏障也在操作外。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L68</p>
                <p>ThrCopy  →  导入操作  →  CuteCopyG2SOp。依次经过 copy_g2s 的具名编译入口与 emit_copy_g2s。后者形成一个有九个操作数的方言操作，没有在这一站算完设备地址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L257-L262</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/cooperative.rs#L467-L483</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L311-L331</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L395-L418</p>
                <p>CuteCopyG2SOp  →  复核计划  →  CooperativeCopyPlan。方言先检查宽度与间距承诺，再使用共享验证器。验证结果是本次计算的局部值，操作里保留的是可重建它的属性。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L177-L211</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L320-L342</p>
                <p>CuteCopyG2SOp  →  展开源端  →  GmemMatrix。base、rows、cols、leading_dim 是四个单独的值。后端无需追踪构造函数才能计算地址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L350-L361</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L395-L407</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L37-L53</p>
                <p>CuteCopyG2SOp  →  共享属性  →  ComposedLayout。目标图通过 CuteComposedLayoutAttr 存在操作的属性表，文本表示中保留单位与重排。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L54-L68</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L92-L100</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs#L29-L47</p>
                <p>CopyTranslation  →  读取并翻译  →  CuteCopyG2SOp。注册表把此操作映射到 CopyTranslation。整数 8、32、64 位都在这一条路径上报错。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/registry.rs#L19-L29</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L40-L53</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L436-L468</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CooperativeCopyPlan  ·  一份分工，两份字节图" ID="ID_cr000000000000000000000438" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3171">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CooperativeCopyPlan  ·  cute-layout</p>
                <p>线程和值决定逻辑格子。源和目的再独立求物理字节。计划还要查源组不跨行、共享区各字节只有一个写者，最后给出最低容量。</p>
                <p>下方可以切换 144 组实测。面板主要检验一个给定字节图上的复制。行主序与按列跳号相配的两组另做了完整计划核对。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L21-L44</p>
                <p>SharedTensor  →  给出目标图  →  CooperativeCopyPlan。共享布局由目的的泛型实参提供。解码明确标为元素单位，和其他静态参数一起交给验证器。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/atom/tiled.rs#L244-L263</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L460-L481</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L492-L519</p>
                <p>CuteCopyG2SOp  →  复核计划  →  CooperativeCopyPlan。方言先检查宽度与间距承诺，再使用共享验证器。验证结果是本次计算的局部值，操作里保留的是可重建它的属性。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L177-L211</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L320-L342</p>
                <p>CopyTranslation  →  重新求图  →  CooperativeCopyPlan。重新核对源操作并取得计划。线程模式生成动态索引，值模式在导出时求值。最后用共享字节图求目的地址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L40-L63</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L72-L75</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L94-L103</p>
                <p>CooperativeCopyPlan  →  保存分工  →  Layout。tv_layout 是普通 Layout。从线程号与局部序号得到格号，同一格号会进入两种不同的存储布局。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L19-L36</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L389-L414</p>
                <p>CooperativeCopyPlan  →  双边字节图  →  ComposedLayout。源图按行主序，目标图按约定重排。两份都以字节检查，只有目标还要求全部字节写者不冲突。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L25-L30</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L436-L478</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CopyTranslation  ·  把边缘读取变成字节数" ID="ID_cr000000000000000000000439" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t1176">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CopyTranslation  ·  cuda-oxide-mlir-export</p>
                <p>每个 atom 仍然发出固定宽度的操作。实际能读几个字节由运行时边界决定。越界选安全源基址，零字节读取仍会填满目标。</p>
                <p>该翻译路径只接受 f16 或其他两字节载体。即使 4 B 元素在主机验证通过，也不能由此宣称导出器支持它。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L31</p>
                <p>CopyTranslation  →  重新求图  →  CooperativeCopyPlan。重新核对源操作并取得计划。线程模式生成动态索引，值模式在导出时求值。最后用共享字节图求目的地址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L40-L63</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L72-L75</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L94-L103</p>
                <p>SmemTile  →  提供目标址  →  CopyTranslation。共享指针和容量分别位于第 6 与 7 号操作数。导出使用前者建指针，代码没有依据第 7 项插入运行时边界检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L375-L407</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L64-L66</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L102-L103</p>
                <p>CopyTranslation  →  组装指令  →  Emitter。Emitter 保存源位置和操作列表。翻译器用它生成地址、运行时有效读取量与实际的 NVVM 操作。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L64-L73</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L110-L135</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L38-L59</p>
                <p>CopyTranslation  →  读取并翻译  →  CuteCopyG2SOp。注册表把此操作映射到 CopyTranslation。整数 8、32、64 位都在这一条路径上报错。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/registry.rs#L19-L29</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L40-L53</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L436-L468</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="IntTuple  ·  保留坐标的层次" ID="ID_cr000000000000000000000440" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3170">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>IntTuple  ·  cute-layout</p>
                <p>叶子是一项整数，分支按序组织子坐标。形状与步长可以复用同一棵树的结构。顶层模式数和全部叶子数可能不同。</p>
                <p>flatten 去掉括号后无法知道原先哪些轴属于同一块。需要区分块内和块间的下游必须保留层次。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs#L28-L33</p>
                <p>Layout  →  两棵树  →  IntTuple。形状给出每层范围，步长给出每层增加一个坐标时的位移。两者需要结构对应。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L614-L646</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs#L28-L34</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Layout  ·  分开编号、坐标与地址" ID="ID_cr000000000000000000000441" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3149">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Layout  ·  cute-layout</p>
                <p>这是带两棵整数树的布局值。格号按最左轴先变拆成坐标，步幅才决定具体偏移。按行放的 2×3 矩阵中，格号 1 对应偏移 3。</p>
                <p>格子互不重复和地址物理连续是两项检查。先试下方的按列跳号，再把内存布局从线性改成行主序。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L614-L626</p>
                <p>CooperativeCopyPlan  →  保存分工  →  Layout。tv_layout 是普通 Layout。从线程号与局部序号得到格号，同一格号会进入两种不同的存储布局。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L19-L36</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L389-L414</p>
                <p>Layout  →  两棵树  →  IntTuple。形状给出每层范围，步长给出每层增加一个坐标时的位移。两者需要结构对应。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L614-L646</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/tuple.rs#L28-L34</p>
                <p>Emitter  →  展开索引  →  Layout。生成余数、商、乘与加，复现布局求址。最后一位直接使用剩余的商。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L170-L197</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77</p>
                <p>ComposedLayout  →  外层图  →  Layout。先找普通布局的结果，在局部相对空间加入增量。整个过程没有用到绝对基址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L278-L301</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Emitter  ·  把布局变成动态地址运算" ID="ID_cr000000000000000000000442" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t1177">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Emitter  ·  cuda-oxide-mlir-export</p>
                <p>从线程号提取各位，加权求和。共享地址在局部偏移上加入常量，再重排，最后以字节作为 GEP 索引单位。</p>
                <p>源指针的 GEP 按元素计，目的按字节计。顺序或尺度一错，计算可能依旧类型正确，却读写了别的位置。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L39-L46</p>
                <p>CopyTranslation  →  组装指令  →  Emitter。Emitter 保存源位置和操作列表。翻译器用它生成地址、运行时有效读取量与实际的 NVVM 操作。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L64-L73</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L110-L135</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L38-L59</p>
                <p>Emitter  →  展开索引  →  Layout。生成余数、商、乘与加，复现布局求址。最后一位直接使用剩余的商。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L170-L197</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L47-L77</p>
                <p>Emitter  →  生成异或  →  Swizzle。按同一套源位掩码生成按位与，随后向指定方向移动，最后和原偏移异或。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L228-L253</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L182-L229</p>
                <p>Emitter  →  复现次序  →  ComposedLayout。实际发出的算术由测试解释器执行，取到的目标地址、源地址与有效字节数再与独立预期比较。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L198-L227</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L470-L529</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="OffsetUnit  ·  给位移标一个单位" ID="ID_cr000000000000000000000443" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3143">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>OffsetUnit  ·  cute-layout</p>
                <p>Elements 与 Bytes 区分偏移量的解释方式。转成字节要放大普通步长和固定位移，并移动重排所使用的位域。</p>
                <p>一格 4 B 时，保持低两位元素编号不变相当于保持低四位字节编号。不能只改地址而让掩码保持原状。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L89-L97</p>
                <p>ComposedLayout  →  记录单位  →  OffsetUnit。已有字节单位时可直接克隆。从元素转换时，还要按元素宽度调整步长、偏移和位域。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L89-L101</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L335-L365</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ComposedLayout  ·  组合映射要按顺序做" ID="ID_cr000000000000000000000444" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3145">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ComposedLayout  ·  cute-layout</p>
                <p>先用外层布局求相对位置，加固定偏移和元素内字节增量，最后执行内层重排。这张图本身不带设备基址。</p>
                <p>若先重排元素首地址，再假定其余字节都连续，就无法发现重排把一组字节拆开的情况。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157</p>
                <p>ComposedLayout  →  外层图  →  Layout。先找普通布局的结果，在局部相对空间加入增量。整个过程没有用到绝对基址。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L278-L301</p>
                <p>ComposedLayout  →  记录单位  →  OffsetUnit。已有字节单位时可直接克隆。从元素转换时，还要按元素宽度调整步长、偏移和位域。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L89-L101</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L335-L365</p>
                <p>ComposedLayout  →  内层重排  →  Swizzle。组合后以 Swizzle 改变相对位置。检查逐字节连续性时，增量在重排之前就要加入。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L278-L301</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L223-L249</p>
                <p>CuteCopyG2SOp  →  共享属性  →  ComposedLayout。目标图通过 CuteComposedLayoutAttr 存在操作的属性表，文本表示中保留单位与重排。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L54-L68</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/mod.rs#L92-L100</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/layout.rs#L29-L47</p>
                <p>CooperativeCopyPlan  →  双边字节图  →  ComposedLayout。源图按行主序，目标图按约定重排。两份都以字节检查，只有目标还要求全部字节写者不冲突。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L25-L30</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/validation/cooperative.rs#L436-L478</p>
                <p>Emitter  →  复现次序  →  ComposedLayout。实际发出的算术由测试解释器执行，取到的目标地址、源地址与有效字节数再与独立预期比较。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L198-L227</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L470-L529</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Swizzle  ·  低位保留多少是有意义的" ID="ID_cr000000000000000000000445" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t3169">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Swizzle  ·  cute-layout</p>
                <p>S〈B,M,S〉让一组源位移动后参与异或。以字节为单位时，M 指出低多少位不会变化。不同位置的重排效果可能不同。</p>
                <p>比较相同的 S〈1,3,3〉加 0 和加 64。前者在样本中看不到变化，后者把 64 映成 72，宽 16 的组会失去对齐。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L90-L104</p>
                <p>ComposedLayout  →  内层重排  →  Swizzle。组合后以 Swizzle 改变相对位置。检查逐字节连续性时，增量在重排之前就要加入。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L147-L157</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/composed.rs#L278-L301</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L223-L249</p>
                <p>Emitter  →  生成异或  →  Swizzle。按同一套源位掩码生成按位与，随后向指定方向移动，最后和原偏移异或。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L228-L253</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/swizzle.rs#L182-L229</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="G  设备包、编译器与链接器" ID="ID_cr000000000000000000000462" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#g" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>同一个 kernel 名字，从主机文件到 GPU 要过哪些检查？</p>
              <p>上面两行确定输入与策略，中间按需编译和链接，下面两行核对实际加载的库与跨进程交接信息。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="ArtifactBundleSpec  ·  填一份设备包清单" ID="ID_cr000000000000000000000447" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2698">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ArtifactBundleSpec  ·  oxide-artifacts</p>
                <p>记录名字和目标，分别收集载荷与可调用符号。只借用输入，便于生产者复用已有的大段 PTX 或 IR。</p>
                <p>能组成清单，还要能通过格式校验、打包进主机对象、让需要它的归档成员真正被取出。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L249-L255</p>
                <p>ArtifactBundleSpec  →  编码再读  →  ArtifactBundle。规格先产生按偏移组织的字节。解析器检查头、版本和总长后，才构成借用视图。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L462</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L547-L579</p>
                <p>ArtifactBundleSpec  →  携带  →  ArtifactCompileOptions。清单与载荷同时记录收缩和调试承诺，让后续生产和装载阶段可复原同一组策略。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L249-L255</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ArtifactBundle  ·  按偏移借用原始载荷" ID="ID_cr000000000000000000000448" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2701">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ArtifactBundle  ·  oxide-artifacts</p>
                <p>解析器用长度划界，按固定宽度的记录表定位名字和字节。查询时无须为每个内核再复制一份设备代码。</p>
                <p>记录向量仍需分配，底层字节由外部持有。按名字或种类查找只返回第一个匹配项。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L299-L305</p>
                <p>ArtifactBundleSpec  →  编码再读  →  ArtifactBundle。规格先产生按偏移组织的字节。解析器检查头、版本和总长后，才构成借用视图。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L462</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L547-L579</p>
                <p>ArtifactBundle  →  复制持有  →  OwnedArtifactBundle。消费记录容器并逐条复制所借数据。新包可以离开原始主机映像的生命周期。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L356-L381</p>
                <p>ArtifactBundle  →  保存  →  ArtifactCompileOptions。旧包使用默认策略，新包从头部第 24 字节起解码并检查标志组合。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L299-L305</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L576-L580</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="OwnedArtifactBundle  ·  脱离原始映像保存" ID="ID_cr000000000000000000000449" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2704">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>OwnedArtifactBundle  ·  oxide-artifacts</p>
                <p>把借用字符串和数据转成 String 和 Vec。即使主机文件缓冲区释放，装载器也能稍后取到目标、策略和入口目录。</p>
                <p>要付出实际复制成本。同一包里先挑 cubin，再看 PTX，最后才是两个 IR 分支。独立文件发现次序另有规则。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L335-L341</p>
                <p>ArtifactBundle  →  复制持有  →  OwnedArtifactBundle。消费记录容器并逐条复制所借数据。新包可以离开原始主机映像的生命周期。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L356-L381</p>
                <p>OwnedArtifactBundle  →  按目标选  →  ExecutionRoute。加载 IR 之前，读取包里原始目标，和当前设备的数字能力一起选输出。已有 cubin 或 PTX 直接装载，不走这里。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L660</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1319-L1372</p>
                <p>OwnedArtifactBundle  →  保存  →  ArtifactCompileOptions。从借用视图变为持有版本时直接复制小型选项字段。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L335-L341</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L356-L362</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ArtifactCompileOptions  ·  保留延迟生效的策略" ID="ID_cr000000000000000000000450" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2693">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ArtifactCompileOptions  ·  oxide-artifacts</p>
                <p>包内用位表示是否禁止融合、是否保留行号或完整调试。文件形态把策略写到相邻的选项文件，两个版本号分别演进。</p>
                <p>单独的选项文件可以使下次写出的目标附有版本标记。缺少配套的入口清单可能到下一次构建才报错。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L68</p>
                <p>ArtifactBundleSpec  →  携带  →  ArtifactCompileOptions。清单与载荷同时记录收缩和调试承诺，让后续生产和装载阶段可复原同一组策略。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L249-L255</p>
                <p>ArtifactCompileOptions  →  解释位值  →  FinalizationOptions。将记录中的布尔量和调试三选一解释出来，再附加原始架构。构建、磁盘复用与嵌入分派可以共用该转换。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L653-L665</p>
                <p>ArtifactBundle  →  保存  →  ArtifactCompileOptions。旧包使用默认策略，新包从头部第 24 字节起解码并检查标志组合。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L299-L305</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L576-L580</p>
                <p>OwnedArtifactBundle  →  保存  →  ArtifactCompileOptions。从借用视图变为持有版本时直接复制小型选项字段。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L335-L341</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L356-L362</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="FinalizationOptions  ·  同一语义翻成多套选项" ID="ID_cr000000000000000000000451" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t271">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>FinalizationOptions  ·  cuda-artifact-finalizer</p>
                <p>目标、收缩、调试只有一套类型化选择，再翻成交给 libNVVM、nvJitLink 或 ptxas 的不同参数序列。</p>
                <p>在这台 5070 上，普通乘加的两条 PTX 路径在禁止收缩时产生不同舍入结果。传参无误只是一层证据。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L46-L50</p>
                <p>ArtifactCompileOptions  →  解释位值  →  FinalizationOptions。将记录中的布尔量和调试三选一解释出来，再附加原始架构。构建、磁盘复用与嵌入分派可以共用该转换。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L653-L665</p>
                <p>Finalizer  →  接收策略  →  FinalizationOptions。同一份选项分别传给编译与链接，生成的目标前缀和附加开关由具体阶段决定。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L219-L238</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L111</p>
                <p>NvvmCompiler  →  编译选项  →  FinalizationOptions。库从目标生成 compute 名，加入 LTO 与 FMA，全调试时还显式改变优化策略。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L113-L145</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L102</p>
                <p>LtoLinker  →  链接选项  →  FinalizationOptions。链接通常使用 sm 名，取决于输入点是否启用 LTO。诊断选项单独附加。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L208-L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L104-L152</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ExecutionRoute  ·  保留原目标，选择输出" ID="ID_cr000000000000000000000452" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t498">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ExecutionRoute  ·  cuda-host</p>
                <p>把最初生成 IR 的架构与运行上下文分别取得。同号或兼容的小版本可走 cubin。部分旧目标可先生成 PTX，让驱动在新 GPU 上完成 JIT。</p>
                <p>架构专属后缀、跨系列与倒退都有单独限制。下方实测区分独立文件选择与后续 IR 路线，不能按目录中是否已有 cubin 猜测。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1310-L1316</p>
                <p>OwnedArtifactBundle  →  按目标选  →  ExecutionRoute。加载 IR 之前，读取包里原始目标，和当前设备的数字能力一起选输出。已有 cubin 或 PTX 直接装载，不走这里。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L600-L660</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1319-L1372</p>
                <p>ExecutionRoute  →  选择输出  →  LtoLinker。LTOIR 已经存在时，执行路线决定最后调用 nvJitLink 取 cubin 还是 PTX，无须重新发现编译前端。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L641-L660</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L602-L651</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="NvvmCompiler  ·  在每个请求中新建程序" ID="ID_cr000000000000000000000453" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t269">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>NvvmCompiler  ·  cuda-artifact-finalizer</p>
                <p>持有已选编译库、libdevice 字节及其摘要。每轮先加 libdevice，后加用户 IR，按固定顺序编成 LTOIR。</p>
                <p>单独的 verify 和 compile 接受集可能不同。先要求验证器通过，在本机 13.0 上会多拒绝两组能编译的原子读取样例。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L26-L30</p>
                <p>Finalizer  →  持有  →  NvvmCompiler。组合对象拥有编译器。处理原始 IR 时通过它生成中间字节，再交给链接器。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L176-L188</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L235</p>
                <p>NvvmCompiler  →  共享  →  LoadedNvvmTool。已加载工具只保留一份库与可选摘要。每个 NvvmCompiler 还能独立持有这次读取的 libdevice。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L16-L30</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L204-L233</p>
                <p>NvvmCompiler  →  编译选项  →  FinalizationOptions。库从目标生成 compute 名，加入 LTO 与 FMA，全调试时还显式改变优化策略。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L113-L145</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L102</p>
                <p>NvvmCompiler  →  交付字节  →  LtoLinker。编译器交出的拥有型 Vec 在调用者处保留，链接器从这段数据借用一个有名输入。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L238</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Finalizer  ·  跨两阶段完成一次请求" ID="ID_cr000000000000000000000454" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t264">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Finalizer  ·  cuda-artifact-finalizer</p>
                <p>把前端和链接器组合成不必先打开 CUDA Driver 的接口。已有 LTOIR 时可以直接交给链接器。把期望名字传到最终的验收步骤。</p>
                <p>编译、链接与镜像结构都通过，仍可能没有入口。若目标是可启动内核，要传入准确的需求清单。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L176-L179</p>
                <p>Finalizer  →  接收策略  →  FinalizationOptions。同一份选项分别传给编译与链接，生成的目标前缀和附加开关由具体阶段决定。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L219-L238</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L111</p>
                <p>Finalizer  →  持有  →  NvvmCompiler。组合对象拥有编译器。处理原始 IR 时通过它生成中间字节，再交给链接器。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L176-L188</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L235</p>
                <p>Finalizer  →  持有  →  LtoLinker。链接器是独立成员，可以直接链接一份或多份现成的 LTOIR。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L176-L188</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L265-L276</p>
                <p>Finalizer  →  生成交接  →  MaterializerHandshakeV1。导出时两份工具来源缺一不可。消费方先核对交接内部一致性，再交给两边各自的发现流程。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L190-L217</p>
                <p>MaterializerHandshakeV1  →  辅助发现  →  Finalizer。交接信息是减少重复读取的提示。无法确认匹配时按实际打开文件计算，最终来源仍需调用方比对。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L190-L207</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L257-L267</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="LtoLinker  ·  保留输入顺序，再验收" ID="ID_cr000000000000000000000455" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t267">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LtoLinker  ·  cuda-artifact-finalizer</p>
                <p>按原序加入模块，调用完成后取回 cubin 或 PTX。只有明确请求报告且遇到不认识的选项，才移除诊断参数再试。</p>
                <p>业务需要的内核清单不会成为链接参数。它决定是否接受这次结果，复用缓存也要再检查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L40-L42</p>
                <p>ExecutionRoute  →  选择输出  →  LtoLinker。LTOIR 已经存在时，执行路线决定最后调用 nvJitLink 取 cubin 还是 PTX，无须重新发现编译前端。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L641-L660</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L602-L651</p>
                <p>Finalizer  →  持有  →  LtoLinker。链接器是独立成员，可以直接链接一份或多份现成的 LTOIR。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L176-L188</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L265-L276</p>
                <p>LtoLinker  →  共享  →  LoadedLinkerTool。LtoLinker 可以廉价克隆。Arc 指向加载状态，每个请求仍创建自己的链接会话。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L19-L25</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L40-L55</p>
                <p>LtoLinker  →  链接选项  →  FinalizationOptions。链接通常使用 sm 名，取决于输入点是否启用 LTO。诊断选项单独附加。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L208-L244</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L104-L152</p>
                <p>NvvmCompiler  →  交付字节  →  LtoLinker。编译器交出的拥有型 Vec 在调用者处保留，链接器从这段数据借用一个有名输入。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L221-L238</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="LoadedNvvmTool  ·  固定编译库的实际文件" ID="ID_cr000000000000000000000456" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t268">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LoadedNvvmTool  ·  cuda-artifact-finalizer</p>
                <p>进程可复用同一工具实例，摘要可缺。已知身份时，操作前后都确认保留文件仍符合预期。</p>
                <p>普通发现会固定首个成功实例。另有按根目录打开的特殊分支，当前代码直接拼 Linux 库名，也没有提供缓存摘要。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L16-L19</p>
                <p>NvvmCompiler  →  共享  →  LoadedNvvmTool。已加载工具只保留一份库与可选摘要。每个 NvvmCompiler 还能独立持有这次读取的 libdevice。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L16-L30</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L204-L233</p>
                <p>LoadedNvvmTool  →  保留库表  →  LibNvvm。通过 Arc 使持有动态库和函数指针表的对象在编译期间一直有效。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L16-L19</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L164-L182</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="MaterializerHandshakeV1  ·  向后端交接编译材料" ID="ID_cr000000000000000000000457" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t277">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>MaterializerHandshakeV1  ·  cuda-artifact-finalizer</p>
                <p>父进程交出有版本的记录，包含两份库的身份与摘要、libdevice 摘要、组合值。子进程仍要自己打开库。</p>
                <p>内部一致检查只核对版本和内容摘要的组合。实际的文件证据与预期来源还得在当前进程确认。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L122-L133</p>
                <p>Finalizer  →  生成交接  →  MaterializerHandshakeV1。导出时两份工具来源缺一不可。消费方先核对交接内部一致性，再交给两边各自的发现流程。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L190-L217</p>
                <p>MaterializerHandshakeV1  →  两份凭据  →  PinnedToolProvenance。libNVVM 和 nvJitLink 各保存一份有名字的配对记录，libdevice 则直接记录实际字节的摘要。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L106-L133</p>
                <p>MaterializerHandshakeV1  →  辅助发现  →  Finalizer。交接信息是减少重复读取的提示。无法确认匹配时按实际打开文件计算，最终来源仍需调用方比对。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L190-L207</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L257-L267</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="LoadedLinkerTool  ·  共享工具，隔离链接会话" ID="ID_cr000000000000000000000458" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t265">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LoadedLinkerTool  ·  cuda-artifact-finalizer</p>
                <p>常驻的只有库表与可选内容摘要。每次 run_link 另建本轮 Linker，输入、选项和结果都属于这一次请求。</p>
                <p>进程里先前已成功装入的库会继续被复用。仅在途中修改搜索路径不能可靠切换工具链。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L19-L22</p>
                <p>LtoLinker  →  共享  →  LoadedLinkerTool。LtoLinker 可以廉价克隆。Arc 指向加载状态，每个请求仍创建自己的链接会话。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L19-L25</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L40-L55</p>
                <p>LoadedLinkerTool  →  保留库表  →  LibNvJitLink。与前端相同，装入的函数表及其文件证据一起保留。不同请求可共享库对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L19-L24</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L201-L226</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="LibNvvm  ·  让程序借用函数表" ID="ID_cr000000000000000000000459" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2376">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LibNvvm  ·  libnvvm-sys</p>
                <p>Library 与已解析的 C 函数指针一起持有。Program 借用这个对象，析构仍能调用原表里的销毁函数。</p>
                <p>版本查询函数有可选项。本机两个版本的 llvm_version 都给 None，还要以实际调用检验支持范围。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L164-L182</p>
                <p>LoadedNvvmTool  →  保留库表  →  LibNvvm。通过 Arc 使持有动态库和函数指针表的对象在编译期间一直有效。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L16-L19</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L164-L182</p>
                <p>LibNvvm  →  提供文件  →  PinnedToolProvenance。库可借出已复查的原文件。外层将其身份和先前计算的内容摘要组合成交接字段。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L295-L308</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L81-L88</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="PinnedToolProvenance  ·  把摘要绑定到打开的文件" ID="ID_cr000000000000000000000460" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t276">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>PinnedToolProvenance  ·  cuda-artifact-finalizer</p>
                <p>对单份动态库记录内容与同一个文件句柄采集到的身份。跨进程可复用的依据与一般路径查找区分开。</p>
                <p>Windows 本地会比卷号和文件索引。跨进程协议缺少 Unix 身份字段时仍重新读内容，不能单凭相同长度和时间复用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L109-L114</p>
                <p>MaterializerHandshakeV1  →  两份凭据  →  PinnedToolProvenance。libNVVM 和 nvJitLink 各保存一份有名字的配对记录，libdevice 则直接记录实际字节的摘要。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L106-L133</p>
                <p>LibNvvm  →  提供文件  →  PinnedToolProvenance。库可借出已复查的原文件。外层将其身份和先前计算的内容摘要组合成交接字段。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L295-L308</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L81-L88</p>
                <p>LibNvJitLink  →  提供文件  →  PinnedToolProvenance。链接库以同样方法提供原文件。不清楚文件身份时，仍能有链接能力，但不能给上层完整复用依据。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L347-L360</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L58-L65</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="LibNvJitLink  ·  处理多代链接 API" ID="ID_cr000000000000000000000461" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2677">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LibNvJitLink  ·  nvjitlink-sys</p>
                <p>库层尝试公共函数名和两代带版本的名字。每次链接借用函数表，finish 消耗本轮状态并复制出自己的向量。</p>
                <p>PTX 输出能力由两个可选函数共同提供。显式传 PTX 才会处理 C 字符串的终止符，二进制载荷必须原样保留。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L201-L226</p>
                <p>LoadedLinkerTool  →  保留库表  →  LibNvJitLink。与前端相同，装入的函数表及其文件证据一起保留。不同请求可共享库对象。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L19-L24</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L201-L226</p>
                <p>LibNvJitLink  →  提供文件  →  PinnedToolProvenance。链接库以同样方法提供原文件。不清楚文件身份时，仍能有链接能力，但不能给上层完整复用依据。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L347-L360</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L58-L65</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="H  PTX 改写与调度实验" ID="ID_cr000000000000000000000478" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#h" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>改写后写回消失，怎样区分时序问题和改写器的问题？</p>
              <p>从原文和控制流两边找位置，先核对插入后还剩哪些指令，再解释基线和变体的结果。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="Statement  ·  给一条语句两个坐标" ID="ID_cr000000000000000000000463" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2831">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Statement  ·  ptx-parse</p>
                <p>同一语句保留 token 区间和原文字节区间。取语法结构不必重新切行，要编辑时可以直接回到输入。</p>
                <p>一行可以有两条语句。只有源码行号时，无法判断一条行注释之后还藏着哪些有效指令。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/syntax.rs#L44-L50</p>
                <p>Document  →  持有  →  Statement。每个语句占一个槽，另建按 scope 和 statement 的索引，支持反向定位。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L29-L45</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L244-L280</p>
                <p>Statement  →  投影  →  Instruction。语句分类为 Instruction 后仍要识别头、谓词和配对的操作数，失败可增加诊断。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1179-L1205</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1258-L1293</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Document  ·  借用原文，持有多张索引" ID="ID_cr000000000000000000000464" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2813">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Document  ·  ptx-parse</p>
                <p>文档收集语句、作用域、函数、标签和指令。一次解析支持按位置、按语句和按定义范围查询。</p>
                <p>能把每个字节归类也可能已经把普通写回读成了注释。两份文档都没有诊断仍须核对指令序列。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L29-L45</p>
                <p>Document  →  持有  →  Statement。每个语句占一个槽，另建按 scope 和 statement 的索引，支持反向定位。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L29-L45</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L244-L280</p>
                <p>Document  →  恢复控制流  →  ControlFlow。先验证版本。按已闭合函数体恢复局部图，有不可信分支就返回错误。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L187-L221</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/version.rs#L43-L63</p>
                <p>Document  →  查函数  →  ScheduleSite。普通位置通过 body 范围寻找包含它的函数。回跳从 CFG 取得函数名。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L118-L130</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L440-L453</p>
                <p>Document  →  索引指令  →  Instruction。按 statement 回查和按字节窗口查询都指向同一批借用原文的指令。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L29-L45</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L443-L473</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ControlFlow  ·  只承诺函数内的控制流" ID="ID_cr000000000000000000000465" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2172">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ControlFlow  ·  dialect-ptx</p>
                <p>先查 PTX 版本，再恢复每个有体定义的基本块。找不到分支目标、越过函数末尾或版本超过 9.3 时停止。</p>
                <p>此处把 call 当成在本函数中继续执行。未实现跨函数到达性分析。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L182-L185</p>
                <p>Document  →  恢复控制流  →  ControlFlow。先验证版本。按已闭合函数体恢复局部图，有不可信分支就返回错误。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L187-L221</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/version.rs#L43-L63</p>
                <p>ControlFlow  →  逐函数分块  →  BasicBlock。每个函数持有自己的块。第一条、标签目标和终结符后继都要切出一个新块。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L155-L185</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L472-L507</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Instruction  ·  保留谓词和完整指令头" ID="ID_cr000000000000000000000466" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2824">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Instruction  ·  ptx-parse</p>
                <p>同一条指令能按完整 head 区分 red 与 redux，也能按 base_opcode 识别带修饰的跳转。操作数保留各自的原文区间。</p>
                <p>span 结束在分号之后。下一条语句未必另起一行。谓词存在原指令上，插进去的延迟不会自动继承它。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L159-L169</p>
                <p>Statement  →  投影  →  Instruction。语句分类为 Instruction 后仍要识别头、谓词和配对的操作数，失败可增加诊断。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1179-L1205</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1258-L1293</p>
                <p>Instruction  →  筛头部  →  ScheduleSite。按头和限定词筛出候选，复制文本、范围与谓词，使报告可以和解析器分开保存。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L296-L338</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L390-L438</p>
                <p>Document  →  索引指令  →  Instruction。按 statement 回查和按字节窗口查询都指向同一批借用原文的指令。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L29-L45</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L443-L473</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ScheduleSite  ·  让每次抽签指向原位置" ID="ID_cr000000000000000000000467" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2852">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>ScheduleSite  ·  ptx-schedule</p>
                <p>普通指令按操作码选出九类，按控制流再加第十类后向跳转。以字节起点合并、排序、重新编号。</p>
                <p>普通 st.global 不属于有序访问候选。改写后候选总数保持不变，也可能已经丢失写回。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L51-L60</p>
                <p>Document  →  查函数  →  ScheduleSite。普通位置通过 body 范围寻找包含它的函数。回跳从 CFG 取得函数名。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L118-L130</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L440-L453</p>
                <p>Instruction  →  筛头部  →  ScheduleSite。按头和限定词筛出候选，复制文本、范围与谓词，使报告可以和解析器分开保存。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L296-L338</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L390-L438</p>
                <p>BasicBlock  →  查回跳  →  ScheduleSite。块尾是 bra 或 brx 且存在同号或更早的后继时增加候选位置。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L132-L162</p>
                <p>InjectionDecision  →  记录原点  →  ScheduleSite。把原始位置一并带进报告，改写后的字节坐标不能直接套用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L73-L78</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L239-L247</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="BasicBlock  ·  分清顺落和分支目标" ID="ID_cr000000000000000000000468" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2170">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>BasicBlock  ·  dialect-ptx</p>
                <p>块用语句编号指回指令，保留有序跳表和按种类去重的边。调度器读取块末跳转及后继编号。</p>
                <p>按源码向后跳不一定构成环。入口先跳到末尾 A，A 再跳回前面的 B 返回，也会被选为回跳。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L98-L107</p>
                <p>ControlFlow  →  逐函数分块  →  BasicBlock。每个函数持有自己的块。第一条、标签目标和终结符后继都要切出一个新块。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L155-L185</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L472-L507</p>
                <p>BasicBlock  →  查回跳  →  ScheduleSite。块尾是 bra 或 brx 且存在同号或更早的后继时增加候选位置。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L132-L162</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="InjectionOptions  ·  控制概率与延迟上限" ID="ID_cr000000000000000000000469" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2857">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>InjectionOptions  ·  ptx-schedule</p>
                <p>先固定种子，再用强度、上限和可选关键词控制选择。聚焦匹配位置时偏向在该指令之后加延迟。</p>
                <p>种子决定文本抽签。样例中 512 ns 是每一侧的上限，种子 31 在两侧分别插入 512 与 349 ns。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L97-L102</p>
                <p>InjectionOptions  →  控制抽签  →  InjectionDecision。聚焦命中且选中时普通位置只在后面加长延迟。回跳另走只在前方加延迟的规则。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L171-L222</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L465-L484</p>
                <p>InjectionOptions  →  改写  →  Rewrite。所有决策从本次输入和选项计算，生成的新 PTX 自带汇总行。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L171-L183</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L250-L270</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="InjectionDecision  ·  给每个位置保留前后值" ID="ID_cr000000000000000000000470" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2854">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>InjectionDecision  ·  ptx-schedule</p>
                <p>一个候选点无论命中与否都在报告中占一项。两边都为零，才能从本轮的改写列表中排除它。</p>
                <p>指令后方的插入带双斜线。写回与屏障原本同行时，随机干预可能直接改掉程序。先看下方实测，再看时序。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L74-L78</p>
                <p>InjectionDecision  →  记录原点  →  ScheduleSite。把原始位置一并带进报告，改写后的字节坐标不能直接套用。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L73-L78</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L239-L247</p>
                <p>InjectionOptions  →  控制抽签  →  InjectionDecision。聚焦命中且选中时普通位置只在后面加长延迟。回跳另走只在前方加延迟的规则。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L171-L222</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L465-L484</p>
                <p>InjectionDecision  →  产生插入  →  EditScript。同一对数值分别驱动插入和报告构造。after 文本缺尾部换行，是本轮反例的起点。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L224-L247</p>
                <p>RewriteReport  →  收集  →  InjectionDecision。decisions 与所有静态候选一一对应。零延迟也保留，便于对齐两个实验。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L80-L88</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L259-L268</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="EditScript  ·  按原偏移集中改写" ID="ID_cr000000000000000000000471" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2807">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>EditScript  ·  ptx-parse</p>
                <p>先排互斥的插入、删除或替换，再对照 UTF-8 边界一次粘回原文。可额外生成偏移映射。</p>
                <p>两条指令被移到同一个内联汇编块边界时，两个插入会因同一点冲突而被拒绝。无冲突也不等于语义相同。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L42-L44</p>
                <p>InjectionDecision  →  产生插入  →  EditScript。同一对数值分别驱动插入和报告构造。after 文本缺尾部换行，是本轮反例的起点。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L224-L247</p>
                <p>EditScript  →  生成正文  →  Rewrite。申请目标容量，复制未动片段与新增内容，然后附统计头。检查 UTF-8 边界不会阻止注释改变指令含义。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L148-L196</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L250-L269</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Rewrite  ·  把新文本和报告配对" ID="ID_cr000000000000000000000472" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2856">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Rewrite  ·  ptx-schedule</p>
                <p>一次调用给出 PTX 与报告，独立 CLI 可以分开保存。批量实验还要把它装入可执行副本。</p>
                <p>零强度也会多一行统计注释。对比完整文件摘要或只看有几处延迟都无法证明其他指令保留。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L91-L94</p>
                <p>InjectionOptions  →  改写  →  Rewrite。所有决策从本次输入和选项计算，生成的新 PTX 自带汇总行。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L171-L183</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L250-L270</p>
                <p>Rewrite  →  带报告  →  RewriteReport。产物文本和改写记录由同一个返回对象交付。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L90-L94</p>
                <p>EditScript  →  生成正文  →  Rewrite。申请目标容量，复制未动片段与新增内容，然后附统计头。检查 UTF-8 边界不会阻止注释改变指令含义。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L148-L196</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L250-L269</p>
                <p>Rewrite  →  运行副本  →  SeedResult。实验驱动把文本写到文件，重建副本里的设备包，再运行并记录。这里的设备对照直接加载 PTX 和 cubin，单独隔离改写环节。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L362-L400</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L819-L846</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="RewriteReport  ·  统计静态位置的改动" ID="ID_cr000000000000000000000473" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2855">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>RewriteReport  ·  ptx-schedule</p>
                <p>一个位置两侧都有延迟仍只算一次。记录所有决策和各延迟之和，便于把异常追溯到一个原始跨度。</p>
                <p>循环会重复走同一处，谓词可能改变执行路径，静态延迟总和不能当成实际增加的时间。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L81-L88</p>
                <p>RewriteReport  →  收集  →  InjectionDecision。decisions 与所有静态候选一一对应。零延迟也保留，便于对齐两个实验。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L80-L88</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L259-L268</p>
                <p>Rewrite  →  带报告  →  RewriteReport。产物文本和改写记录由同一个返回对象交付。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L90-L94</p>
                <p>SeedResult  →  保存  →  RewriteReport。每个种子带一份报告。实验工具错误另构造空统计，因此还要检查运行类别。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L153-L161</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L436-L443</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="SeedResult  ·  给每个种子保留证据" ID="ID_cr000000000000000000000474" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2845">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>SeedResult  ·  ptx-schedule</p>
                <p>实际执行结果、注入记录、复查结果、产物目录和重放脚本放在一起。种子间都从同一原版生成。</p>
                <p>确认计数只要求每次都是某类异常。复查中出现不同类别也可能 confirmed，要逐次看 outcomes。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L154-L161</p>
                <p>SeedResult  →  保存  →  RewriteReport。每个种子带一份报告。实验工具错误另构造空统计，因此还要检查运行类别。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L153-L161</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L436-L443</p>
                <p>CampaignSummary  →  汇总变体  →  SeedResult。只统计已进入结果数组的种子。设备健康异常可能导致尚有余下种子未执行。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L191-L208</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L310-L350</p>
                <p>SeedResult  →  首次结果  →  RunResult。首轮进程结果完整保存。复查时额外记每次 outcome，双流日志另存。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L153-L161</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L393-L444</p>
                <p>Rewrite  →  运行副本  →  SeedResult。实验驱动把文本写到文件，重建副本里的设备包，再运行并记录。这里的设备对照直接加载 PTX 和 cubin，单独隔离改写环节。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L362-L400</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L819-L846</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="RunKind  ·  同一结果要看先后阶段" ID="ID_cr000000000000000000000475" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2842">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>RunKind  ·  ptx-schedule</p>
                <p>基线只在 Pass 时允许继续。Skipped 表明主动退出，其他异常使基线不可用。变体超时会再跑原版检查健康。</p>
                <p>HarnessError 不算调度线索，Skipped 也没有证明设备执行过。设备卡住的判断仍然只是候选。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L78-L89</p>
                <p>RunResult  →  分类  →  RunKind。先查超时和非零退出，再找不匹配和跳过标记。检查顺序决定同时有多个信号时的结论。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L144-L151</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L789-L807</p>
                <p>RunKind  →  控制实验  →  CampaignSummary。一个分类在基线阶段决定是否进入试验，在种子阶段则用于决定要不要复查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L118-L128</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L283-L307</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="RunResult  ·  先保存进程证据" ID="ID_cr000000000000000000000476" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2844">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>RunResult  ·  ptx-schedule</p>
                <p>退出码、是否超时、stdout 与 stderr 一并记录。分别读管道避免日志过多时写端阻塞，形成假超时。</p>
                <p>在进程判定之后才可选地比较 stdout。带计时数字的日志一变就会被记作输出变化。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L145-L151</p>
                <p>RunResult  →  分类  →  RunKind。先查超时和非零退出，再找不匹配和跳过标记。检查顺序决定同时有多个信号时的结论。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L144-L151</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L789-L807</p>
                <p>CampaignSummary  →  保存基线  →  RunResult。基线若不能运行，仍返回含设置和原版结果、种子列表为空的摘要。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L191-L200</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L280-L308</p>
                <p>SeedResult  →  首次结果  →  RunResult。首轮进程结果完整保存。复查时额外记每次 outcome，双流日志另存。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L153-L161</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L393-L444</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="CampaignSummary  ·  合并基线与种子" ID="ID_cr000000000000000000000477" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/types.md#t2849">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CampaignSummary  ·  ptx-schedule</p>
                <p>记录共用设置、静态位置、基线和实际种子。即使基线拒绝运行，也能查看静态位置并解释为何没有变体。</p>
                <p>finding_count 统计首次出现线索的种子，不能等同已确认的竞态数。核对执行覆盖和原始指令是进一步的责任。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L192-L200</p>
                <p>CampaignSummary  →  保存基线  →  RunResult。基线若不能运行，仍返回含设置和原版结果、种子列表为空的摘要。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L191-L200</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L280-L308</p>
                <p>CampaignSummary  →  汇总变体  →  SeedResult。只统计已进入结果数组的种子。设备健康异常可能导致尚有余下种子未执行。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L191-L208</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L310-L350</p>
                <p>RunKind  →  控制实验  →  CampaignSummary。一个分类在基线阶段决定是否进入试验，在种子阶段则用于决定要不要复查。</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L118-L128</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L283-L307</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="工作区与包依赖" ID="ID_cr000000000000000000000673" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>由使用方展开，展示应用根补丁之前的 135 条声明。主题内附使用证据。分组由实际工作区决定。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="根工作区" ID="ID_cr000000000000000000000492" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#ws-host" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>共享主机资源、异步执行和表示契约。工作区排除两个子树，使它们可以独立选择工具链与 Cargo 解析策略。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cuda-async" ID="ID_cr000000000000000000000483" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p1" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把惰性描述、调度、事件唤醒和完成后资源回收分离。提前丢弃 Future 时，已入队工作必须保留分配和访问记录。用额外状态换取 CPU 不必同步等待。</p>
                <p>默认直接依赖　cuda-bindings、cuda-core</p>
                <p>默认直接使用者　cutile、cutile-benchmarks、cutile-compiler、cutile-examples</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-core · 保持底层所有权" ID="ID_cr000000000000000000000481" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L24-L26">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>异步对象需要持有真实的 RawDeviceBuffer。Future 被丢弃时，是否还能释放这块存储取决于提交状态与在途访问。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml#L14</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L24-L26</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-bindings · 探查图捕获" ID="ID_cr000000000000000000000482" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L111-L116">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>提交路径先向驱动查询流是否正在捕获。这里需要驱动原始状态码，不能只把操作包装成一次 await。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml#L16</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L111-L116</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-bindings" ID="ID_cr000000000000000000000484" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p2">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>读 cuda.h 和 curand.h 生成 Rust 声明及动态符号表，把编译时看得见的函数与驱动运行时实际提供的函数区分开。加载库失败和库中缺少个别符号走不同错误码，调用者仍要维护裸指针契约。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cuda-async、cuda-core、cutile-examples</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-core" ID="ID_cr000000000000000000000489" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p4" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把上下文、流、显存与模块组织成带所有权的对象。用同一分配身份追踪不同视图，在主机提交点核对跨流冲突。分配级保护会保守拒绝部分不相交的操作。</p>
                <p>默认直接依赖　cuda-bindings、cuda-core-derive、cuda-repr、oxide-artifacts · 发布</p>
                <p>默认直接使用者　cuda-async、cuda-host、cutile、cutile-benchmarks、cutile-compiler、cutile-examples</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-bindings · 启动驱动调用" ID="ID_cr000000000000000000000485" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L56-L67">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把网格、线程块、共享内存、流和参数表按驱动 ABI 交给 cuLaunchKernel，错误处理与资源策略留在上层。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L16</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L56-L67</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-core-derive · 派生复制契约" ID="ID_cr000000000000000000000486" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L43">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从核心包重导出 DeviceCopy 派生宏。语法树处理留在 proc-macro 包，使用者可以从一个路径取得 trait 和派生入口。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L17</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L43</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-repr · 共享位表示" ID="ID_cr000000000000000000000487" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L37">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>核心包重导出 DeviceRepr。主机端能按表示转换设备缓冲的元素类型，设备端也能实现同一个小 trait。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L18</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L37</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-artifacts · 发布 · 读取对象中的包" ID="ID_cr000000000000000000000488" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L69-L70">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从当前程序或给定二进制的字节取出 OwnedArtifactBundle。清单显式请求 object-read，实际开启的 feature 还要看解析结果。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L27</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L69-L70</p>
                  <p>显式请求　object-read</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-core-derive" ID="ID_cr000000000000000000000490" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p3">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>让编译器逐字段检查 DeviceCopy 的要求，减少用户重复写不安全标记的机会。它解决跨设备复制资格，不能替代启动时的指针、长度或流检查。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cuda-core</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-repr" ID="ID_cr000000000000000000000491" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p356">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把元素表示能否互换独立为 no_std 契约，避免设备代码为了理解表示就引入完整驱动依赖。等宽仍不足以推出有效位模式与析构规则兼容。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cuda-core、cuda-device</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="cuda-oxide" ID="ID_cr000000000000000000000627" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#ws-oxide" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>把设备定义、导入、优化、输出和检查工具放在同一工作区，主机类型走根目录路径依赖。宏的默认特性在工作区统一关掉，再由具体使用者显式请求。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cargo-oxide" ID="ID_cr000000000000000000000502" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p6" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>在 Cargo 外层协调工具链、后端、目标架构与构建指纹。将影响产物的选项传给编译器，避免构建缓存复用错误版本。它是编排入口，不执行用户算法。</p>
                <p>默认直接依赖　cuda-artifact-finalizer、libnvvm-sys、nvjitlink-sys、oxide-artifacts · 发布、oxide-tile-export、oxide-tilebc、ptx-parse、ptx-schedule、reserved-oxide-symbols</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-artifact-finalizer · 确认工具身份" ID="ID_cr000000000000000000000493" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/materialize.rs#L304-L305">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>物化前发现 Finalizer，并可用握手数据约束工具选择。命令行与实际编译共享同一个校验点。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L22</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L96</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/materialize.rs#L304-L305</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  libnvvm-sys · 检查 NVVM 库" ID="ID_cr000000000000000000000494" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/doctor.rs#L542-L546">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>诊断命令主动尝试动态加载 libNVVM，单独定位工具缺失，避免把后面的 IR 错误与加载失败混为一谈。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L23</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L112</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/doctor.rs#L542-L546</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  nvjitlink-sys · 检查链接库" ID="ID_cr000000000000000000000495" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/doctor.rs#L557-L561">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>独立探测 nvJitLink，回答系统能否进行设备链接。能加载 NVVM 还不足以证明链接器可用。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L24</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L113</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/doctor.rs#L557-L561</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-artifacts · 发布 · 传递编译选项" ID="ID_cr000000000000000000000496" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L472-L474">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>按共同格式读取随产物输出的编译选项，保留目标和调试策略，让后续消费端可核对。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L25</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L472-L474</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-tile-export · 解释导出描述" ID="ID_cr000000000000000000000497" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L45">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>进入 tilelib 时，需要与宏及后端共用 TileExportDesc、ABI 参数种类和描述文件后缀。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L26</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L124</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L45</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-tilebc · 写 Tile 字节码" ID="ID_cr000000000000000000000498" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L46">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>用统一的 Declaration、Implementation、Library 和版本定义生成接口与实现，命令行无需自己拼二进制字段。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L27</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L128</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L46</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  ptx-parse · 查证 PTX 目标" ID="ID_cr000000000000000000000499" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L386-L398">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从生成物的 .target 取出实际架构。命令行上的目标只是请求，后端可能作调整。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L28</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L386-L398</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  ptx-schedule · 发起多轮扰动" ID="ID_cr000000000000000000000500" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1011-L1014">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把调度实验选项交给 run_campaign。基线、种子与结果判定集中在同一库，CLI 负责入参和退出状态。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L29</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L136</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1011-L1014</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  reserved-oxide-symbols · 约定握手变量" ID="ID_cr000000000000000000000501" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/materialize.rs#L12-L15">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>前端设置物化及工具来源环境变量，后端用同一组常量读取，降低两端拼写漂移的风险。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L30</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/materialize.rs#L12-L15</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-artifact-finalizer" ID="ID_cr000000000000000000000506" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p7" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>在无需创建驱动上下文的阶段处理 NVVM IR 与 LTOIR 的收尾工作。分离链接和模块执行，便于离线构建和复用。</p>
                <p>默认直接依赖　libnvvm-sys、nvjitlink-sys、ptx-parse</p>
                <p>默认直接使用者　cargo-oxide、cuda-host、mir-importer、oxide-tile-provider、rustc_codegen_cuda</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  libnvvm-sys · 同根加载 NVVM" ID="ID_cr000000000000000000000503" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L44-L52">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>按工具包根目录配对 libdevice 和 libNVVM，宿主工具加载 provider 时可指定自己的工具包。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L112</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L44-L52</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  nvjitlink-sys · 规范链接输入" ID="ID_cr000000000000000000000504" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L320-L325">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>在调用 nvJitLink 前统一解释 PTX 的终止符与字节范围，避免摘要和链接器看到不同输入。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L13</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L113</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L320-L325</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  ptx-parse · 清点可启动入口" ID="ID_cr000000000000000000000505" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L132-L138">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从 PTX 的可调用项中只取 .entry。设备辅助函数即使同名可见也不能充当可启动内核。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L14</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L132-L138</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-device" ID="ID_cr000000000000000000000509" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p8" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将线程标识、独占写入、共享内存、线程束操作和设备指令暴露给内核。限制索引构造能把写入纪律放进类型，但仍需可信的启动几何。</p>
                <p>默认直接依赖　cuda-macros、cuda-repr</p>
                <p>默认直接使用者　cuda-host、cute-rs、cutlass-primitives</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-macros · 导出设备宏" ID="ID_cr000000000000000000000507" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L15-L20">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>内核作者从 cuda-device 取得宏。工作区为这条路径关闭宏的默认 host 特性，纯设备包可以只引入描述与命名工具。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml#L17</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L102</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L15-L20</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-repr · 原子与整数同布局" ID="ID_cr000000000000000000000508" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/atomic.rs#L187">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>透明包装的设备原子类型为底层整数实现 DeviceRepr，允许更换缓冲的元素视图，仍需遵守原子的别名规则。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml#L20</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/atomic.rs#L187</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-host" ID="ID_cr000000000000000000000518" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p9" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将宏推导的参数类型映射到驱动需要的指针、长度和标量，查找二进制内嵌的设备程序。负责衔接两侧表示，不判断算子数学结果。</p>
                <p>默认直接依赖　cuda-artifact-finalizer、cuda-core、cuda-device、cuda-macros、oxide-artifacts · 发布、ptx-parse</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-device · 验证原子视图" ID="ID_cr000000000000000000000510" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/tests/shared_launch_lifetimes.rs#L87-L90">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>清单列作普通依赖。可直接定位的显式引用在 async 集成测试中，用原子视图验证提交后底层缓冲能否保持有效。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L95</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/tests/shared_launch_lifetimes.rs#L87-L90</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-macros · 生成主机入口" ID="ID_cr000000000000000000000511" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L175-L184">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>显式请求 host，重导出同步启动和模块宏。async 特性还会开放懒提交的启动宏。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L17</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L102</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L175-L184</p>
                  <p>显式请求　host</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-core · 装入主机上下文" ID="ID_cr000000000000000000000512" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L90">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>在加载层使用核心包的 CudaContext、CudaModule 与驱动错误，让产物选择和底层资源生命周期分开处理。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L18</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L110</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L90</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-artifact-finalizer · 补完 NVVM 产物" ID="ID_cr000000000000000000000513" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L279-L282">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>运行时选择到待编译 IR 后再发现 NVVM 编译器。复用离线物化使用的工具发现和选项模型。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L19</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L96</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L279-L282</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  ptx-parse · 诊断泛型入口" ID="ID_cr000000000000000000000514" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs#L131-L138">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>提取合并 PTX 中的 .entry 建立诊断索引，避免把 .func 算进类型 ID 查找。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L20</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs#L131-L138</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-artifacts · 发布 · 解包宿主文件" ID="ID_cr000000000000000000000515" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L109-L111">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>读取二进制中的设备产物，再按模块、入口和目标决定可装载版本。与 cuda-core 共享发布包的类型身份。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L22</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L109-L111</p>
                  <p>显式请求　object-read</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="可选  cuda-async · 适配异步切片" ID="ID_cr000000000000000000000516" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L565-L568">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>打开 async 后为 DeviceBox 切片实现内核参数接口。默认启动路径可省掉异步执行层。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L24</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L111</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L565-L568</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  oxide-artifacts · 发布 · 构造测试产物" ID="ID_cr000000000000000000000517" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs#L284-L288">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>开发项供测试构造嵌入对象的输入。这里是带 Unix 路径接口的映射文件测试，Windows 解析到声明不代表会执行这个测试。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L38</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs#L284-L288</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-intrinsics" ID="ID_cr000000000000000000000519" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p11">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生成底层固有函数及 ABI 目录，向不同编译阶段提供共同的指令身份。实际是否能发出该指令还取决于目标和降低路径。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-intrinsics-gen" ID="ID_cr000000000000000000000522" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p10" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>从上游定义和项目规则抽取指令信息，确定性地产生声明和分派表。改生成规则后可以重建多处派生文件，代价是多了一致性验收环节。</p>
                <p>默认直接依赖　cuda-target-spec、ptx-parse</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-target-spec · 核对目标下限" ID="ID_cr000000000000000000000520" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs#L42-L53">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>查询 SM 首次可由哪个 PTX 版本表示，拒绝硬件下限和指令集版本自相矛盾的记录。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml#L14</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L76</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs#L42-L53</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  ptx-parse · 解析指令模板" ID="ID_cr000000000000000000000521" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/ptx.rs#L6">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>共享 PTX 文档、解析错误和顶层拆分规则，让寄存器列表内部的逗号保留在同一操作数中。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml#L19</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/ptx.rs#L6</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-macros" ID="ID_cr000000000000000000000529" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p12" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>从一次 kernel 声明同时生成设备标记和主机接口，避免手工维护两份签名。宏只看到语法，还要靠编译期 trait 与运行时检查核实真实类型和值。</p>
                <p>默认直接依赖　oxide-tile-export、reserved-oxide-symbols</p>
                <p>默认直接使用者　cuda-device、cuda-host</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  reserved-oxide-symbols · 生成保留符号" ID="ID_cr000000000000000000000523" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/constants.rs#L13">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>生成常量内存符号时调用共享命名器。代码生成与运行时可以按协议恢复名称。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L42</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/constants.rs#L13</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-tile-export · 序列化导出签名" ID="ID_cr000000000000000000000524" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L16-L19">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>tile_export 按共享词汇构建导出描述。宏可以只产出元数据，重型字节码工具留给后续阶段。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L45</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L124</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L16-L19</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  cutlass-primitives · 编译描述符样例" ID="ID_cr000000000000000000000525" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/grid_constant_arguments.rs#L7-L9">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>测试用实际 TensorMap 和布局实例验证 grid_constant 参数形式，使用方能及早发现宏生成签名漂移。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L48</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L84</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/grid_constant_arguments.rs#L7-L9</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  cuda-host · 解析主机展开" ID="ID_cr000000000000000000000526" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L62">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>编译测试需要真实 RowWidth 与主机入口，并显式请求 async。由此出现回到 cuda-macros 的开发依赖环。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L55</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L97</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L62</p>
                  <p>显式请求　async</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  cuda-core · 检查启动维数" ID="ID_cr000000000000000000000527" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L61">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把核心包的二维 LaunchConfig 传给生成的 prepare 方法，能在类型检查时发现维数不匹配。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L56</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L110</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L61</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  cuda-device · 验证设备语法" ID="ID_cr000000000000000000000528" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L12-L14">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>通过设备包公开的 Uniform、DisjointSlice 和宏编译样例，验证用户从设备入口实际看到的接口。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L57</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L95</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L12-L14</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-oxide-codegen" ID="ID_cr000000000000000000000545" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p14" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>组织从已导入 IR 到设备产物的准备、验证、降低和工具调用。接口与 rustc 分开，为其他前端复用后端留出位置，内部 IR 仍要匹配仓库修订。</p>
                <p>默认直接依赖　cuda-oxide-mlir-export、cuda-target-spec、dialect-cute、dialect-iket、dialect-mir、dialect-nvvm、iket-lower、lean-exporter、libnvvm-sys、llvm-export、mir-lower、mir-transforms、nvvm-transforms、ptx-parse、reserved-oxide-symbols</p>
                <p>默认直接使用者　mir-importer</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-target-spec · 解算目标架构" ID="ID_cr000000000000000000000530" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L146">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把目标字符串与设备提示交给统一 SM 下限策略，使架构选择与后面指令能力验证共享口径。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L14</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L76</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L146</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  ptx-parse · 编辑发射的 PTX" ID="ID_cr000000000000000000000531" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L18">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>对 PTX 完成语法解析后再按位置编辑，保护指令之外的文本和嵌套参数。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L16</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L18</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-mir · 识别 MIR 函数" ID="ID_cr000000000000000000000532" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/api.rs#L378">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>按操作类型读取 MirFuncOp，对前端构造的模块做结构化检查，避免从文本外形推断函数。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L18</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/api.rs#L378</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  lean-exporter · 插入证明检查" ID="ID_cr000000000000000000000533" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L210-L215">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>在准备阶段将带验证要求的内核交给 Lean 导出与检查路径，错误归到验证阶段，保留其消息。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L19</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L82</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L210-L215</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-iket · 保留事件语义" ID="ID_cr000000000000000000000534" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L10-L17">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>在代码生成末段识别 mark、range 与 token 等操作，保留在高层选择插桩策略的机会。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L20</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L87</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L10-L17</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-nvvm · 落到内联 PTX" ID="ID_cr000000000000000000000535" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L22">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>晚期插桩可产生 NVVM 方言的 InlinePtxOp。这个方向从语义事件通往设备端表示。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L21</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L22</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-cute · 检查 CuTe 操作" ID="ID_cr000000000000000000000536" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1031-L1034">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>交给方言自己的语义检查器验证模块。能构造操作与满足拷贝、布局和协作约束是两道不同检查。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L22</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L85</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1031-L1034</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-oxide-mlir-export · 选择 MLIR 导出" ID="ID_cr000000000000000000000537" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L36-L39">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>外部消费者要读取特定 MLIR 形式。渲染和兼容配置下沉到单独出口，主流程仍能选择原生路径。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L23</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L81</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L36-L39</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  iket-lower · 安排插桩元数据" ID="ID_cr000000000000000000000538" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L23-L27">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>复用占位 PTX、事件编码和规划逻辑，让何时插入与如何编码分别演进。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L24</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L91</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L23-L27</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  mir-lower · 降到 LLVM 方言" ID="ID_cr000000000000000000000539" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs#L42-L49">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把 FMA 收缩开关、指令后端和模块消歧标识一并传下去。上层选策略，转换层处理每个操作。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L25</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L90</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs#L42-L49</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  mir-transforms · 选择展开策略" ID="ID_cr000000000000000000000540" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L267-L269">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>根据准备选项区分只处理显式展开提示和同时启用自动展开，复用同一分析状态。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L26</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L93</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L267-L269</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  llvm-export · 统一外部声明" ID="ID_cr000000000000000000000541" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L73-L77">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把设备外部函数的签名适配到 LLVM 导出器要求的接口，输出端无需认识全部上层结构。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L27</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L73-L77</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  libnvvm-sys · 定位设备数学库" ID="ID_cr000000000000000000000542" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L503">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>尝试定位 libdevice，将可用性带入后续编译选择。查找与真正链接是分开的阶段。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L28</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L112</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L503</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  nvvm-transforms · 适配 NVVM 版本" ID="ID_cr000000000000000000000543" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L637-L640">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把已经生成的操作转到目标 NVVM 方言与能力允许的形式，后续序列化才有稳定输入。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L29</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L94</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L637-L640</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  reserved-oxide-symbols · 共享指针策略" ID="ID_cr000000000000000000000544" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs#L95-L97">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>按共享名字读取短指针开关，避免命令行写入和后端读取两套变量名。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L36</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs#L95-L97</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-oxide-mlir-export" ID="ID_cr000000000000000000000552" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p15" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>按输出配置映射并打印 MLIR。不同消费者只接受各自的操作与属性集合，映射失败要在交付下游前暴露。</p>
                <p>默认直接依赖　cute-layout、dialect-cute、dialect-mir、dialect-nvvm、llvm-export、reserved-oxide-symbols</p>
                <p>默认直接使用者　cuda-oxide-codegen</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  dialect-mir · 映射 MIR 元素类型" ID="ID_cr000000000000000000000546" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/elementwise.rs#L302">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>MLIR 发射需要区分源方言的半精度类型，保留决定目标指令及数据形状的信息。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L15</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/elementwise.rs#L302</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-nvvm · 分派矩阵操作" ID="ID_cr000000000000000000000547" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L237-L239">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>按注册的 RegisterMmaOp 标识分派发射逻辑，语义操作和目标表示之间保留检查点。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L16</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L237-L239</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-cute · 推断协作拷贝宽度" ID="ID_cr000000000000000000000548" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L45">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从 CuTe 方言取得元素宽度，导出时据此选择合法的协作拷贝路径。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L17</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L85</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L45</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cute-layout · 限制静态枚举" ID="ID_cr000000000000000000000549" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L90">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>调用布局检查的统一规模上限，防止大布局在静态验证时产生失控的枚举成本。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L18</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L83</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L90</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  llvm-export · 识别数组和向量" ID="ID_cr000000000000000000000550" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/primitives.rs#L195-L200">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>MLIR 输出仍可能遇到 LLVM 方言的数组或向量。转换先判别确切类型再按目标语义渲染。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L19</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/primitives.rs#L195-L200</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  reserved-oxide-symbols · 辨认设备导出" ID="ID_cr000000000000000000000551" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs#L226">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>借共享谓词判断源符号是否已经具备设备身份，避免跨出口后命名不一致。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L20</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs#L226</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cuda-target-spec" ID="ID_cr000000000000000000000553" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p16">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>统一解析 GPU 目标和 PTX 版本下限。把硬件代号、可用指令与工具版本的约束集中起来，避免构建与加载各自猜测。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cuda-intrinsics-gen、cuda-oxide-codegen、libnvvm-sys</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cuda-toolkit-discovery" ID="ID_cr000000000000000000000554" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p17">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>统一查找 CUDA Toolkit 路径。让多个动态加载库共享查找政策，避免分别命中不同安装位置。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　libnvvm-sys、nvjitlink-sys</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cute-layout" ID="ID_cr000000000000000000000555" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p320">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用形状和步长表达坐标到存储位置的映射，组合、切分、求逆都复用同一套代数。布局能脱离实际 GPU 测试，减少手算地址散落到内核中的机会。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cuda-oxide-mlir-export、cute-rs、dialect-cute、mir-importer</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cute-rs" ID="ID_cr000000000000000000000560" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p321" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>让用户用张量视图、拷贝和 MMA 原语、操作数角色与流水线类型表达硬件计算。布局错误可以提前暴露，线程集体是否全部到达仍要单独保证。</p>
                <p>默认直接依赖　cuda-device、cute-layout</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cute-layout · 计算持久化分块" ID="ID_cr000000000000000000000556" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L352">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>用 grouped-M 布局将线性工作编号映射到二维输出块。调度顺序和布局代数可一起检验。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L11</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L83</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L352</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-device · 共享线程束操作" ID="ID_cr000000000000000000000557" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/arch.rs#L73">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从设备库调用 shuffle_sync，把指定通道的值广播到参与线程，集体算法避免直接拼 PTX。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L95</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/arch.rs#L73</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="可选  cuda-core · 允许主机传描述符" ID="ID_cr000000000000000000000558" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L101">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>打开 host 特性才让 TensorMap 实现核心包的 DeviceCopy。纯设备路径无需承担主机接口依赖。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L13</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L110</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L101</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  cuda-host · 补足宏生成路径" ID="ID_cr000000000000000000000559" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L21">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>清单注释说明混合工作区检查会让示例展开主机元数据。主机包用作开发依赖，在测试图里能看到这条边。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L21</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L97</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cutlass-primitives" ID="ID_cr000000000000000000000564" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p322" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>提供入口属性和接近指令的类型化原语，供显式控制硬件的代码使用。它与完整的 CuTe 张量抽象有不同的职责范围。</p>
                <p>默认直接依赖　cuda-device</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-device · 发出异步拷贝" ID="ID_cr000000000000000000000561" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/async_copy.rs#L30-L32">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把按字节数分类的拷贝原语接到设备库的 cp.async 封装上。高层继续负责共享内存地址与阶段调度。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L11</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L95</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/async_copy.rs#L30-L32</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="可选  cuda-core · 主机编码 TMA" ID="ID_cr000000000000000000000562" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs#L10">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>host 特性引入核心包的驱动接口，将 TensorMap 的主机编码能力与设备原语分开。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L110</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs#L10</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  cuda-host · 支持混合特性测试" ID="ID_cr000000000000000000000563" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L22">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>宏测试在特性合并时也会生成主机端引用。清单把相关包放在开发图，默认设备图保持精简。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L22</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L97</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="dialect-cute" ID="ID_cr000000000000000000000567" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p323" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将布局和操作数角色保留到 IR，在交付 CUTLASS 前检查整个模块，避免局部类型正确的片段拼接出不兼容的计算。</p>
                <p>默认直接依赖　cute-layout、dialect-mir</p>
                <p>默认直接使用者　cuda-oxide-codegen、cuda-oxide-mlir-export、mir-importer</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cute-layout · 检验布局对齐" ID="ID_cr000000000000000000000565" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/epilogue.rs#L275-L277">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从共享布局代数获得相位对齐并与相应操作要求比较，形状相符仍可能不满足硬件前提。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml#L17</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L83</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/epilogue.rs#L275-L277</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-mir · 检验拷贝指针" ID="ID_cr000000000000000000000566" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/global.rs#L8">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>寄存器到全局内存的操作需要核对 MIR 指针、元素类型与地址空间，避免把布局正确等同于地址合法。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml#L20</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/global.rs#L8</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="dialect-iket" ID="ID_cr000000000000000000000568" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p18">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>记录在内核中希望观察的事件及其语义，暂不绑定采样手段。后端因此可以决定消除观测点或插入具体记录动作。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cuda-oxide-codegen、iket-lower、mir-importer</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="dialect-mir" ID="ID_cr000000000000000000000569" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p19">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用 Pliron 操作、类型与属性保存 Rust MIR 中的控制流、内存和类型信息。它给多个优化和检查过程提供共同表示，避免每个过程直接依赖 rustc 内部对象。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cuda-oxide-codegen、cuda-oxide-mlir-export、dialect-cute、dialect-nvvm、lean-exporter、mir-importer、mir-lower、mir-transforms、rustc_codegen_cuda</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="dialect-nvvm" ID="ID_cr000000000000000000000571" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p20" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>为 GPU 专属操作提供明确的语义节点，让验证和变换能够识别特殊寄存器、同步及指令约束，避免依赖后期字符串匹配。</p>
                <p>默认直接依赖　dialect-mir</p>
                <p>默认直接使用者　cuda-oxide-codegen、cuda-oxide-mlir-export、lean-exporter、mir-importer、mir-lower、rustc_codegen_cuda</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  dialect-mir · 限制指针原子操作" ID="ID_cr000000000000000000000570" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L157">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>原子操作验证时检查 MIR 指针的地址空间。前端类型一直参与合法性判定。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L157</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="dialect-ptx" ID="ID_cr000000000000000000000573" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p21" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把 PTX 文本投影成结构化操作，在保留源码关系的同时支持指令级分析。与直接面向 Rust 的 MIR 方言处在不同阶段。</p>
                <p>默认直接依赖　ptx-parse</p>
                <p>默认直接使用者　ptx-schedule</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  ptx-parse · 保存可调用项类别" ID="ID_cr000000000000000000000572" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/attributes.rs#L24-L29">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把解析器的 Entry 和 Function 转成方言属性，使后续分析无须重新识别 PTX 指令前缀。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml#L17</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/attributes.rs#L24-L29</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="fuzzer" ID="ID_cr000000000000000000000574" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p22">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>通过适配器和轨迹接口比较编译结果。内部 rustlantis 是独立生成工具，不作为业务运行时的 Cargo 依赖。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="iket-lower" ID="ID_cr000000000000000000000576" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p30" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把语义事件、目标能力与兼容策略合成插桩计划，编码事件名和元数据。将测量策略与被测内核分离，便于比较不同观测开销。</p>
                <p>默认直接依赖　dialect-iket</p>
                <p>默认直接使用者　cuda-oxide-codegen</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  dialect-iket · 编码事件载荷" ID="ID_cr000000000000000000000575" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/metadata.rs#L9">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>在 CUBIN 事件元数据编码中复用方言的载荷类型，避免另造一套编号口径。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L87</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/metadata.rs#L9</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="lean-exporter" ID="ID_cr000000000000000000000579" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p31" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将受支持的标量 MIR 子集导出给 Lean 验证模型。证明范围受可翻译操作和显式前提限制，不能从单个证明推出整个程序正确。</p>
                <p>默认直接依赖　dialect-mir、dialect-nvvm</p>
                <p>默认直接使用者　cuda-oxide-codegen</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  dialect-mir · 恢复高层值形状" ID="ID_cr000000000000000000000577" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L15-L18">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>翻译程序时保留切片、结构、枚举与指针种类。只有低层机器整数就很难恢复这些验证条件。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml#L16</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L15-L18</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-nvvm · 翻译硬件同步" ID="ID_cr000000000000000000000578" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L19-L25">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从 NVVM 方言识别集群屏障与作用域原子操作，使同步参与语义翻译。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml#L17</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L19-L25</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="libnvvm-sys" ID="ID_cr000000000000000000000582" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p32" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>运行时装载 NVVM 编译接口，将 NVIDIA 编译库的存在性与主程序编译分离。此层仍需维护 C ABI 和资源释放顺序。</p>
                <p>默认直接依赖　cuda-target-spec、cuda-toolkit-discovery</p>
                <p>默认直接使用者　cargo-oxide、cuda-artifact-finalizer、cuda-oxide-codegen</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-toolkit-discovery · 定位动态编译库" ID="ID_cr000000000000000000000580" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L660">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>使用工具包发现器产生 libNVVM 候选路径，FFI 层再负责加载并解析导出符号。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L77</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L660</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-target-spec · 复用目标类型" ID="ID_cr000000000000000000000581" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L61">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>重导出 CudaArch 和解析错误。工具封装及策略层处理同一种架构标识。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml#L13</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L76</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L61</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="llvm-export" ID="ID_cr000000000000000000000585" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p33" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把结构化 LLVM 方言输出成工具链消费的文本 IR。打印器负责语法和属性表示，语义变换由更早的阶段承担。</p>
                <p>默认直接依赖　reserved-oxide-symbols</p>
                <p>默认直接使用者　cuda-oxide-codegen、cuda-oxide-mlir-export、mir-importer、mir-lower、nvvm-transforms、rustc_codegen_cuda</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  reserved-oxide-symbols · 保留参数有效性" ID="ID_cr000000000000000000000583" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/lib.rs#L240-L242">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>用约定的属性键标记引用参数，并在后续按同样规则解析参数下标，避免丢失入参约束。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml#L22</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/lib.rs#L240-L242</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  libnvvm-sys · 实测 PTX 参数存储" ID="ID_cr000000000000000000000584" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/grid_constant.rs#L247-L253">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>测试将 LLVM IR 交给真实 libNVVM 检查参数布局，找不到动态库的环境会跳过这一项。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml#L26</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L112</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/grid_constant.rs#L247-L253</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="mir-importer" ID="ID_cr000000000000000000000597" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p34" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把 Rust 编译器提供的具体函数和类型翻译成项目可操作的 IR。翻译阶段需要保留布局、类型与设备固有函数语义，过早丢失会使后续验证无据可依。</p>
                <p>默认直接依赖　cuda-artifact-finalizer、cuda-oxide-codegen、cute-layout、dialect-cute、dialect-iket、dialect-mir、dialect-nvvm、llvm-export、mir-lower、oxide-artifacts · 发布、reserved-oxide-symbols</p>
                <p>默认直接使用者　rustc_codegen_cuda</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  llvm-export · 传递调试位置" ID="ID_cr000000000000000000000586" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L475-L477">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把全局变量调试信息挂上操作，之后按 LLVM 导出器可识别的格式输出，保留源位置。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L16</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L475-L477</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-mir · 标识 Rust 静态量" ID="ID_cr000000000000000000000587" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L328-L330">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>导入时区分导出和内部静态量，采用与后续 MIR 操作一致的符号键。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L17</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L328-L330</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-iket · 映射事件令牌" ID="ID_cr000000000000000000000588" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L745">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>遇到设备库的 RangeToken，构造语义方言的令牌类型。后续仍能区分事件与普通整数。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L18</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L87</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L745</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-nvvm · 构造异步预取" ID="ID_cr000000000000000000000589" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/tma.rs#L64">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>生成的翻译器查找具体 NVVM 预取操作的注册信息。新增指令要同步更新声明、翻译与操作定义。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L19</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/tma.rs#L64</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-cute · 检查流水线角色" ID="ID_cr000000000000000000000590" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/classify.rs#L307">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>根据接收者和 Producer 属性识别 producer_acquire，不能只凭方法名认定设备操作。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L20</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L85</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/classify.rs#L307</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cute-layout · 计算 TMA 对齐" ID="ID_cr000000000000000000000591" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L608-L611">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从共享布局和元素字节数计算相位对齐。这里有直接布局运算，也有用定义路径识别标记类型的另一套逻辑。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L21</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L83</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L608-L611</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  mir-lower · 对读字节布局" ID="ID_cr000000000000000000000592" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/promoted.rs#L1542-L1549">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>清单列为普通项。这里是回归测试，用 lower 的字节保真判据防止导入时允许的聚合布局在下一层错位。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L22</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L90</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/promoted.rs#L1542-L1549</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-artifact-finalizer · 输出预期入口" ID="ID_cr000000000000000000000593" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L989-L992">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>将内核集合写成最终化阶段认识的配套文本，使链接后还能检测入口丢失。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L23</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L96</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L989-L992</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-artifacts · 发布 · 编码调试策略" ID="ID_cr000000000000000000000594" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L965-L971">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把编译端的调试级别转换到产物协议的枚举。作为后端依赖时解析到本地副本，单独解析则用发布包。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L24</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L965-L971</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-oxide-codegen · 传递模块请求" ID="ID_cr000000000000000000000595" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L40-L43">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>翻译层通过内部接口组装 ModulePipelineRequest 并交给 compile_translated_module。生成器可以在没有 rustc 前端的场合独立使用。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L25</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L92</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L40-L43</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  reserved-oxide-symbols · 保存常量参数约束" ID="ID_cr000000000000000000000596" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L45-L47">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>用统一属性名前缀记录 grid_constant 参数的对齐和指向类型，避免到后端时只剩一个指针。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L26</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L45-L47</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="mir-lower" ID="ID_cr000000000000000000000603" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p35" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把 MIR 操作逐步改写成更接近 LLVM 的操作。此处必须决定地址计算、参数布局及控制流表示，后续文本输出很难再恢复原意。</p>
                <p>默认直接依赖　dialect-mir、dialect-nvvm、llvm-export、mir-transforms、reserved-oxide-symbols</p>
                <p>默认直接使用者　cuda-oxide-codegen、mir-importer、rustc_codegen_cuda</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  llvm-export · 创建 LLVM 操作" ID="ID_cr000000000000000000000598" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/basic.rs#L39-L46">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>用导出层的内联汇编操作承载模板、约束、结果类型和汇编种类，然后替换原操作。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L14</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/basic.rs#L39-L46</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-mir · 还原聚合字段地址" ID="ID_cr000000000000000000000599" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L12-L13">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>区分元组、结构、枚举与联合体的源类型，结合槽位布局计算字段地址。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L17</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L12-L13</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-nvvm · 理解 WGMMA 时序" ID="ID_cr000000000000000000000600" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L69-L78">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>延迟累加器逻辑必须认识矩阵操作、提交、围栏和等待操作，才能决定值何时可被消费。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L18</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L69-L78</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  mir-transforms · 复用循环分析" ID="ID_cr000000000000000000000601" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L79">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>使用归纳变量和循环结构分析来处理跨迭代的 WGMMA 累加，避免在低层重新猜测循环。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L19</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L93</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L79</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  reserved-oxide-symbols · 还原外部函数名" ID="ID_cr000000000000000000000602" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/call.rs#L106">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>导入器靠保留前缀发现设备外部符号。生成 LLVM 调用前还原原始名称，供外部定义参与链接。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L21</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/call.rs#L106</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="mir-transforms" ID="ID_cr000000000000000000000606" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p36" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>在较高层表示仍保留循环和聚合结构时进行分析、展开与标量化。必须先证明变换前提，并限制代码量膨胀。</p>
                <p>默认直接依赖　dialect-mir、reserved-oxide-symbols</p>
                <p>默认直接使用者　cuda-oxide-codegen、mir-lower</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  dialect-mir · 检查内联意图" ID="ID_cr000000000000000000000604" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L672-L674">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>标量化借用聚合之前读取 MIR 的内联属性。优化依据包含显式提示，不能单看局部指令形状。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml#L13</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L672-L674</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  reserved-oxide-symbols · 排除可外调符号" ID="ID_cr000000000000000000000605" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L802-L804">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>导出函数可能有模块外调用者。遇到设备导出就拒绝用当前模块的调用点证明所有实参都来自本地槽位。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml#L14</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L802-L804</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="nvjitlink-sys" ID="ID_cr000000000000000000000608" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p37" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>动态发现并封装 nvJitLink 符号，承接设备代码链接。构建成功并不等于运行环境有正确版本的动态库。</p>
                <p>默认直接依赖　cuda-toolkit-discovery</p>
                <p>默认直接使用者　cargo-oxide、cuda-artifact-finalizer</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-toolkit-discovery · 查找设备链接库" ID="ID_cr000000000000000000000607" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L810">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>共享工具包搜索与平台路径逻辑，FFI 包只负责加载和调用 nvJitLink。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L77</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L810</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="nvvm-transforms" ID="ID_cr000000000000000000000610" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p38" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>根据目标与 NVVM 能接受的规则调整 LLVM 层操作。同一段中间代码在某个后端合法，不保证下一个工具能接收。</p>
                <p>默认直接依赖　llvm-export</p>
                <p>默认直接使用者　cuda-oxide-codegen</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  llvm-export · 检查可转换语义" ID="ID_cr000000000000000000000609" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L14-L26">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>读取 LLVM 方言的溢出标记、原子序、浮点标记和操作接口，旧版本没有等价形式时需要报错。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/Cargo.toml#L13</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L14-L26</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="oxide-artifacts · 本地" ID="ID_cr000000000000000000000611" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p39">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用架构无关的数据结构描述设备产物、目标和打包格式。默认只带元数据。本次实测中只请求 object-read 或 object-write 都会经 object 同时启用两端。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　rustc_codegen_cuda</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="oxide-tile-export" ID="ID_cr000000000000000000000612" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p40">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>给暴露到 Tile 库的设备函数定义可序列化描述。宏与打包工具交换这份约定，便于分开构建。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cargo-oxide、cuda-macros、oxide-tile-provider、oxide-tilebc、rustc_codegen_cuda</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="oxide-tile-provider" ID="ID_cr000000000000000000000617" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p42" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>作为动态提供者接收 Tile 汇编器回调，枚举、筛选与实例化可用实现。相较提前打包所有实现，动态选择要求调用双方保持 ABI 一致。</p>
                <p>默认直接依赖　cuda-artifact-finalizer、oxide-tile-export、oxide-tile-provider-sys、oxide-tilebc</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-artifact-finalizer · 按请求编译实现" ID="ID_cr000000000000000000000613" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L30">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>provider 收到目标和实例化请求后使用 NVVM 编译器与统一选项物化设备实现。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L96</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L30</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-tile-provider-sys · 暴露回调 ABI" ID="ID_cr000000000000000000000614" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L53">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>向导出宏重导出低层绑定，让生成的动态库入口与宿主期待的 FFI 布局一致。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L13</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L134</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L53</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-tile-export · 解析可服务项" ID="ID_cr000000000000000000000615" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L9">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>随设备代码保存 TileExportDesc，回答汇编器请求某个导出时是否有匹配的参数和实现。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L14</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L124</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L9</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-tilebc · 生成实现描述" ID="ID_cr000000000000000000000616" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L10">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>复用描述转换器及字节码版本，与静态库生成路径对齐，实例化时才能返回汇编器能解释的实现。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L15</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L128</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L10</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="oxide-tile-provider-sys" ID="ID_cr000000000000000000000618" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p41">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>按编译器头文件生成 Tile IR 链接提供者的 C ABI，集中处理版本与布局差异。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　oxide-tile-provider</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="oxide-tilebc" ID="ID_cr000000000000000000000620" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p43" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>根据导出描述生成 Tile 库需要的字节码。接口针对导出的库，不承担全套 cuTile 用户程序的前端编译。</p>
                <p>默认直接依赖　oxide-tile-export</p>
                <p>默认直接使用者　cargo-oxide、oxide-tile-provider</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  oxide-tile-export · 建模访问与同步" ID="ID_cr000000000000000000000619" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L19">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把导出描述中的访问、元素和同步约束映射到 Tile 库模型，静态生成与动态 provider 共用。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml#L12</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L124</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L19</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="ptx-parse" ID="ID_cr000000000000000000000621" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p44">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>保留原始文本位置并解析 PTX 结构。没有变动的内容可原样回写，降低分析工具破坏汇编细节的风险。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cargo-oxide、cuda-artifact-finalizer、cuda-host、cuda-intrinsics-gen、cuda-oxide-codegen、dialect-ptx、ptx-schedule</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="ptx-schedule" ID="ID_cr000000000000000000000625" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p45" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>从 PTX 构建调度分析并实施可复现的指令顺序扰动。得到候选顺序后还需用真实硬件验证性能和行为。</p>
                <p>默认直接依赖　dialect-ptx、oxide-artifacts · 发布、ptx-parse</p>
                <p>默认直接使用者　cargo-oxide</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  dialect-ptx · 构建控制流" ID="ID_cr000000000000000000000622" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L13">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>用 PTX 方言的 ControlFlow 验证候选位置与分支关系，为插入扰动提供结构约束。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml#L16</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L88</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L13</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-artifacts · 发布 · 选择待改写载荷" ID="ID_cr000000000000000000000623" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L850-L854">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从可执行文件里取出嵌入包，按入口与种类筛选内容，防止把非 PTX 二进制当指令文本处理。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml#L17</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L850-L854</p>
                  <p>显式请求　object-read</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  ptx-parse · 提交局部编辑" ID="ID_cr000000000000000000000624" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L14">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>在保留原始位置的 PTX 文档上组织 EditScript。编辑边界直接决定插入的行注释会不会吞掉下一条指令。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml#L18</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L14</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="reserved-oxide-symbols" ID="ID_cr000000000000000000000626" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p46">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>集中维护编译器、宏与构建工具约定的保留符号。重命名一端会使入口发现或产物关联失败，因此把这项协议与实际编译逻辑分开。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cargo-oxide、cuda-macros、cuda-oxide-codegen、cuda-oxide-mlir-export、llvm-export、mir-importer、mir-lower、mir-transforms、rustc_codegen_cuda</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="独立后端" ID="ID_cr000000000000000000000638" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#ws-rustc" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>rustc 私有接口和动态后端的构建要求独立。清单在本地路径上打补丁，以便后端与 MIR 导入器共用一份产物协议实现。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="rustc_codegen_cuda" ID="ID_cr000000000000000000000637" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p47" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>接触 rustc 内部接口，收集单态化后的设备可达实例，再让宿主 LLVM 后端继续编译 CPU 代码并链接设备产物。独立工作区隔离固定 rustc-dev 版本带来的构建约束。</p>
                <p>默认直接依赖　cuda-artifact-finalizer、dialect-mir、dialect-nvvm、llvm-export、mir-importer、mir-lower、oxide-artifacts · 本地、oxide-tile-export、reserved-oxide-symbols</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  mir-importer · 移交设备代码" ID="ID_cr000000000000000000000628" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1303-L1308">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>后端完成函数收集与配置转换，再调用 run_pipeline。rustc 私有类型的适配集中在入口侧。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L26</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1303-L1308</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  mir-lower · 声明降级库" ID="ID_cr000000000000000000000629" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L27">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>后端把它列作普通依赖。该包的 Rust 文件未找到直接命名引用。转换入口可从 mir-importer 经 cuda-oxide-codegen 另行追踪。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L27</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  llvm-export · 映射调试级别" ID="ID_cr000000000000000000000630" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1367-L1374">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把 rustc 的 DebugInfo 映射为 LLVM 导出层使用的 DebugKind，组织设备调试信息。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L28</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1367-L1374</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-mir · 保留内联指令" ID="ID_cr000000000000000000000631" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1108-L1110">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从收集到的函数记录 InlineIntentAttr，交给后续导入和优化处理。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L29</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1108-L1110</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  dialect-nvvm · 声明 NVVM 方言" ID="ID_cr000000000000000000000632" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L30">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>后端直接列出这个包。未找到后端 Rust 文件中的直接命名引用，导入与降级层各有独立使用证据。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L30</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  reserved-oxide-symbols · 选出编译目标包" ID="ID_cr000000000000000000000633" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L436-L438">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>依据共享环境变量限定设备代码生成的包，避免把整个依赖图都当作用户内核入口。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L31</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L436-L438</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-tile-export · 留下导出清单" ID="ID_cr000000000000000000000634" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1019-L1024">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>将从元数据恢复的 TileExportDesc 写到约定后缀的文件，供后续 tilelib 读取。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L33</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1019-L1024</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  oxide-artifacts · 发布 · 封装宿主对象" ID="ID_cr000000000000000000000635" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1132-L1139">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把设备包写入目标平台的宿主对象。根清单明确要求 Windows 的本地 COFF 写入逻辑，解析结果要按构建入口看。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L34</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1132-L1139</p>
                  <p>显式请求　object-write</p>
                  <p>实际解析为本地　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-artifact-finalizer · 物化设备镜像" ID="ID_cr000000000000000000000636" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L17-L20">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>显式请求物化时使用统一的最终化选项、编译器、输出和资源用量类型，复用命令行校验过的策略。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L37</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L17-L20</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
      </node>
      <node TEXT="cutile-rs" ID="ID_cr000000000000000000000670" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#ws-tile" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>张量接口、宏、IR、运行时编译、算子和示例在这一侧。高成本的上游转换器包装不在默认成员内。cuTile 与 Oxide 之间可以通过产物协议交换实现。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="cuda-tile-rs" ID="ID_cr000000000000000000000639" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p358">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>构建上游 C++ 转换器并提供字节码解码入口。昂贵的 LLVM 构建被隔离在默认工作区成员之外。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cutile" ID="ID_cr000000000000000000000645" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p369" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>面向用户的张量、分区及启动 API，把可写输出区域转为工作网格，组织编译缓存和执行。存储是否有其他别名仍需运行时核实。</p>
                <p>默认直接依赖　cuda-async、cuda-core、cutile-compiler、cutile-ir、cutile-macro</p>
                <p>默认直接使用者　cutile-kernels</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-core · 组织异步复制" ID="ID_cr000000000000000000000640" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L152">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>张量 API 复用核心包的设备间、设备到主机以及主机到设备拷贝，保持流与指针语义一致。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L26</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L82</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L152</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-async · 返回设备操作" ID="ID_cr000000000000000000000641" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L143-L148">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>高层张量操作借用默认调度策略并产生 DeviceFuture，让调用者决定何时等待。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L28</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L143-L148</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cutile-compiler · 注册内建模块" ID="ID_cr000000000000000000000642" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L175-L183">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>把库中的核心接口和 Tile IR 模块加入编译器的分布式模块表，运行时能按路径恢复语法树。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L29</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L175-L183</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cutile-macro · 标记内建模块" ID="ID_cr000000000000000000000643" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_core.rs#L323">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>由 cutile 自身也调用过程宏，并通过 tile_rust_crate 指明展开所处环境，减少内外两套宏路径的差异。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L30</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L91</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_core.rs#L323</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cutile-ir · 验证依赖启动能力" ID="ID_cr000000000000000000000644" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L38-L41">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>对程序化依赖启动调用 IR 的特性检查，预热阶段也能拒绝当前设备无法满足的请求。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L31</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L93</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L38-L41</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cutile-benchmarks" ID="ID_cr000000000000000000000650" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p359" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把数据准备、算子调用、同步与计时条件放进基准。需要区分首次编译与稳态、算子与端到端时间。</p>
                <p>默认直接依赖　cuda-async、cuda-core、cutile-compiler</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="开发  cutile · 定义计时内核" ID="ID_cr000000000000000000000646" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/fmha.rs#L16-L20">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>基准目标用模块和入口宏声明内核。把应用层 API 放在开发依赖里，常规图不会直接连到 cutile。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L19</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L92</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/fmha.rs#L16-L20</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cutile-compiler · 引入编译能力" ID="ID_cr000000000000000000000647" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L58">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>普通依赖中列出编译器。当前包的 Rust 源文件未见直接命名引用，不能据此断言每个基准都调用它。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L58</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-async · 隔离调度成本" ID="ID_cr000000000000000000000648" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/execution_lock.rs#L13">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>以 DeviceOp 和 value 构造可控操作，对读同步提交与手动等待路径，估计线程本地执行锁的影响。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L59</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L83</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/execution_lock.rs#L13</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-core · 建立测量环境" ID="ID_cr000000000000000000000649" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/execution_lock.rs#L30-L32">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>在新线程上创建上下文和流，避免已有线程状态混进执行锁基准。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L60</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L82</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/execution_lock.rs#L30-L32</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cutile-compiler" ID="ID_cr000000000000000000000654" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p364" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把内核语法、实参特化和目标能力转为 Tile IR，决定哪些边界检查可以消除或移到主机。编译条件和实际启动必须对应。</p>
                <p>默认直接依赖　cuda-async、cuda-core、cutile-ir</p>
                <p>默认直接使用者　cutile、cutile-benchmarks、cutile-examples、cutile-kernels、cutile-macro</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cuda-core · 读取驱动能力" ID="ID_cr000000000000000000000651" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L78-L80">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>直接查询驱动版本，把运行环境信息纳入编译工具能力检查。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml#L26</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L82</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L78-L80</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-async · 保留启动检查" ID="ID_cr000000000000000000000652" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L62">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>编译结果携带运行时 LaunchCheck 列表。静态可证明的部分提前处理，依赖真实入参的约束延到提交前。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml#L27</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L83</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L62</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cutile-ir · 构造 Tile 模块" ID="ID_cr000000000000000000000653" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L59-L60">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>编译器持有结构化模块和可选字节码版本。可以先检查程序，再选择编码方式。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml#L28</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L93</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L59-L60</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cutile-examples" ID="ID_cr000000000000000000000662" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p365" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用可执行的小程序展示 API 组合、异步与互操作，阅读时先看输入和独立验收条件，再回溯生成器。</p>
                <p>默认直接依赖　cuda-async、cuda-bindings、cuda-core、cutile-compiler、cutile-ir</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cutile-compiler · 查询工具链能力" ID="ID_cr000000000000000000000655" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/requirements.rs#L10">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>示例在分配与启动前取得当前工具包能力，区分前提不满足和实际执行失败。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L27</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/requirements.rs#L10</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cutile-ir · 表达示例前提" ID="ID_cr000000000000000000000656" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/requirements.rs#L11-L13">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>复用 IR 的 Feature、目标能力和位置类型，示例与编译器按同一套规则解释硬件需求。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L28</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L93</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/requirements.rs#L11-L13</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-bindings · 声明底层绑定" ID="ID_cr000000000000000000000657" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L29">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>清单直接列出 cuda-bindings。包内 Rust 文件未找到直接命名引用，经 cuda-core 和 cuda-async 也能到达它。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L29</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L81</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-core · 读取设备时钟" ID="ID_cr000000000000000000000658" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L18">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>示例工具从上下文取得设备时钟，换算性能数据前先确认使用哪块设备。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L30</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L82</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L18</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cuda-async · 传播执行错误" ID="ID_cr000000000000000000000659" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/async_add.rs#L9">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>异步示例入口直接以 DeviceError 为错误类型，提交及等待失败可以沿同一条路径返回。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L31</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L83</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/async_add.rs#L9</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  cutile · 组织调参示例" ID="ID_cr000000000000000000000660" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/autotune.rs#L21-L25">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>从 cutile 使用搜索、确认和工作控制接口，具体调参示例还要求 experimental-tune。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L40</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L92</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/autotune.rs#L21-L25</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  cutile-kernels · 复用向量算子" ID="ID_cr000000000000000000000661" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/async_add.rs#L6">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>示例调用内核集合里的逐点加法，验证真实用户如何通过公开包边界取得实现。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L41</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L94</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/async_add.rs#L6</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cutile-ir" ID="ID_cr000000000000000000000663" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p366">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用纯 Rust 表达 Tile IR 与序列化字节码，使 IR 结构测试可与 GPU 执行分开。最终可执行性仍要由工具链验证。</p>
                <p>默认直接依赖　图内无</p>
                <p>默认直接使用者　cutile、cutile-compiler、cutile-examples</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="cutile-kernels" ID="ID_cr000000000000000000000667" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p367" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>复用逐元素、矩阵及模型算子。它给分区、布局与精度抽象提供真实调用方，不能用单个算子的性能替代整个模型表现。</p>
                <p>默认直接依赖　cutile、cutile-compiler</p>
                <p>默认直接使用者　图内无</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cutile · 声明内核模块" ID="ID_cr000000000000000000000664" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/argmax.rs#L9">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>内核库借公开的 module 宏把 Rust 代码注册为可供设备 JIT 读取的模块。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml#L15</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L92</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/argmax.rs#L9</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="普通  cutile-compiler · 保留旧模块路径" ID="ID_cr000000000000000000000665" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L15-L24">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>兼容路径除了 Rust 重导出，还要把替代绝对路径登记到编译器的 AST 注册表，供设备侧查找。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml#L16</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L15-L24</p>
                </body>
              </html>
            </richcontent>
          </node>
          <node TEXT="开发  cutile-ir · 固定字节码测试" ID="ID_cr000000000000000000000666" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tests/smoke.rs#L8">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>冒烟测试显式选择 BytecodeVersion，检查内核集合能否在指定目标与编码版本下编译。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml#L19</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L93</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tests/smoke.rs#L8</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
        <node TEXT="cutile-macro" ID="ID_cr000000000000000000000669" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p368" FOLDED="true">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>读取模块和入口属性，生成主机启动包装、参数与形状处理逻辑。生成代码负责把编译时决定保留的条件带到每次执行。</p>
                <p>默认直接依赖　cutile-compiler</p>
                <p>默认直接使用者　cutile</p>
              </body>
            </html>
          </richcontent>
          <node TEXT="普通  cutile-compiler · 共用内核命名" ID="ID_cr000000000000000000000668" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L94">
            <richcontent TYPE="NOTE">
              <html>
                <head />
                <body>
                  <p>宏和编译器共用 KernelNaming，使展开侧请求的入口与 JIT 生成的名字一致。</p>
                  <p>声明　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml#L25</p>
                  <p>工作区　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90</p>
                  <p>使用举例　https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L94</p>
                </body>
              </html>
            </richcontent>
          </node>
        </node>
      </node>
      <node TEXT="crates.io" ID="ID_cr000000000000000000000672" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#ws-reg" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>图中唯一单列的第三方同名来源。只纳入 oxide-artifacts 0.2.1，便于比较补丁前后。同名、同版本的包来自不同来源时，Rust 类型仍可能不相容。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="oxide-artifacts · 发布" ID="ID_cr000000000000000000000671" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#p39000">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>图中唯一单列的第三方同名来源。只纳入 oxide-artifacts 0.2.1，便于比较补丁前后。同名、同版本的包来自不同来源时，Rust 类型仍可能不相容。</p>
                <p>默认直接使用者　cargo-oxide、cuda-core、cuda-host、mir-importer、ptx-schedule</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="普通依赖图之外" ID="ID_cr000000000000000000000691" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/dependencies.md#outside">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>默认解析时这 17 对之间没有有向路径。逐一检查约定、工具、生成文件、宏展开及根补丁。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="cargo-oxide → rustc_codegen_cuda · 编译器插件" ID="ID_cr000000000000000000000674" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L114">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>cargo-oxide 准备后端动态库，并把路径写入 -Zcodegen-backend。真正装入这个 dylib 的是 rustc，CLI 自身无需链接 rustc_private。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L114</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L426</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L11-L16</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cargo-oxide → oxide-tile-provider · 新生成的包" ID="ID_cr000000000000000000000675" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L58-L74">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>打包工具替用户写出独立的 cdylib 项目，这份新清单才依赖 provider。运行库导出一个 C 回调入口给汇编器。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L58-L74</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L116-L121</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L111-L117</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="rustc_codegen_cuda → cuda-device · 识别设备标记" ID="ID_cr000000000000000000000676" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L821-L822">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>收集器在用户程序中寻找设备库的定义路径与标记。编译器本体不需要把全部内核 API 链入自己。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L821-L822</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L838-L857</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cuda-macros → cuda-host · 展开后的名字" ID="ID_cr000000000000000000000677" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L758-L761">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>宏输出带 cuda_host 前缀的代码，名字要在调用方解析。切到含开发项后，宏包为验证实际展开也引入了主机包。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L758-L761</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L24-L35</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L61-L62</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cuda-macros → cuda-core · 展开后的类型" ID="ID_cr000000000000000000000678" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L205">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>过程宏能生成 cuda_core 的配置类型路径，实际类型检查在使用方进行。开发目标需要这些类型来编译正反例。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L205</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L47-L57</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L58-L61</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="mir-importer → cute-rs · 按定义路径识别" ID="ID_cr000000000000000000000679" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L43">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>导入器匹配 CuTe 类型的完整定义路径，再检查泛型槽和取值。重命名被识别的类型仍可能影响编译器。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L43</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L314-L317</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/block_scaled/mod.rs#L141-L148</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cuda-intrinsics-gen → cuda-intrinsics · 写入生成文件" ID="ID_cr000000000000000000000680" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L16">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>指令生成器把声明写到兄弟包，声明包再 include!。生成流程可以改变这个包的内容，Cargo 编译关系仍是分开的。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L16</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs#L8-L15</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cuda-intrinsics-gen → cuda-device · 同一生成批次" ID="ID_cr000000000000000000000681" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L17">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>生成器管理设备包下的一组文件。理解指令接口时要反查生成源，单看设备包的直接依赖无法追到生成器。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L17</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/generated/async_copy.rs#L6-L13</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cuda-intrinsics-gen → mir-importer · 生成翻译规则" ID="ID_cr000000000000000000000682" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L20-L21">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>翻译器里的部分分派由指令工具生成，编译时再引用方言操作。变更指令签名要一起检查生成物。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L20-L21</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/tma.rs#L64-L69</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cuda-intrinsics-gen → mir-lower · 生成降级规则" ID="ID_cr000000000000000000000683" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L22">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>管理输出目录包括 mir-lower 的转换代码。生成时的工具依赖和编译模板的目标包是两个维度。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L22</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/generated_intrinsics/active_mask.rs#L6-L15</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cutile → oxide-tile-provider · 借 Tile 库交换" ID="ID_cr000000000000000000000684" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L902-L905">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>cuTile 在 JIT 时把选好的 Tile 库送往汇编器。若库带动态 provider，由汇编器请求实现。静态库走预制实现，不要求回调。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L902-L905</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L13-L20</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L111-L117</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cutile-compiler → oxide-tilebc · 用文件传递接口" ID="ID_cr000000000000000000000685" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L242-L252">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>编译器接收已打包的 Tile 库。字节码生成器参与上游打包，消费者通过文件获得接口和实现。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L242-L252</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L11-L20</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L11-L19</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cuda-host → rustc_codegen_cuda · 在对象中交换" ID="ID_cr000000000000000000000686" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L109-L111">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>独立后端写宿主对象，运行时解析已嵌入的设备包。跨这个边界需要约定格式和版本，双方可以在不同 Cargo 图里编译。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L109-L111</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1132-L1139</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cuda-core → oxide-artifacts · 本地 · 同名的另一来源" ID="ID_cr000000000000000000000687" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L27">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>cuda-core 直接选择注册表的 0.2.1，本地源码只在单独选包或打补丁的图里出现。若改动本地包后行为未变，先查来源。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L27</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="rustc_codegen_cuda → oxide-artifacts · 发布 · 由根清单替换" ID="ID_cr000000000000000000000688" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>独立后端作为构建根，把本来指向 crates.io 的两处关系都换到本地。可以切到 mir-importer 单独解析，观察发布版本重新出现。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L34</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="mir-importer → oxide-artifacts · 本地 · 同一调用方换根" ID="ID_cr000000000000000000000689" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>单查 mir-importer 得到注册表的 0.2.1。把它放进 rustc_codegen_cuda 的解析图，根的补丁会让它与后端共享本地版本。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21</p>
            </body>
          </html>
        </richcontent>
      </node>
      <node TEXT="cuda-artifact-finalizer → oxide-artifacts · 发布 · 清单注释与本次解析" ID="ID_cr000000000000000000000690" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>后端补丁的注释提到 finalizer。本快照下，从 cuda-artifact-finalizer 的普通依赖不能到达 oxide-artifacts。实际在后端图里指向本地副本的是后端本身和 mir-importer。</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21</p>
              <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L11-L20</p>
            </body>
          </html>
        </richcontent>
      </node>
    </node>
    <node TEXT="一份 Rust 设备代码，两种调用时机" ID="ID_cr000000000000000000000736" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>同一张显卡上的静态库、动态提供者与缓存替换实测。</p>
            <p>https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="生产两种表示" ID="ID_cr000000000000000000000698" FOLDED="true">
        <node TEXT="导出 Rust 函数" ID="ID_cr000000000000000000000694" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i0">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>#[tile_export] · 5 项</p>
                <p>Rust 函数写的是单次调用处理的值。ReLU 接收一个 f32，返回一个 f32。warp_sum 还要求完整 warp 同时参与。负责处理一个 tile 的 128 个元素，是上层把这份工作分给了多次调用。</p>
                <p>不要混淆 Rust 的 scale、Tile 公开名 scale_in_place 和链接符号 scale_in_place_impl。三者可用不同名字。</p>
                <p>relu · main.rs L46</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L46-L48</p>
                <p>scale · main.rs L56</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L56-L58</p>
                <p>warp_sum · main.rs L62</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L62-L70</p>
                <p>relu_any · main.rs L76</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L76-L78</p>
                <p>warp_sum_any · main.rs L82</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L82-L84</p>
                <p>expand_tile_export · tile_export.rs L406</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L406-L688</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="保留设备实现" ID="ID_cr000000000000000000000695" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i1">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>NVVM IR → LTOIR</p>
                <p>后端生成 2,973 字节的文本 IR，把五个设备入口的地址保存在 llvm.used。本机在生成阶段用 libNVVM 得到 3,240 字节 LTOIR。可链接的实现必须在外部调用者出现前活下来。</p>
                <p>静态版也用这整份载荷。设备代码里找到某个符号，仍不能证明 Tile 的接口已公开它。</p>
                <p>collect_tile_exports · collector.rs L1080</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1080-L1169</p>
                <p>write_tile_export_descriptions · lib.rs L1016</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1016-L1029</p>
                <p>rust_ltoir · main.rs L286</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L286-L307</p>
                <p>check_implementation_symbols · tilelib.rs L684</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L684-L753</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="写出导出描述" ID="ID_cr000000000000000000000696" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i2">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>.tileexports.json</p>
                <p>五个条目把声明名、符号、形状、访问方向、片段大小和同步政策留给后续工具。relu 的 x 按值传入，函数返回降成最后一个输出指针。inout 已是可写片段，scale 无需再添一个输出指针。</p>
                <p>CLI 对照 .ll 的定义，检查链接可见性、void 返回和参数种类。此检查无法单独验证每个线程实际写的地址。</p>
                <p>TileExportDesc::validate · lib.rs L488</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L606</p>
                <p>TileExportDesc::abi_params · lib.rs L626</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L626-L641</p>
                <p>ll_defines · tilelib.rs L549</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L549-L591</p>
                <p>check_implementation_symbols · tilelib.rs L684</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L684-L753</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="独立验证原生 ABI" ID="ID_cr000000000000000000000697" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i3">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>C++ mock · 5 / 5</p>
                <p>按同一份描述生成普通 CUDA 调用者。nvcc 生成 4,708 字节的调用端 LTOIR，再与 Rust 载荷由 nvJitLink 合成 16,570 字节的 cubin。五项各检查 128 个值。</p>
                <p>这条旁路没有运行 Tile 内核。它可以帮助区分错误来自设备 ABI，还是来自库目录和 Tile 调用者。</p>
                <p>run · main.rs L138</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L138-L199</p>
                <p>caller_source · main.rs L335</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L335-L416</p>
                <p>compile_caller · main.rs L461</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L461-L507</p>
                <p>check_export · main.rs L576</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L576-L646</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="选择打包时间" ID="ID_cr000000000000000000000702" FOLDED="true">
        <node TEXT="静态打包" ID="ID_cr000000000000000000000699" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i4">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>3 项 · 4,199 B</p>
                <p>已知 N=128 的 relu、scale_in_place 和 warp_sum 进入 259 字节接口与 556 字节目录。实现片段映射和 3,240 字节的设备代码都能提前准备。</p>
                <p>relu_any 和 warp_sum_any 要等调用处给出 N。静态方式略去它们，只有参数化项的库还会显式报错。</p>
                <p>TileLibrary::from_descriptions · tilelib.rs L420</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L420-L454</p>
                <p>export · describe.rs L64</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L64-L73</p>
                <p>fragmap · describe.rs L185</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L216</p>
                <p>create_tile_lib_command · tilelib.rs L794</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L794-L807</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="构建提供者" ID="ID_cr000000000000000000000700" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i5">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>5 项 · 666,112 B</p>
                <p>用 408 字节的接口和含 IR 与描述的 665,600 字节宿主 DLL 打包。调用处给出 N 后，回调向汇编器提交目录，再按被选择的符号批量编译。DLL 在编译器进程里运行。另用驱动直接调用评分回调，三个候选都被改写为 0 分，两个相同请求共用一份代码。</p>
                <p>本机 Cargo 成功产出 DLL，但 CLI 硬编码了 .so。本次显式交给汇编器实际的 DLL，未改上游。967 字节总目录也被写出，却没有作为该包的输入。</p>
                <p>build_provider · tilelib_provider.rs L101</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L101-L219</p>
                <p>provider_tile_lib_command · tilelib.rs L812</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L812-L825</p>
                <p>entry · ffi.rs L67</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L67-L152</p>
                <p>provide_impls · ffi.rs L202</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L202-L306</p>
                <p>filter_and_rank · ffi.rs L308</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L308-L368</p>
                <p>instantiate · ffi.rs L370</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L370-L432</p>
                <p>instantiate_calls · ffi.rs L451</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L451-L624</p>
                <p>ModuleStorage::build · module.rs L45</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L45-L120</p>
                <p>with_wrappers · codegen.rs L44</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L44-L76</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="选一个可链接的库" ID="ID_cr000000000000000000000701" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i6">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>TileLibrarySpec</p>
                <p>一份配置可包含路径、依赖文件、影响生成代码的设置。本机使用独立目录保存静态版和提供者版。对固定调用可以任取一版，对参数化调用需要后者。</p>
                <p>设置参与 JIT 身份，不能指望 setting() 自动改变提供者进程的环境。开发中替换文件要让缓存观察到变化。</p>
                <p>TileLibrarySpec::new · tile_library.rs L52</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L52-L58</p>
                <p>TileLibrarySpec::dependency · tile_library.rs L63</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L63-L66</p>
                <p>TileLibrarySpec::setting · tile_library.rs L71</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L71-L74</p>
                <p>resolve_tile_libraries · tile_library.rs L247</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308</p>
                <p>link · tile_library.rs L324</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="生成外部调用" ID="ID_cr000000000000000000000706" FOLDED="true">
        <node TEXT="声明外部调用" ID="ID_cr000000000000000000000703" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i7">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>#[cutile::foreign]</p>
                <p>cuTile Rust 内核通过 unsafe 声明约定名称、类型、形状和方向。relu 的纯输出用返回类型表达。scale_in_place 的第一个值标 inout，新结果与调用者保留的旧值可以同时使用。</p>
                <p>同名并非兼容。把 128 项的 relu 声明成 64 项，rustc 可接受，两端合到一起时汇编器拒绝第 0 个操作数。</p>
                <p>ForeignFnDecl::from_item_fn · foreign_decl.rs L139</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L139-L198</p>
                <p>ForeignFnDecl::implicit_out_results · foreign_decl.rs L208</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L208-L210</p>
                <p>ForeignFnDecl::check_written_results · foreign_decl.rs L225</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L225-L254</p>
                <p>rustc_stub · foreign_decl.rs L260</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L260-L278</p>
                <p>inout_calls_leave_the_callers_tile_unchanged · static_tilelib.rs L1113</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L1113-L1146</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="还原结果和顺序" ID="ID_cr000000000000000000000704" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i8">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>preview$call · token</p>
                <p>调用者补足缺省的纯输出槽，为实际操作数选择类型和常量。令牌承接先前的读写依赖，并把未知外部副作用传到后续操作。Rust 侧拿到新值后，可同时保存初值、ReLU 和缩放结果。</p>
                <p>令牌约束执行顺序。外部设备代码能否履行访问和同步约定，还需要结合声明、实现和实测来判断。</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::compile_foreign_call · compile_foreign.rs L384</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L384-L551</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::foreign_call_token · compile_foreign.rs L558</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L558-L579</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::join_ffi_token_into_views · compile_foreign.rs L670</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L670-L695</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::publish_ffi_token · compile_foreign.rs L700</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L700-L711</p>
                <p>zero_tile · compile_foreign.rs L778</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L778-L798</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="选择调用实例" ID="ID_cr000000000000000000000705" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i9">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>128 · 256 · 64</p>
                <p>额外的 Rust 消费端在同一内核里调用两种 relu_any 和一种 warp_sum_any。每个张量的总长度不同，分区后都是 9 块。实际调用时同时选择形状和外部常量。</p>
                <p>固定实验串联三步。参数化实验则为三种尺寸准备独立输入输出。两种实验不能仅凭回读元素数比较性能。</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::foreign_call_generic_vars · compile_foreign.rs L49</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L49-L87</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::foreign_tile_type · compile_foreign.rs L135</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L135-L179</p>
                <p>CUDATileFunctionCompiler&lt;'m&gt;::foreign_const_arg · compile_foreign.rs L341</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L341-L380</p>
                <p>relu_any · main.rs L76</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L76-L78</p>
                <p>warp_sum_any · main.rs L82</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L82-L84</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="验证实际设备代码" ID="ID_cr000000000000000000000709" FOLDED="true">
        <node TEXT="按需链接" ID="ID_cr000000000000000000000707" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i10">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>tileiras · 13.5</p>
                <p>有外部调用才把配置的库交给汇编器。提供者版根据调用点生成候选目录，随后实例化所选符号。相同的固定内核，两个库各有自己的持久化缓存键，最终得到的两份设备二进制逐字节相同。</p>
                <p>这次相同只说明这两个实现对这份输入产生同一结果。编译前仍须按不同输入建键，不能预先假设提供者的行为永远不变。</p>
                <p>link · tile_library.rs L324</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347</p>
                <p>filter_and_rank · ffi.rs L308</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L308-L368</p>
                <p>instantiate · ffi.rs L370</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L370-L432</p>
                <p>instantiate_calls · ffi.rs L451</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L451-L624</p>
                <p>encode_entry · jit_cache.rs L824</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L824-L850</p>
                <p>decode_entry · jit_cache.rs L856</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L856-L894</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="读回每个位置" ID="ID_cr000000000000000000000708" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#i11">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>RTX 5070 Laptop · sm_120</p>
                <p>两种固定路径各比较 9,216 项，参数化路径比较 8,064 项。一组共 26,496 个 f32 按位核对。两个入口的 SASS 各有五条 SHFL.BFLY，匹配五轮异或交换。</p>
                <p>完整 cubin 里各有 15 条这类指令，其他设备函数也保留了副本。要先按函数边界定位，不能把全文计数直接当作一次求和的执行次数。</p>
                <p>warp_sum · main.rs L62</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L62-L70</p>
                <p>host_model · main.rs L527</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L527-L572</p>
                <p>check_export · main.rs L576</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L576-L646</p>
                <p>compile_for_launch_site · tile_kernel.rs L1132</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="重放 10 次换库" ID="ID_cr000000000000000000000720" FOLDED="true">
        <node TEXT="1  初次安装正半轴" ID="ID_cr000000000000000000000710" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap0">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>首次放入 A 时刻的旧文件。GPU 保留正数，独立求得的完整键记为 P。后续实验的进程内缓存不会主动清空。</p>
                <p>本机差异 0 / 128</p>
                <p>FileStamp::of · tile_library.rs L153</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L153-L170</p>
                <p>FileStamp::settled · tile_library.rs L174</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184</p>
                <p>_specialization_from_context · tile_kernel.rs L383</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="2  正常切换负半轴" ID="ID_cr000000000000000000000711" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap1">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>文件仍为 4,199 字节。修改时间变为 B，启动点察觉变化，进程内首次得到键 N 并安装负半轴实现。</p>
                <p>本机差异 0 / 128</p>
                <p>TileLibrarySnapshot::unchanged · tile_library.rs L440</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L440-L442</p>
                <p>LaunchSite::get · tile_kernel.rs L521</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546</p>
                <p>compile_for_launch_site · tile_kernel.rs L1132</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="3  切回已安装实现" ID="ID_cr000000000000000000000712" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap2">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>时刻变为 C，内容切回正半轴。重新取键后可从进程缓存拿回 P。这次不需要再运行 tileiras。</p>
                <p>本机差异 0 / 128</p>
                <p>_specialization_from_context · tile_kernel.rs L383</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433</p>
                <p>LaunchSite::get · tile_kernel.rs L521</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546</p>
                <p>compile_for_launch_site · tile_kernel.rs L1132</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="4  等长替换且保留旧时间" ID="ID_cr000000000000000000000713" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap3">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>磁盘已经是负半轴版本，长度和修改时间仍与上一行相同。启动点直接沿用正半轴实现。显式再求键也得到 P。</p>
                <p>本机差异 127 / 128</p>
                <p>FileStamp::of · tile_library.rs L153</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L153-L170</p>
                <p>hash_file · tile_library.rs L198</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235</p>
                <p>LaunchSite::get · tile_kernel.rs L521</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="5  仅推进默认库世代" ID="ID_cr000000000000000000000714" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap4">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把默认列表从空重新设置为空，世代改变，启动点必须重查。旧文件符合至少两秒的稳定条件，路径与戳命中摘要表，依然得到 P。</p>
                <p>本机差异 127 / 128</p>
                <p>set_default_tile_libraries · tile_library.rs L87</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L87-L91</p>
                <p>default_tile_libraries_generation · tile_library.rs L111</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L111-L113</p>
                <p>FileStamp::settled · tile_library.rs L174</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184</p>
                <p>hash_file · tile_library.rs L198</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="6  只更改旧时间" ID="ID_cr000000000000000000000715" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap5">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>内容仍为负半轴。写入时间 D 后，两个快照都观察到变化。取回已装入的 N，不需要重编就能恢复正确输出。</p>
                <p>本机差异 0 / 128</p>
                <p>hash_file · tile_library.rs L198</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235</p>
                <p>TileLibrarySnapshot::unchanged · tile_library.rs L440</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L440-L442</p>
                <p>compile_for_launch_site · tile_kernel.rs L1132</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="7  另起一组新时间" ID="ID_cr000000000000000000000716" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap6">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>写入正半轴版本，使用此刻的时间 E。文件尚未稳定，不把新摘要追加进复用表。对照组读取的是已有的正半轴内核。</p>
                <p>本机差异 0 / 128</p>
                <p>FileStamp::settled · tile_library.rs L174</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184</p>
                <p>hash_file · tile_library.rs L198</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235</p>
                <p>LaunchSite::get · tile_kernel.rs L521</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="8  等长替换且保留新时间" ID="ID_cr000000000000000000000717" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap7">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>磁盘已经是负半轴版本，保留时间 E。热启动点执行了 P，单独查询 L1 键却是 N。说明最近一次启动的快速判断比重新取完整键更早。</p>
                <p>本机差异 127 / 128</p>
                <p>FileStamp::of · tile_library.rs L153</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L153-L170</p>
                <p>TileLibraryStamps::unchanged · tile_library.rs L376</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L376-L380</p>
                <p>TileLibrarySnapshot::unchanged · tile_library.rs L440</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L440-L442</p>
                <p>LaunchSite::get · tile_kernel.rs L521</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="9  再推进一次世代" ID="ID_cr000000000000000000000718" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap8">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>保留新时间并迫使启动点重新解析。此组在两秒内完成，重新读文件后得到 N，GPU 也恢复执行负半轴实现。</p>
                <p>本机差异 0 / 128</p>
                <p>set_default_tile_libraries · tile_library.rs L87</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L87-L91</p>
                <p>FileStamp::settled · tile_library.rs L174</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184</p>
                <p>hash_file · tile_library.rs L198</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235</p>
                <p>_specialization_from_context · tile_kernel.rs L383</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="10  正常收尾" ID="ID_cr000000000000000000000719" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#swap9">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>改用时间 F，负半轴数据不变，再次得到 N。正式部署可以把两个构建放在不同且不再修改的路径，避免让同一路径承担两种身份。</p>
                <p>本机差异 0 / 128</p>
                <p>resolve_tile_libraries · tile_library.rs L247</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308</p>
                <p>tile_libraries_digest · tile_library.rs L351</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L351-L366</p>
                <p>LaunchSite::get · tile_kernel.rs L521</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="对照 14 组合约" ID="ID_cr000000000000000000000735" FOLDED="true">
        <node TEXT="不提供库" ID="ID_cr000000000000000000000721" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>link 列出 relu</p>
                <p>累计安装 0 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="给出不存在的库" ID="ID_cr000000000000000000000722" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>解析必要的文件时失败</p>
                <p>累计安装 0 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="添加库后重设整份选项" ID="ID_cr000000000000000000000723" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>原库被移除</p>
                <p>累计安装 0 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="两份配置同键异值" ID="ID_cr000000000000000000000724" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>归并时报冲突</p>
                <p>累计安装 0 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="缺声明的依赖文件" ID="ID_cr000000000000000000000725" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>错误指向依赖项</p>
                <p>累计安装 0 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="64 项调用 128 项声明" ID="ID_cr000000000000000000000726" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>汇编器检查操作数 0</p>
                <p>累计安装 0 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="向静态库请求 relu_any" ID="ID_cr000000000000000000000727" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>汇编阶段失败，工具只报通用错误</p>
                <p>累计安装 0 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="无外部调用但给出缺失库" ID="ID_cr000000000000000000000728" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>无需链接</p>
                <p>累计安装 1 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="正常固定调用" ID="ID_cr000000000000000000000729" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>首次安装 fixed</p>
                <p>累计安装 2 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="同库配置两次" ID="ID_cr000000000000000000000730" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>去重复用</p>
                <p>累计安装 2 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="路径夹带点目录" ID="ID_cr000000000000000000000731" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>归一后复用</p>
                <p>累计安装 2 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="附加 mode=1" ID="ID_cr000000000000000000000732" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>新键，不把设置传给汇编器</p>
                <p>累计安装 3 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="改成 mode=2" ID="ID_cr000000000000000000000733" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>再次得到新键</p>
                <p>累计安装 4 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="向 provider 请求 relu_any" ID="ID_cr000000000000000000000734" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-lab.md#probes">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>参数化成功</p>
                <p>累计安装 5 项。</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="第 37 项从哪条 lane 取数？" ID="ID_cr000000000000000000000772" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>位置 37 在第 0 组的 lane 9，窗口内槽号为 1。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="先把窗口分完" ID="ID_cr000000000000000000000742" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w0" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>N 是一块 Tile 里的元素数，F 是每位参与者负责的连续元素数。一次逻辑调用有 P 位参与者，普通模式 P=1，warp 模式 P=32。N=256、F=4 时，分别需要 64 次和 2 次逻辑调用。</p>
              <p>Rust 签名有信息传给了宏，也有信息留到布局阶段。N=66、F=4、无同步的导出能展开，却不能无余数地分配。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="N ÷ (P × F)" ID="ID_cr000000000000000000000738" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w0">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>N 是一块 Tile 里的元素数，F 是每位参与者负责的连续元素数。一次逻辑调用有 P 位参与者，普通模式 P=1，warp 模式 P=32。N=256、F=4 时，分别需要 64 次和 2 次逻辑调用。</p>
                <p>Rust 签名有信息传给了宏，也有信息留到布局阶段。N=66、F=4、无同步的导出能展开，却不能无余数地分配。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="expand_tile_export · tile_export.rs L406" ID="ID_cr000000000000000000000739" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L406-L688" />
        <node TEXT="TileExportDesc::validate · lib.rs L488" ID="ID_cr000000000000000000000740" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L606" />
        <node TEXT="fragmap · describe.rs L185" ID="ID_cr000000000000000000000741" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L216" />
      </node>
      <node TEXT="拆开位置 37" ID="ID_cr000000000000000000000747" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w1" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>在 256 项里划出两组，每组 32 条 lane，每条 4 项。把目标 i 依次按 128 和 4 拆开就得到三个坐标。换回下标时，三个坐标分别乘以 128、4、1 再相加。</p>
              <p>逻辑组与实际占用的物理 warp 数是不同问题。这里按核函数承诺的参与关系解释结果，无法仅凭映射推断调度时刻。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="组 0 · lane 9 · 槽 1" ID="ID_cr000000000000000000000743" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w1">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>在 256 项里划出两组，每组 32 条 lane，每条 4 项。把目标 i 依次按 128 和 4 拆开就得到三个坐标。换回下标时，三个坐标分别乘以 128、4、1 再相加。</p>
                <p>逻辑组与实际占用的物理 warp 数是不同问题。这里按核函数承诺的参与关系解释结果，无法仅凭映射推断调度时刻。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Layout::warp_footprints · model.rs L528" ID="ID_cr000000000000000000000744" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L528-L538" />
        <node TEXT="build · describe.rs L99" ID="ID_cr000000000000000000000745" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L99-L173" />
        <node TEXT="verify_fragment · verify.rs L311" ID="ID_cr000000000000000000000746" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L311-L396" />
      </node>
      <node TEXT="找到输入来自哪条 lane" ID="ID_cr000000000000000000000752" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w2" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>固定输出的槽号 k。peer4 为四个槽各选不同的异或距离 1、2、4、16。槽 1 用 2，所以 lane 9 从 9 XOR 2 = 11 取回同一槽的输入，即第 45 项。若先将每个窗口反转，槽 1 取自原槽 2，来源变成第 46 项。</p>
              <p>第一轮令输入等于下标，第二个加数为 0，所以输出就是来源下标。第二轮更换数据并加偏置，验证结果并非以编号代替了实际值。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="37 ← 45 或 46" ID="ID_cr000000000000000000000748" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w2">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>固定输出的槽号 k。peer4 为四个槽各选不同的异或距离 1、2、4、16。槽 1 用 2，所以 lane 9 从 9 XOR 2 = 11 取回同一槽的输入，即第 45 项。若先将每个窗口反转，槽 1 取自原槽 2，来源变成第 46 项。</p>
                <p>第一轮令输入等于下标，第二个加数为 0，所以输出就是来源下标。第二轮更换数据并加偏置，验证结果并非以编号代替了实际值。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="shuffle_xor_f32_sync · warp.rs L395" ID="ID_cr000000000000000000000749" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/warp.rs#L395-L398" />
        <node TEXT="Layout::warp_footprints · model.rs L528" ID="ID_cr000000000000000000000750" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L528-L538" />
        <node TEXT="TileExportDesc::abi_params · lib.rs L626" ID="ID_cr000000000000000000000751" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L626-L641" />
      </node>
      <node TEXT="检查实际地址" ID="ID_cr000000000000000000000757" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w3" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>将 lane 步幅改为 0，第二轴仍有 32 个坐标。每条 lane 都映到同样的四个格子。两个组共枚举 256 次，却只触达 8 个位置。</p>
              <p>当前 verify_fragment 验证形状乘积和参与者数量。此处在 CPU 上人为更改布局，未向 GPU 提交错误映射，不能据此推断汇编器会接受它。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="数量相同，地址未必不同" ID="ID_cr000000000000000000000753" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w3">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>将 lane 步幅改为 0，第二轴仍有 32 个坐标。每条 lane 都映到同样的四个格子。两个组共枚举 256 次，却只触达 8 个位置。</p>
                <p>当前 verify_fragment 验证形状乘积和参与者数量。此处在 CPU 上人为更改布局，未向 GPU 提交错误映射，不能据此推断汇编器会接受它。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Library::verify · verify.rs L51" ID="ID_cr000000000000000000000754" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L51-L89" />
        <node TEXT="verify_parameters · verify.rs L230" ID="ID_cr000000000000000000000755" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L230-L305" />
        <node TEXT="verify_fragment · verify.rs L311" ID="ID_cr000000000000000000000756" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L311-L396" />
      </node>
      <node TEXT="从文件找到布局" ID="ID_cr000000000000000000000765" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w4" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>跟踪一份实际的 569 字节实现描述。函数表把 peer4_impl 指向类型 6，它有两个类型 5 的片段，结果数为 0。展开类型 5 才能看到每次参与处理四项以及跨线程排列。</p>
              <p>访问方式另存在参数字典，两项可以共用类型却分别为 inout、in。声明表中的一个逻辑结果在实现里由第一个指针带回。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="字段 → 类型 → 步幅" ID="ID_cr000000000000000000000758" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w4">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>跟踪一份实际的 569 字节实现描述。函数表把 peer4_impl 指向类型 6，它有两个类型 5 的片段，结果数为 0。展开类型 5 才能看到每次参与处理四项以及跨线程排列。</p>
                <p>访问方式另存在参数字典，两项可以共用类型却分别为 inout、in。声明表中的一个逻辑结果在实现里由第一个指针带回。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="Writer::varint · encoding.rs L60" ID="ID_cr000000000000000000000759" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L60-L72" />
        <node TEXT="write_type · writer.rs L293" ID="ID_cr000000000000000000000760" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L293-L360" />
        <node TEXT="declaration_signature · writer.rs L362" ID="ID_cr000000000000000000000761" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L362-L370" />
        <node TEXT="implementation_signature · writer.rs L372" ID="ID_cr000000000000000000000762" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L372-L380" />
        <node TEXT="write_implementation · writer.rs L399" ID="ID_cr000000000000000000000763" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L399-L455" />
        <node TEXT="write_module · writer.rs L506" ID="ID_cr000000000000000000000764" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L506-L530" />
      </node>
      <node TEXT="类型名与实际位型" ID="ID_cr000000000000000000000771" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w5" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>宏的提示列出 11 个元素名，底层查询表有 12 个。本机把 cuda_device 的 Bf16 命名为小写 bf16。设备端按 i16 接收，Tile 库声明仍是 bf16。让所有可能的 16 位输入经过一次恒等函数，GPU 读回无差异。</p>
              <p>有些输入代表 NaN、负零或非正规值，用浮点等号无法检查所有位。这里比较原始位。没有做浮点运算，也不能据此假定任意同名别名都能安全传递。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="65,536 / 65,536" ID="ID_cr000000000000000000000766" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-lab.md#w5">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>宏的提示列出 11 个元素名，底层查询表有 12 个。本机把 cuda_device 的 Bf16 命名为小写 bf16。设备端按 i16 接收，Tile 库声明仍是 bf16。让所有可能的 16 位输入经过一次恒等函数，GPU 读回无差异。</p>
                <p>有些输入代表 NaN、负零或非正规值，用浮点等号无法检查所有位。这里比较原始位。没有做浮点运算，也不能据此假定任意同名别名都能安全传递。</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="scalar_elem · tile_export.rs L238" ID="ID_cr000000000000000000000767" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L238-L261" />
        <node TEXT="TileElem::from_rust_name · lib.rs L128" ID="ID_cr000000000000000000000768" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L128-L130" />
        <node TEXT="build · describe.rs L99" ID="ID_cr000000000000000000000769" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L99-L173" />
        <node TEXT="scalar_type · describe.rs L220" ID="ID_cr000000000000000000000770" LINK="https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L220-L231" />
      </node>
    </node>
    <node TEXT="编译追踪" ID="ID_traceoverview" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/compiler.md" FOLDED="true">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>先选一个问题，打开备注对照条件。沿子节点查对应的源码和笔记。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="01  谁决定设备端走哪条分支" ID="ID_trace01" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/compiler.md#step-01" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先按目标缩小候选边，再核对每个实例的控制流。保留所有块号，只填充可达块。</p>
              <p>整数归约走哪一边（推演）</p>
              <p>sm_75 → 保留慢路。显式下限 75，选择假分支。例子以异或洗牌逐级合并，距离依次为 16、8、4、2、1。</p>
              <p>sm_80 → 保留快路。显式下限 80，选中真分支。后继只剩一个时直接跳转，不再用临时布尔值判一次。</p>
              <p>被改写 → 保留原边。若下一块对同一局部变量再次赋值，导入器不做这次缩减。仍有多条边时按原判别式翻译。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="收下实例  ·  pipeline.rs" ID="ID_trace01f1172" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1172-pipeline.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>run_pipeline 在取函数体之外，还接收收集器为这个具体实例留下的边表。整批函数共用一个模块，导入每个函数后先验证，再统一交给代码生成器。</p>
                <p>cuda-oxide/crates/mir-importer/src/pipeline.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L67-L105</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对身份  ·  translator/facts.rs" ID="ID_trace01f1199" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1199-facts.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>只有本轮确实会生成定义的实例，才可作为某些无返回调用的直接目标。同名泛型函数的其他特化不能替它作证。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/facts.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L63-L94</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="筛选可达块  ·  translator/body.rs" ID="ID_trace01f1175" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1175-body.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>收集器提供这个实例允许走的边。导入器还能缩小特定目标分支，并排除仅在栈展开时进入的清理块。原块号保留，内容按逆后序生成。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/body.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L522-L587</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="填充基本块  ·  translator/block.rs" ID="ID_trace01f1174" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1174-block.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>可达的 panic 块仍要让 GPU 停下。模式匹配成功时，翻译器跳过消息构造，生成带标记的陷阱和终结指令。普通无返回调用还要另查函数身份。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/block.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/block.rs#L1-L22</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="生成跳转或陷阱  ·  terminator/mod.rs" ID="ID_trace01f1320" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1320-mod.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>不能。已发射的发散函数在停止前仍可能写内存。还要区分确定不会进入的块、会在运行时触发的 panic、没有正常返回的普通调用。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/terminator/mod.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/mod.rs#L161-L175</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="02  切片拆成两个参数，谁能带上引用保证" ID="ID_trace02" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/compiler.md#step-02" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先按 Rust 源参数证明引用属性。切片拆开后，只有数据指针能继承这些保证，长度只是整数。</p>
              <p>同样用指针传递，能告诉 LLVM 什么（测试）</p>
              <p>共享标量 → 4 字节。&amp;f32 有非空、4 字节对齐、noalias 和 4 字节可解引用保证。共享引用也可能带有 noalias。</p>
              <p>共享切片 → 长度可为零。&amp;[f32] 的数据指针非空、按 4 字节对齐，带 noalias。长度未知，不能据此读第一个元素。</p>
              <p>内部可变 → 只保证非空与对齐。&amp;UnsafeCell&lt;f32&gt; 在这组用例中不带 noalias，也没有可解引用字节数保证。</p>
              <p>关闭优化 → 保留较少属性。同一组用例在优化级别 0 有 12 个引用仍保留对齐信息，均未给出 noalias 或正的可解引用字节数。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="对齐源参数  ·  translator/body.rs" ID="ID_trace02f1175" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1175-body.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>只在 Rust ABI 的内核上查这组事实。外部 ABI 即使写了引用类型，也不会经这个入口获得相同保证。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/body.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L2449-L2468</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查证引用  ·  translator/facts.rs" ID="ID_trace02f1199" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1199-facts.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>类型说明这个参数是引用。对齐看布局，别名和可解引用字节数另查 ABI。把指针一律标成只读会影响易失读取。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/facts.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L486-L545</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分开记录  ·  attributes.rs" ID="ID_trace02f945" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-mir/945-attributes.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>属性存在即表示非空。其余三项可以独立表达，避免后续代码把未知长度当成至少有一个元素。</p>
                <p>cuda-oxide/crates/dialect-mir/src/attributes.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/attributes.rs#L79-L105</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="校验标记  ·  ops/function.rs" ID="ID_trace02f958" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-mir/958-function.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>属性键按源参数编号。验证器会再次核对函数、编号、类型和对齐，防止改写后的 IR 继续携带失效保证。</p>
                <p>cuda-oxide/crates/dialect-mir/src/ops/function.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/function.rs#L125-L154</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="拆分参数  ·  types/func_abi.rs" ID="ID_trace02f1430" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1430-func_abi.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>零大小值可以不占槽，普通切片占两个槽。传递引用属性时必须重用实际布局，把标记移到对应区间的第一个指针上。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/func_abi.rs#L471-L524</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="写出属性  ·  export/function.rs" ID="ID_trace02f1144" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/llvm-export/1144-function.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>导出时只消费已验证的属性。与网格常量共用同一个物理参数时，对齐统一交给网格常量的输出逻辑。</p>
                <p>cuda-oxide/crates/llvm-export/src/export/function.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/function.rs#L138-L158</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="03  局部变量何时可以直接传值" ID="ID_trace03" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/compiler.md#step-03" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先证明读写可以用值替代，再决定合流时如何传值。仍需要地址的局部变量还可以另行调整分配位置。</p>
              <p>局部数组的一次读取能省掉吗（测试）</p>
              <p>只有读取 → 从值中取元素。初始化后只有可识别的投影与普通读取，改用字段和元素提取。即使数组很大，索引候选很少时仍有机会。</p>
              <p>再写一次 → 保留读取。再写入整个结构或经派生指针写入，都会让初始值失去代表性。整个候选槽退出这项重写。</p>
              <p>易失读 → 保留访问。即使算得出值，volatile 也要求执行这次访问。用一个已知值替换会删掉必须保留的行为。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="选择优化时机  ·  prep.rs" ID="ID_trace03f821" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/821-prep.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把内存槽提升为单赋值形式（SSA）后，读操作可以直接使用沿当前路径传来的值。高层 CuTe 模块多做一轮，处理第一轮才显露出来的内层槽。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L79-L122</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="证明只读  ·  scalarize_borrowed_aggregate_reads.rs" ID="ID_trace03f1474" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-transforms/1474-scalarize_borrowed_aggregate_reads.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>想直接读取入口参数，必须保证这次读取仍应看见初值。证明要覆盖派生地址的全部用途。声明一个不可变指针无法代替这项检查。</p>
                <p>cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L129-L169</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="替换直接读写  ·  ops/memory.rs" ID="ID_trace03f959" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-mir/959-memory.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把值写到某个槽，可以更新这个槽当前代表的值。将槽的地址存到别处，则让其他操作有机会间接访问它。</p>
                <p>cuda-oxide/crates/dialect-mir/src/ops/memory.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L309-L346</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="拆开合流值  ·  scalarize_block_args.rs" ID="ID_trace03f1444" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1444-scalarize_block_args.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>合流处的结构体已经成了块参数，依赖栈槽的优化难再拆它。拆成标量后，同一前驱送来的重复边必须给出同一个 SSA 值。</p>
                <p>cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/scalarize_block_args.rs#L59-L64</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="安放剩余槽  ·  entry_allocas.rs" ID="ID_trace03f1439" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1439-entry_allocas.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>分配提到入口后，初始化仍留在原来的分支。循环中复用一块存储会改变逐次分配的地址身份，必须先证明这一差异不可观察。</p>
                <p>cuda-oxide/crates/mir-lower/src/entry_allocas.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/entry_allocas.rs#L1-L17</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="04  同样挪动两个元素，为什么 LLVM 标记会不同" ID="ID_trace04" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/compiler.md#step-04" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>元素类型决定一步有多大，源操作决定能否声称计算始终在界内。这两项信息要分别保留到 LLVM。</p>
              <p>给一个 i32 指针加 2，在哪看出差异（推演）</p>
              <p>普通偏移 → 相差 8 字节。以 i32 为单位计算。MIR 没有显式标记时默认允许发出 inbounds。这个标记将前提交给优化器，不产生运行时边界检查。</p>
              <p>允许回绕 → 步长仍为 4。arith_offset 明确关闭 inbounds。步长保持不变，GEP 的无回绕标记为空。允许算出一个地址并不保证能在该处读取。</p>
              <p>共享内存 → 另按字节计。动态共享内存用例直接检查导出文本里是普通的 getelementptr i8。这里的偏移单位就是字节。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="普通偏移  ·  rvalue/expr.rs" ID="ID_trace04f1210" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1210-expr.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>导入器保留基址和元素个数，结果沿用左侧指针类型。后面构造 GEP 时，元素类型才决定缩放比例。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/rvalue/expr.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/expr.rs#L87-L97</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="回绕偏移  ·  intrinsics/memory.rs" ID="ID_trace04f1315" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1315-memory.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>arith_offset 和普通偏移最终使用同一种 MIR 操作。两者的分界在创建操作时显式写入的布尔属性。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/memory.rs#L300-L350</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="限制类型变化  ·  types.rs" ID="ID_trace04f964" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-mir/964-types.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>*mut T 与 &amp;mut T 都能表示可变地址。保留来源种类可以区分它们，给 LLVM 增加别名保证仍需要独立证据。</p>
                <p>cuda-oxide/crates/dialect-mir/src/types.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/types.rs#L190-L219</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对偏移  ·  ops/memory.rs" ID="ID_trace04f959" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-mir/959-memory.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>MirPtrOffsetOp 对缺省标记返回真。合法的类型组合与允许的地址运算是两道独立检查。</p>
                <p>cuda-oxide/crates/dialect-mir/src/ops/memory.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/memory.rs#L918-L951</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="确定步长  ·  memory/access.rs" ID="ID_trace04f1409" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1409-access.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>只改变种类的转换可能直接转发原值，使操作数的历史类型断开。此时结果还保留 MIR 指针类型，正好能用来计算步长。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/access.rs#L264-L299</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对 LLVM  ·  export/ops.rs" ID="ID_trace04f1151" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/llvm-export/1151-ops.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>读 GEP 时看源元素类型、地址空间和运算标记。旧格式额外出现的指针转换只负责表示形式。</p>
                <p>cuda-oxide/crates/llvm-export/src/export/ops.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/ops.rs#L1155-L1200</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="05  同一个 sin 调用为什么有时交付 PTX，有时交付 NVVM IR" ID="ID_trace05" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/compiler.md#step-05" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先问谁负责解析外部符号，再选内建函数的调用约定。PTX 和 NVVM IR 都会经过 LLVM 表示，交给下一层的产物不同。</p>
              <p>能在本次编译中解决数学库调用吗（推演）</p>
              <p>工具齐全 → PTX。既有 libdevice 位码，也有与 llc 匹配的 llvm-link。在 LLVM 层按需链接，再走 NVPTX 后端。</p>
              <p>不能预链接 → NVVM IR。仍需数学库，调用方又能做后续链接。提前选择 libNVVM 的调用约定，返回 IR，由下游完成设备构建。</p>
              <p>只收 PTX → 缺工具就报错。若同样缺链接条件，无法把外部符号留给调用方。即便工具退出成功，最后也要检查 PTX 中残留的数学库声明。</p>
              <p>只有舍入 → 默认仍走 PTX。只用这组舍入占位调用、未强制 NVVM 时可以直接用 LLVM 内建操作。显式选择 NVVM IR 才改变这组调用对数学库的依赖。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="决定产物  ·  pipeline.rs" ID="ID_trace05f820" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/820-pipeline.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同一内建函数在 llc 和 libNVVM 下可能要用不同签名。先基于有类型的 MIR 做选择，降级后再用实际出现的数学库符号检查预测。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L494-L554</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="选目标方言  ·  export.rs" ID="ID_trace05f728" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/728-export.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>显式目标必须能承载模块。自动选择才会参考本机 GPU，提示不兼容就退到满足功能要求的架构。因此编译成功仍有可能无法在本机运行。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/export.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L114-L158</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="适配 NVVM  ·  legalize.rs" ID="ID_trace05f1489" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/nvvm-transforms/1489-legalize.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>公共入口先统一特殊地址空间的指针返回，再按方言分流。旧方言需要更多替换，现代方言仍有位操作宽度限制。</p>
                <p>cuda-oxide/crates/nvvm-transforms/src/legalize.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L50-L87</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="导出 LLVM  ·  export/module.rs" ID="ID_trace05f1149" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/llvm-export/1149-module.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>写文本前先登记模块符号、调试作用域与外部声明。交付内容还包括公共符号清单，供后面的工具决定应保留哪些定义。</p>
                <p>cuda-oxide/crates/llvm-export/src/export/module.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/module.rs#L570-L612</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="链接并复核  ·  ptx.rs" ID="ID_trace05f822" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/822-ptx.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>最早的 IR 留下源操作的需求，链接与优化又可能引入新操作。保留两次扫描的并集，才能检查交给 llc 的最终输入。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L21-L94</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="06  跨包调用一个泛型内核，主机怎样找到正确的入口" ID="ID_trace06" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/compiler.md#step-06" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>主机和后端分别从同一个具体函数项算入口名。收集顺序、去重和运行时查找各有各的依据。</p>
              <p>设备模块里只有 scale 的另一种特化，会怎样（推演）</p>
              <p>同名异号 → 报告两个名字。找到相同基本名与不同合法后缀，诊断会提示主机和设备的类型标识不一致。若模块只装了另一种特化，名字比较本身无法排除漏打包。</p>
              <p>只有助手 → 保留原错误。即使 .func 也有同名的类型后缀，登记时只收集 .entry，不会把辅助函数当成另一个可启动入口。</p>
              <p>后缀不合格 → 保留原错误。只接受非空基本名和严格的 32 位小写十六进制后缀。名字偶然含有 _TID_ 不足以触发诊断。</p>
              <p>不能登记 → 保留原错误。驱动已装载而解析器读不懂，或者模块没有经合并入口登记，均无名称证据可用。登记失败不影响已完成的装载。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="判定特化  ·  kernel/mod.rs" ID="ID_trace06f491" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/491-mod.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>类型参数和常量参数会参与生成代码。仅有生命周期时无需为每个借用时长生成不同的入口。</p>
                <p>cuda-oxide/crates/cuda-macros/src/kernel/mod.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/mod.rs#L239-L271</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="保留函数项  ·  kernel/codegen.rs" ID="ID_trace06f490" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/490-codegen.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>生成代码要同时让编译器收集这个实例、让主机算出设备入口名。取地址负责前一件事，具体函数项的类型负责后一件事。</p>
                <p>cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/codegen.rs#L75-L105</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="收集设备实例  ·  collector.rs" ID="ID_trace06f2576" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/rustc_codegen_cuda/2576-collector.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>导出名需与主机一致。去重须区分不同实例。访问顺序还要尽量不受 rustc 代码生成单元和元数据变化影响。代码分别使用导出名、修饰符号和结构排序键。</p>
                <p>cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L152-L223</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对合并要求  ·  materialize.rs" ID="ID_trace06f2580" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/rustc_codegen_cuda/2580-materialize.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>严格预生成只能处理当前产物能独立完成的情况。实例还分散在多个 PTX 包时，单独固定其中一份会遗漏运行时才合并的入口。</p>
                <p>cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L123-L172</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="诊断入口缺失  ·  entry_registry.rs" ID="ID_trace06f355" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-host/355-entry_registry.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>它是有用的线索，仍需核对实际打包的实例。登记表只认识模块和入口名，没有保存每个名字对应的 Rust 实参，无法证明两个名字理应指向同一实例。</p>
                <p>cuda-oxide/crates/cuda-host/src/entry_registry.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs#L82-L124</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="07  模块已经装载，切片还要做什么才能交给内核" ID="ID_trace07" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/compiler.md#step-07" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>装载解决从哪份设备包找函数。启动还要按签名准备每个物理参数，尤其是空切片的地址和零大小值的位置。</p>
              <p>空切片和空闭包各占几个参数位置（推演）</p>
              <p>空闭包 → 不占位置。闭包没有需要传递的字节，主机和设备都跳过这个值。后面切片的数据指针排在第一位。</p>
              <p>空切片 → 仍占两位。第一个参数保存按 u32 对齐的非空占位地址，第二个保存 0 个元素。全包最后仍有第三个参数放标量。占位地址不能用来取元素。</p>
              <p>零大小元素 → 仍占两位。把切片换成 8 个零大小元素。字节数仍为零，指针使用占位值，但长度仍为 8。元素数与分配字节数不能混用。</p>
              <p>动态行宽 → 切片部分占三位。换成携带运行时行宽的设备视图，指针和元素数之后还要写入 u32 行宽，最后的标量顺延到第四位。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="选择设备包  ·  cuda_module/mod.rs" ID="ID_trace07f487" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/487-mod.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>要看最终生效的内核。后端读到的合并标记与运行时选加载器的条件一致，避免一侧只产出单包，另一侧却强制合并。</p>
                <p>cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L120-L160</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="定位所属映像  ·  embedded/mapped_image.rs" ID="ID_trace07f354" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-host/354-mapped_image.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Linux 和 Android 的非泛型路径以锚点所在映像为准。加载插件后即使切换工作目录，仍能按原映像定位设备包。</p>
                <p>cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs#L28-L83</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="绑定入口  ·  cuda_module/launchers.rs" ID="ID_trace07f486" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/486-launchers.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>宏生成的方法从签名确定如何封送参数。非泛型函数在装载时取得，泛型函数则按本次特化在当前模块的缓存里查找。</p>
                <p>cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L1303-L1356</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="组织参数  ·  launch.rs" ID="ID_trace07f357" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-host/357-launch.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>零大小标量会被省略，切片的两个物理参数仍需保留。即使分配为零字节，类型化入口仍向设备提供一个非空且满足元素对齐的指针值。</p>
                <p>cuda-oxide/crates/cuda-host/src/launch.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L199-L215</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="对照启动宏  ·  launch.rs" ID="ID_trace07f493" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/493-launch.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>直接启动宏根据实参写法选择编码。这里的切片分支直接读取设备地址和长度，调用点没有经过类型化模块方法的 kernel_slice_device_ptr。仅凭两个槽的形状无法推出相同的地址保证。</p>
                <p>cuda-oxide/crates/cuda-macros/src/launch.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch.rs#L42-L72</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="08  cuTile 磁盘命中省了哪一步" ID="ID_trace08" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/compiler.md#step-08" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>磁盘缓存用实际字节码和汇编条件找 cubin，只省去本次汇编。启动点或进程缓存命中得更早。本次网格与实参仍须满足编译时留下的条件。</p>
              <p>连续请求，汇编器一共运行几次（模拟实测）</p>
              <p>首次请求 → 1 次。模拟汇编器声明接受 13.2 和 13.3，自动选 13.3，显式 13.4 被拒绝。最小入口生成 143 字节，首次请求调用一次汇编子进程。</p>
              <p>相同输入 → 仍为 1 次。加载磁盘条目并验证，得到与前一次相同的字节。这个命中没有再运行汇编子进程。</p>
              <p>改变选项 → 2 次。只打开 sanitize_memcheck，保持字节码和目标不变，编译输入已经改变，另起一次汇编。</p>
              <p>截短原条目 → 3 次。恢复原选项，故意给原键放一个不完整的测试条目。检查失败后重编译并回填。再次请求命中，仍为 3 次。</p>
              <p>主动重试 → 4 次。直接调用拒绝后的恢复函数，旧条目被移除，绕开缓存再编译。实际驱动拒绝的条件只按源码核对，这里没向 GPU 装载模拟字节。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="协商版本  ·  toolchain.rs" ID="ID_trace08f5271" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-ir/5271-toolchain.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>写入器支持的格式和汇编器能读取的格式都有限。优先取两边支持的最新公共版本，显式指定的版本不允许悄悄降级。</p>
                <p>cutile-rs/cutile-ir/src/toolchain.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/toolchain.rs#L48-L108</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="生成读取操作  ·  compiler/compile_cuda_tile_op.rs" ID="ID_trace08f5166" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5166-compile_cuda_tile_op.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>load_strided_view_tko 最终生成通用的 LoadViewTko。步长视图的类型和参与运算的令牌都要保留，光看操作名无法判断所需版本。</p>
                <p>cutile-rs/cutile-compiler/src/compiler/compile_cuda_tile_op.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_cuda_tile_op.rs#L670-L696</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="完成模块  ·  compiler/_function.rs" ID="ID_trace08f5156" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5156-_function.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>编译过程会积累要在启动时检查的条件。调用端必须等编译完成再取得校验器，同时保存 IR 与校验结果。</p>
                <p>cutile-rs/cutile-compiler/src/compiler/_function.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_function.rs#L1008-L1041</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="检查能力  ·  capabilities.rs" ID="ID_trace08f5257" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-ir/5257-capabilities.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>操作码、类型、属性和目标架构都有约束。通用读取只要接收了步长视图，就要满足该视图的最低格式要求。</p>
                <p>cutile-rs/cutile-ir/src/capabilities.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/capabilities.rs#L105-L139</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="写字节码  ·  bytecode/writer.rs" ID="ID_trace08f5256" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-ir/5256-writer.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先决定基本版本，再由模块实际使用的操作决定是否写预览标记。预扫描让后面的各个区段可以通过编号相互引用。</p>
                <p>cutile-rs/cutile-ir/src/bytecode/writer.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/writer.rs#L44-L76</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对缓存键  ·  jit_cache.rs" ID="ID_trace08f5186" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5186-jit_cache.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>键回答是否有对应编译请求，条目检查回答磁盘上的内容能否交给下一步。两者都通过也不保证驱动接受该镜像。</p>
                <p>cutile-rs/cutile-compiler/src/jit_cache.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L598-L634</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="命中与恢复  ·  cuda_tile_runtime_utils.rs" ID="ID_trace08f5180" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5180-cuda_tile_runtime_utils.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>读缓存时就发现坏条目，正常重编译后可回填。已交给驱动再被拒绝，则从原存储移除该键，直接调用汇编器，防止取回同一份结果。</p>
                <p>cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L595-L633</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="优化专题" ID="ID_optoverview" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md" FOLDED="true">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>先选一个问题，打开备注对照条件。沿子节点查对应的源码和笔记。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="01  同一个 TMA 槽要数几次？" ID="ID_opt01" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-01" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>生产者承诺这个槽要接收的总字节数。消费者按 warp 归还空槽。两圈屏障各自计数。</p>
              <p>复制 16 字节时改一个条件会怎样？（单测与推演）</p>
              <p>承诺 8 B → 验证失败。一份 1×16 的 u8 视图就需要 16 字节。少报一半，不能按这份声明等待。</p>
              <p>换同型指针 → 验证失败。指针有共享地址空间，但缺少当前作用域内 expect_tx 的直接定义。</p>
              <p>承诺 16 B → 字节检查通过。还要证明每一份复制都经过该屏障，且在生产者推进槽号前执行。</p>
              <p>归还空槽 → 共 8 次到达。每个消费者 warp 只有 lane 0 发出 arrive。这里的 8 既不随字节数变化，也不乘 32。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="算字节  ·  cpasync/mod.rs" ID="ID_opt01f2759" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2759-mod.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>一块稠密 1×16 的 u8 数据占 16 字节。给行步长加空隙后，按形状相乘可能低估所需空间。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L219-L245</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="报总量  ·  pipeline/mod.rs" ID="ID_opt01f2779" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2779-mod.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>一个参数描述每槽的传输字节数，另一个描述读完后应有几个 warp 归还槽位。生产者与消费者还持有不同角色的游标。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/mod.rs#L502-L518</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查来源  ·  verify/tma.rs" ID="ID_opt01f3071" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3071-tma.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>验证器从复制反查源视图、目标视图和完成屏障的定义。只把裸指针改成匹配的类型无法建立这条关系。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tma.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tma.rs#L88-L117</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核总量  ·  verify/pipeline.rs" ID="ID_opt01f3066" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3066-pipeline.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>验证器先把所有直接使用者的字节相加，再要求每次复制都支配游标推进。两条分支各自搬一半、汇合后推进，会在第二关被拒绝。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/pipeline.rs#L128-L165</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分两圈  ·  pipeline/sm120.rs" ID="ID_opt01f875" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/875-sm120.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>SM120 在同一块屏障存储中按槽寻址。前半圈接收生产者的传输承诺，后半圈等待每个消费者 warp 的代表。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/pipeline/sm120.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/pipeline/sm120.rs#L112-L127</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="发起复制  ·  copy/tma.rs" ID="ID_opt01f861" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/861-tma.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>加载端复用上一步返回的屏障指针。行列索引先分别乘块高和块宽，再按列、行顺序传给指令。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/tma.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/tma.rs#L77-L113</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="读反例  ·  verify/tests.rs" ID="ID_opt01f3070" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3070-tests.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>两个用例分别改动来源和传输承诺。对照诊断文字可以确认验证器在哪一层发现问题。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/tests.rs#L718-L760</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="02  十个缩放字怎样服务十六个乘加单元？" ID="ID_opt02" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-02" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>一个 warp 负责 2×8 个输出单元。A 的两组缩放值按行复用，B 的八组按列复用。B 每次只加载相邻两片，直到最后一对用完才能覆盖共享内存。</p>
              <p>固定一个 K64 步，改变行号或输入来源会怎样？（推演与单测）</p>
              <p>逻辑行 64 → 物理字 2。行号除以 32 得 2 余 0。余数乘 4 再加商，所以第 64 行紧跟在第 32 行之后。</p>
              <p>逻辑行 8 → 物理字 32。行号除以 32 得 0 余 8。把行号直接当物理下标会读错值，仍可能在界内。</p>
              <p>提前展开 B → 局部验证拒绝。传入已经取好的寄存器片段会丢失共享视图与后续分对加载所需的信息。</p>
              <p>拼接两个分区 → 跨操作验证拒绝。即使标量类型都吻合，B 的地址、容量、warp N 和 K 半段也必须追到同一次分区。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="辨布局  ·  blockscaled/layouts.rs" ID="ID_opt02f2785" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2785-layouts.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>128 个逻辑行各打包四个缩放字节。TMA 搬运这 512 字节时保留其原有顺序，取数时要按物理布局查找。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/layouts.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/blockscaled/layouts.rs#L119-L141</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="取十个字  ·  block_scaled/__compiler.rs" ID="ID_opt02f2771" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2771-__compiler.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每四个 lane 共用一个 q。A 用 lane 奇偶选择上下八行，B 依据 q 和 warp 的 N 位置取八个字。各字的 K 半段要一起选。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/__compiler.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/__compiler.rs#L103-L116</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="延后取 B  ·  block_scaled/fragments.rs" ID="ID_opt02f2773" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2773-fragments.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>B 参数只保留地址、容量和两个分区坐标。真实加载延后至使用各对片段时，这让同时存活的临时值更少，也延长了共享数据的必要寿命。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/fragments.rs#L180-L220</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查形状  ·  mma/gemm.rs" ID="ID_opt02f3028" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3028-gemm.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>这个操作有八个输入。计划决定 A、缩放和累加器的形状，B 则明确保留 N 方向的共享视图及其四个运行时字段。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/ops/mma/gemm.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/mma/gemm.rs#L92-L112</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查同源  ·  verify/mma.rs" ID="ID_opt02f3064" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3064-mma.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同类型的坐标可以指向不同的 warp 或 K 半段。验证器把每个值追到生成它的操作，再比较它们的来源。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/mma.rs#L176-L194</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="展开乘加  ·  mma/sm120.rs" ID="ID_opt02f871" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/871-sm120.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>导出时沿 B 的四对片段循环。单元 (m,n) 总是配第 m 个 A 缩放值和第 2+n 个 B 缩放值，更新连续四个 f32。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm120.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm120.rs#L904-L935</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="验边界  ·  block_scaled/tests.rs" ID="ID_opt02f2775" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2775-tests.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>测试把 A、B 的标记和物理字下标写进内容。读回的值既能指明来自哪个输入，又能指明落在哪个字。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tests.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/warp/block_scaled/tests.rs#L14-L24</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="03  交还分配许可就能回收 TMEM 吗？" ID="ID_opt03" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-03" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>分配许可、累加槽和整块张量内存各有归还时间。SM100 的双 CTA 路径在分配后立即交还许可，读完后才归还累加槽，最终释放列之前还要等两边会合。</p>
              <p>保持双 CTA 的 FP16 乘加计划，只改一项会怎样？（单测与推演）</p>
              <p>分配 256 列 → 容量检查失败。256 是允许的分配粒度，但这份乘加计划要求 512。已知的字面量会与计划直接比较。</p>
              <p>省略交还许可 → 生命周期检查失败。换成 CTM 操作后必须能找到 group 2 的许可交还。补上最终释放仍不够。</p>
              <p>只让代表执行围栏 → 其他 lane 的读取失去排序保证。每个 lane 都要先执行 fence，再选一位代表向远端屏障报到。</p>
              <p>两边完成读写 → 会合后可释放。两边各自完成异步操作，再由 warp 0 的 32 个 lane 在对端屏障报到，最后归还整块 TMEM。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="看分配者  ·  utils/tmem_allocator.rs" ID="ID_opt03f2792" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2792-tmem_allocator.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>分配时每个 CTA 的分配 warp 都要参加。释放时还要保证异步运算结束，并和另一个 CTA 会合。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/utils/tmem_allocator.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/tmem_allocator.rs#L121-L145</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分清单位  ·  sm100/plans.rs" ID="ID_opt03f3045" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3045-plans.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>512 列约束输出的张量内存容量，77,824 字节是给定形状下两个 CTA 共同搬运的输入总量。两者由不同字段决定。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/plans.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/plans.rs#L18-L43</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核生命周期  ·  sm100/verify.rs" ID="ID_opt03f3047" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3047-verify.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>函数级检查能确认所需操作存在、静态计划一致。动态相位、线程选择和指针关系仍靠调用前提保证。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/verify.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/verify.rs#L22-L46</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="拆开许可  ·  cute/sm100.rs" ID="ID_opt03f879" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/879-sm100.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同一个分配标记会导出两条操作。紧接分配而来的许可交还没有地址参数，释放则明确带回 TMEM 指针和列数。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/sm100.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/sm100.rs#L214-L229</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="归还累加槽  ·  pipeline/sm100.rs" ID="ID_opt03f874" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/874-sm100.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每个 lane 先为自己的 TMEM 读取建立顺序，再由一名代表通知生产者可以复用累加器。这里的到达次数与最终回收屏障的 32 次不同。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/pipeline/sm100.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/pipeline/sm100.rs#L38-L46</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="改单项  ·  sm100/tests.rs" ID="ID_opt03f3046" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3046-tests.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>保持乘加形状不动，分别删除最终释放、许可交还和累加槽归还。三种错误都能得到对应诊断。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/tests.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/tests.rs#L113-L137</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="04  改了导入名还会认出 CuTe 原语吗？" ID="ID_opt04" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-04" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>导入器用 rustc 记录的定义路径识别调用。命中表项后还要核对泛型与布局，生成的临时视图只能在允许的 CuTe 操作之间传递。</p>
              <p>同名函数和同名类型，在什么情况下能走专门的翻译路径？（单测与推演）</p>
              <p>改公开别名 → 定义身份不变。诊断打印可以显示模块别名，DefPath 仍能还原原始的函数、类型与父模块。</p>
              <p>其他包同名 → 留给普通翻译。只有命中 CuTe 所属包的识别条件才继续查表。仅靠末尾的函数名无法触发这条路径。</p>
              <p>未知原语 → 拒绝导入。在 CuTe 包内，既未注册又不在批准的源码模块中时，不能把占位函数当普通函数编译。</p>
              <p>视图藏进指针 → 验证拒绝。普通操作的指针所指类型也要递归检查。即使模块里没有 CuTe 操作，嵌套的编译期视图仍会被查出。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="还原定义  ·  cute/identity.rs" ID="ID_opt04f1183" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1183-identity.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>rustc 生成诊断时会选用公开别名。把它和真实父模块拼起来，可能得到一个源码里根本不存在的路径。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L89-L121</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="改别名  ·  identity/definition_tests.rs" ID="ID_opt04f1184" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1184-definition_tests.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>测试单独构造库和调用者，要求诊断名确实经过重导出，再检查真实路径。这能发现无意中改回诊断名的实现。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/identity/definition_tests.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity/definition_tests.rs#L21-L51</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查注册表  ·  cute/registry.rs" ID="ID_opt04f1189" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1189-registry.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>完整表项保存包名，供外部判断路径的辅助函数则收以双冒号开头的包内路径。两处参数格式不同。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/registry.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/registry.rs#L190-L201</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="决定分派  ·  cute/dispatch.rs" ID="ID_opt04f1179" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1179-dispatch.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>返回空值意味着普通导入器可以继续。返回带错误的结果说明 CuTe 已接管该调用，不能再次尝试普通翻译。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/dispatch.rs#L34-L71</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="解出对齐  ·  cute/static_config.rs" ID="ID_opt04f1196" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1196-static_config.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>导入器还要读出元素字节数和共享布局，借布局库推导 swizzle 相位要求。得到的是地址必须满足的条件。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L604-L637</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="建立视图  ·  cute/emit.rs" ID="ID_opt04f1180" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1180-emit.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>行列元组拆成两个标量。描述符变成源视图，目标的基址和容量合成共享视图，屏障沿用原值。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/emit.rs#L241-L280</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="限制去向  ·  verify/ghosts.rs" ID="ID_opt04f3063" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3063-ghosts.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>视图用来让编译器核对语义。普通指针、聚合字段和控制流的块参数都不能充当它的隐藏通道。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/verify/ghosts.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/ghosts.rs#L184-L234</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="05  一个指针参数为什么占 128 字节？" ID="ID_opt05" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-05" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>TMA 描述符在设备函数中按只读引用使用，启动时按值传入。CUTLASS 路径把大小与对齐写进 MLIR，再从 cubin 的参数记录反查实际布局。</p>
              <p>把两个 128 字节、64 字节对齐的描述符放在一个 i64 后面会怎样？（参数布局单测）</p>
              <p>正确布局 → 共 336 字节。五个参数依次从 0、64、192、320、328 开始。最后一项占 8 字节。</p>
              <p>从偏移 8 开始 → 对齐错误。前一项在 8 处结束，但描述符必须从 64 的倍数开始。</p>
              <p>只留 8 字节 → 大小错误。设备端可以按指针访问，参数块却要放入完整的 128 字节。</p>
              <p>标成全局指针 → 参数空间错误。这份 cubin 约定普通全局指针的空间码是 5，按值参数是 0。即使大小和偏移对也要拒绝。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="限定引用  ·  common.rs" ID="ID_opt05f483" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/483-common.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>宏只接受只读引用，且引用的有效期不能伸到这次启动之外。被引用的类型随后还要接受实际布局检查。</p>
                <p>cuda-oxide/crates/cuda-macros/src/common.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/common.rs#L157-L177</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="对照主机  ·  tests/cuda_module.rs" ID="ID_opt05f498" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/498-cuda_module.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>用宏展开测试追踪一份 TensorMap。启动器的形参是描述符值，旁边的输出参数仍是设备指针。</p>
                <p>cuda-oxide/crates/cuda-macros/src/tests/cuda_module.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tests/cuda_module.rs#L45-L63</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="保留布局  ·  grid_constant.rs" ID="ID_opt05f885" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/885-grid_constant.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>导出器为指针附上 byval 字节数组、显式对齐和 grid_constant 标记。仅保留字节数组会把它的自然对齐误当成描述符的对齐。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/grid_constant.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/grid_constant.rs#L22-L54</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="封装模块  ·  profile.rs" ID="ID_opt05f908" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/908-profile.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>导出配置先检查目标和 CuTe 语义，再把设备操作移入固定名称的 GPU 模块。后面的对象提取也依赖这个命名约定。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L135-L144</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="编译对象  ·  cutlass_compiler.rs" ID="ID_opt05f726" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/726-cutlass_compiler.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>编译接口返回带设备镜像的主机对象。只有提取并检查内嵌设备代码之后才能发布 cubin。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_compiler.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_compiler.rs#L343-L368</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对镜像  ·  cutlass_backend.rs" ID="ID_opt05f725" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/725-cutlass_backend.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先用完整签名计算预期值，再按序号对照实际参数记录。主机对象、设备目标、内核代码和参数布局都通过检查后才发布。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/cutlass_backend.rs#L126-L151</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="手算偏移  ·  cutlass/grid_constant.rs" ID="ID_opt05f835" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/835-grid_constant.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>样例把两份 128 字节描述符放在 8 字节标量之后。第一个描述符前有 56 字节填充，单纯把所有参数大小相加会少算。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/tests/cutlass/grid_constant.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/tests/cutlass/grid_constant.rs#L35-L59</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="06  固定八次的循环为什么还留着？" ID="ID_opt06" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-06" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>自动展开优先处理能让小型局部数组下标全部变成常量的循环。循环外的一次动态访问也能让这个收益落空。显式要求展开时，编译器仍要核对回绕和代码增长。</p>
              <p>把同一个八次循环改一处，自动展开还会执行吗？（自动展开单测）</p>
              <p>循环用 a[i] → 展开，零警告。计数器可替换为常量，退出后只读取固定位置。整块数组的访问都能通过检查。</p>
              <p>循环外读 a[p] → 保留，零警告。p 来自运行时。只展开循环内的访问仍不能消除数组的动态寻址。</p>
              <p>循环只用 a[0] → 保留，零警告。下标本来就是常量，复制八份循环体不会让它进一步简化。</p>
              <p>加 nounroll → 保留循环。自动策略尊重显式禁止标记。后续还要把标记定位到循环的回边。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="认回边  ·  analyses/loop_info.rs" ID="ID_opt06f1467" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-transforms/1467-loop_info.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>从控制流的支配关系识别回边，按共同的循环头分组。回到同一个头的两条边可以属于同一循环。</p>
                <p>cuda-oxide/crates/mir-transforms/src/analyses/loop_info.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/loop_info.rs#L97-L116</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="合并回边  ·  canonicalize.rs" ID="ID_opt06f1470" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-transforms/1470-canonicalize.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>合并时记录终结指令的具体后继槽位。新块接收各条边携带的参数，统一转发给循环头。</p>
                <p>cuda-oxide/crates/mir-transforms/src/canonicalize.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/canonicalize.rs#L305-L354</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="算迭代数  ·  analyses/induction.rs" ID="ID_opt06f1466" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-transforms/1466-induction.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>结合计数器初值、步长、界限和比较方向。无法证明次数时保留未知状态，与已证明执行零次分开处理。</p>
                <p>cuda-oxide/crates/mir-transforms/src/analyses/induction.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/analyses/induction.rs#L288-L326</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="检查全数组  ·  auto_unroll.rs" ID="ID_opt06f1469" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-transforms/1469-auto_unroll.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>候选收益来自消除这块数组上的动态下标。只看到循环里有可折叠下标，还不足以证明整个分配能被拆开。</p>
                <p>cuda-oxide/crates/mir-transforms/src/auto_unroll.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/auto_unroll.rs#L86-L105</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="克隆循环  ·  unroll.rs" ID="ID_opt06f1475" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-transforms/1475-unroll.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>完整展开会把计数器换成一串常量。必须先排除源整数类型回绕、循环外使用失效和代码增长过大。部分展开则保留原循环处理余数。</p>
                <p>cuda-oxide/crates/mir-transforms/src/unroll.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/unroll.rs#L203-L230</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="传递禁令  ·  nounroll.rs" ID="ID_opt06f1473" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-transforms/1473-nounroll.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把循环体中的标记解析成唯一回跳指令。这样后续阶段可精确找到该循环，无需保留额外的提示操作。</p>
                <p>cuda-oxide/crates/mir-transforms/src/nounroll.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/nounroll.rs#L43-L61</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="07  WGMMA 等到只剩一组就能读结果吗？" ID="ID_opt07" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-07" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>部分等待只给下一次轮转腾出累加槽。原生 BF16 路径把整段异步操作合成一个值操作，最后等到零个未完成组，普通代码才可以读结果。</p>
              <p>两槽 A、B 依次提交四组，等待深度设为 1，会发出哪些指令？（模板与拒绝测试）</p>
              <p>A B A B → 三次部分等待，一次排空。第 2、3、4 次提交后各等到最多剩一组。最后再等到零组。输出有 64 个 f32，每槽 32 个。</p>
              <p>A A → 拒绝重复的槽。第一轮必须建立两个独立的存储身份。换一个指向同一对象的引用也无法提供第二个槽。</p>
              <p>漏掉最终等待 → 拒绝发布结果。最后一次部分等待后仍允许一组未结束，普通读写还不能观察累加器。</p>
              <p>深度改成 2 → 两槽不足。这个实现要求 N+1 个独立槽。改用三个槽后，还要把首次部分等待移到第三次提交之后。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="划时间段  ·  wgmma.rs" ID="ID_opt07f284" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-device/284-wgmma.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>一次异步调用返回时，设备仍可能修改累加值。普通读写须等到整个区域最后的零深度等待返回。</p>
                <p>cuda-oxide/crates/cuda-device/src/wgmma.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/wgmma.rs#L92-L106</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="导入指针  ·  intrinsics/wgmma.rs" ID="ID_opt07f1319" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1319-wgmma.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>导入器先保存一次调用的累加地址和两个描述符。要确定哪些写回可以合并，还要看到后面的提交与等待。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/wgmma.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/wgmma.rs#L140-L180</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="证明轮转  ·  wgmma_deferred_accumulator.rs" ID="ID_opt07f1446" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1446-wgmma_deferred_accumulator.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先按提交分组核对等待位置，再验证每组实际用了哪个存储槽。这两步都通过，才用一条融合操作替换原序列。</p>
                <p>cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L1849-L1904</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="验值接口  ·  ops/wgmma.rs" ID="ID_opt07f1022" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-nvvm/1022-wgmma.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>NVVM 方言把槽数、结果数和描述符对数关联起来。即使上游生成了错误的扁平列表，这里也能按数量和类型检查。</p>
                <p>cuda-oxide/crates/dialect-nvvm/src/ops/wgmma.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/wgmma.rs#L1416-L1441</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核指令顺序  ·  intrinsics/wgmma.rs" ID="ID_opt07f1389" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1389-wgmma.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同一段内联汇编持有累加输入和输出。它先生成节流用的部分等待，收尾再排空，因而外部代码无法插到两者之间取结果。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/intrinsics/wgmma.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/wgmma.rs#L90-L117</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="08  没人用返回值，原子加就能合并吗？" ID="ID_opt08" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-08" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>同一 warp 中更新同一地址的线程可以推选一名代表，但合并会改变舍入和中途可观察的更新次数。这项变换默认关闭，调用方还要确认程序能接受这些差别。</p>
              <p>两个 lane 对同一个 f32 各加 1，会得到相同结果吗？（主机算例与变换单测）</p>
              <p>分别加 1 → 16,777,216。相邻可表示值间距为 2。每次加 1 都落在中点，舍回原值。</p>
              <p>合并加 2 → 16,777,218。把人数乘增量后只做一次加法，正好到达下一个可表示值。最终数值也会变化。</p>
              <p>程序读取旧值 → 跳过合并。一次原子更新只产生一个旧值，无法为多名参与者恢复逐次更新各自的返回值。</p>
              <p>改成 Release → 跳过合并。只匹配设备范围的 Relaxed 浮点加。更强顺序需要保留各线程原来的同步行为。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="读接口  ·  atomic.rs" ID="ID_opt08f211" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-device/211-atomic.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>作用域由原子类型表达，顺序由调用参数表达，返回值是本次写入前的旧值。即使不接收旧值，其他线程也可能观察到中间状态。</p>
                <p>cuda-oxide/crates/cuda-device/src/atomic.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/atomic.rs#L13-L31</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="恢复操作  ·  intrinsics/atomic.rs" ID="ID_opt08f1227" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1227-atomic.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>整数和浮点共享方法名，只有结合接收者的元素类型，才能得到整数 Add 或浮点 FAdd。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/atomic.rs#L196-L214</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="验原子语义  ·  ops/atomic.rs" ID="ID_opt08f980" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-nvvm/980-atomic.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>地址和增量是两个输入，旧值是一个结果。操作种类、顺序和作用域各有显式属性，供后面的改写逐项判断。</p>
                <p>cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L529-L544</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="看开关  ·  mir_pass_registry.rs" ID="ID_opt08f818" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/818-mir_pass_registry.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>合并是一个按名称选择的 MIR 变换，注册位置在 mem2reg 之后。空配置不会因为注册表中有它就自动执行。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/mir_pass_registry.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/mir_pass_registry.rs#L90-L123</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="按地址分组  ·  warp_aggregate_constant_fp_atomics.rs" ID="ID_opt08f840" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/840-warp_aggregate_constant_fp_atomics.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>按活跃线程的目标地址分组。每组编号最小的 lane 执行一次原子加，其余 lane 直接进入后继。三个不同地址可以产生三个代表。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/warp_aggregate_constant_fp_atomics.rs#L6-L16</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="保留顺序  ·  intrinsics/atomic.rs" ID="ID_opt08f1367" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1367-atomic.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>共享的读改写路径保留作用域，按顺序在 LLVM 原子指令前后补围栏。判断最终语义要连同周围指令一起看。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/atomic.rs#L89-L123</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="09  优化新增的指令会改变目标架构吗？" ID="ID_opt09" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-09" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>会。第 8 题引入的 64 位地址匹配要求至少 SM 70 和 PTX 6.0。编译器要把生成指令与模块原有特性一起检查，遇到只支持特定型号的指令还得求共同目标。</p>
              <p>只提高 SM 数字能解决所有冲突吗？（目标选择单测与推演）</p>
              <p>SM 61 → 不满足地址匹配要求。生成表规定至少 SM 70。提高 PTX 版本也不能替代缺少的硬件条件。</p>
              <p>SM 70 → 还要满足 PTX 6.0。该指令的两项下限要同时满足。整个模块的其他操作还可能要求更高版本。</p>
              <p>sm_103a → 该测试要求 PTX 8.8。表项整体下限为 8.6，但选定这个架构后需要按对应分支取 8.8。</p>
              <p>sm_120a → 该测试无匹配项。测试的 TCGEN_F16 目标表没有这个目标。架构数字比 103 大，仍不在对应的硬件集合内。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="定指令身份  ·  families/warp.rs" ID="ID_opt09f455" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-intrinsics-gen/455-warp.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>比较掩码同为 u32，比较的键却有 32 和 64 位两种。做地址分组时要保留完整的 64 位键。</p>
                <p>cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/warp.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/families/warp.rs#L594-L640</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="拆开门槛  ·  resolve/targets.rs" ID="ID_opt09f461" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-intrinsics-gen/461-targets.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>普通条目可直接写 SM 和 PTX 的下限。带选择条件的条目须把每种硬件与对应 PTX 要求保留在一起。</p>
                <p>cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs#L18-L58</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="生成表项  ·  render/collector_targets.rs" ID="ID_opt09f397" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-intrinsics-gen/397-collector_targets.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每条记录携带版本化标记、ABI 身份、目标约束和指令选择。带后端差异的条目另列各自的要求。</p>
                <p>cuda-oxide/crates/cuda-intrinsics-gen/src/render/collector_targets.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/render/collector_targets.rs#L399-L417</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="抽查产物  ·  generated_intrinsic_targets/warp_match.rs" ID="ID_opt09f810" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/810-warp_match.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>查 v1:i0046。该记录把 match_any_i64_sync 与 nvvm.match_any_sync_i64 连接起来，也保存了指令选择条件。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/generated_intrinsic_targets/warp_match.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated_intrinsic_targets/warp_match.rs#L92-L104</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="收集约束  ·  generated.rs" ID="ID_opt09f729" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/729-generated.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>从 Rust 来源进入严格模式时，操作必须携带精确标记。允许直接输入方言时才尝试按属性恢复，并且要求候选唯一。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/generated.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/generated.rs#L181-L222</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="求交集  ·  target/select.rs" ID="ID_opt09f828" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/828-select.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>显式目标须同时满足原有特性和生成指令条件，失败就返回诊断。自动探测到的设备只是候选。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/select.rs#L76-L115</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="换架构  ·  tests/generated_floors.rs" ID="ID_opt09f832" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/832-generated_floors.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>这组测试固定一份 TCGEN_F16 需求，只换 GPU 名称。可把指令目录下限和最终按目标计算的下限分开观察。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/target/tests/generated_floors.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/target/tests/generated_floors.rs#L20-L60</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="10  边界检查能移到循环外吗？" ID="ID_opt10" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-10" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先证明访问合法，再尝试放到启动时检查。仍要在设备执行的检查，只有在不会改变哪些访问受检查时才能移出循环。空循环、条件分支和整数回绕都会影响判断。</p>
              <p>视图只有三个分片，循环变量直接作下标，哪次访问会报错？（整数推演）</p>
              <p>0..3 → 全部通过。最小下标是 0，最大是 2。没有分支时检查两端就够。</p>
              <p>0..4 → 下标 3 越界。循环最后一次确实访问第 4 个分片，而合法下标最大为 2。</p>
              <p>跳过 3 → 不能无条件提前检查。在 0..4 中遇到 3 就 continue，实际只访问 0、1、2。提前用 3 判错会误报。</p>
              <p>4..4 → 不执行访问。循环上界不大于下界。外移后的检查要允许这一情况，不能单独用起点 4 判越界。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="定策略  ·  check_optimizations.rs" ID="ID_opt10f5152" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5152-check_optimizations.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>静态证明、移到主机和移到循环入口是三个独立开关。设备调试只关闭最后一种，让仍需执行的设备检查留在源码位置。</p>
                <p>cutile-rs/cutile-compiler/src/check_optimizations.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/check_optimizations.rs#L17-L43</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="算范围  ·  bounds.rs" ID="ID_opt10f5151" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5151-bounds.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>除法和判等有各自的例外。给出未知结果可以保留后续检查，给出错误的确定结果则可能让编译器删除有效分支。</p>
                <p>cutile-rs/cutile-compiler/src/bounds.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/bounds.rs#L99-L112</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="跟踪下标  ·  value_facts.rs" ID="ID_opt10f5207" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5207-value_facts.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每个值可以同时携带闭区间和符号表达式。能把表达式还原成单变量仿射形式时，可以结合循环变量范围计算极值。</p>
                <p>cutile-rs/cutile-compiler/src/value_facts.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/value_facts.rs#L101-L115</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="选择检查时机  ·  checks/mod.rs" ID="ID_opt10f5161" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5161-mod.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>下标恒为零、轴长动态时，判断退化为该轴非空，启动时即可判定。依赖设备值的普通访问要继续选择设备内的检查位置。</p>
                <p>cutile-rs/cutile-compiler/src/compiler/checks/mod.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/mod.rs#L153-L197</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对外移  ·  checks/placement.rs" ID="ID_opt10f5162" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5162-placement.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先确认访问是否一定执行，再找操作数都可见的循环入口。不能证明每次都访问时保留原位判断，外移后还要处理迭代次数为零的情况。</p>
                <p>cutile-rs/cutile-compiler/src/compiler/checks/placement.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/checks/placement.rs#L103-L135</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="11  嵌套两次的方法调用会选错实现吗？" ID="ID_opt11" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-11" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>cuTile 用源码所在模块解析函数，用表达式编号保存选定的方法。改写嵌套调用时先替换外层，再访问新节点的参数，否则刚改好的内层会被旧副本覆盖。</p>
              <p>把同一个包装函数写成不同调用方式，编译器依据什么重写？（源码推演与单测）</p>
              <p>twice(twice(x)) → 保留两次方法调用。先把外层变成以 twice(x) 为接收者的方法，再递归重写接收者，得到 x.twice_impl().twice_impl()。</p>
              <p>两个模块同名 → 按调用者作用域查找。本地定义和显式导入可以消歧。没有可用限定而多个模块都定义了该函数时，报告候选模块。</p>
              <p>包装层自带泛型 → 部分调用保留普通内联。包装函数声明了泛型，且方法显式写了泛型实参时，直接搬到调用者会改变参数的绑定位置。</p>
              <p>只读接收者 → 不添加可变借用候选。探测会检查已有引用和变量的可变性，不能为只读值制造一个可变接收者来匹配方法。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="定作用域  ·  passes/name_resolution.rs" ID="ID_opt11f5192" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5192-name_resolution.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先在调用者的作用域查找，再看核心模块。只在别处有唯一匹配时才允许最后的补查。</p>
                <p>cutile-rs/cutile-compiler/src/passes/name_resolution.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/name_resolution.rs#L1248-L1278</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查定义  ·  compiler/_module.rs" ID="ID_opt11f5157" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5157-_module.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>二者都通过 resolve_function 返回定义所在模块和函数体。进入内联后，模块决定函数体内的下一次名字查找。</p>
                <p>cutile-rs/cutile-compiler/src/compiler/_module.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/_module.rs#L995-L1017</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="编号表达式  ·  passes/node_ids.rs" ID="ID_opt11f5193" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5193-node_ids.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>表达式编号是本次函数体内关联推断结果的键。把编号属性塞进名称、类型或常量泛型，反而会改动后面依赖的语法。</p>
                <p>cutile-rs/cutile-compiler/src/passes/node_ids.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/node_ids.rs#L26-L45</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="记录选择  ·  passes/type_inference.rs" ID="ID_opt11f5196" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5196-type_inference.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每个接收者候选在独立副本上推断。成功后才提交状态，并把选中的实现和可替换的语法分别记在同一个表达式编号下。</p>
                <p>cutile-rs/cutile-compiler/src/passes/type_inference.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/type_inference.rs#L328-L350</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="替换再递归  ·  passes/typed_dispatch_lowering.rs" ID="ID_opt11f5197" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5197-typed_dispatch_lowering.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>外层方法记录保存的是推断时复制的一份参数语法。先改内层再整体覆盖外层，就会把内层恢复到改写前的样子。</p>
                <p>cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/typed_dispatch_lowering.rs#L22-L56</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="发射调用  ·  compiler/compile_expression.rs" ID="ID_opt11f5167" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5167-compile_expression.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>普通路径按定义上的属性选择 Tile 操作、外部函数、编译器操作或内联。改写出来的方法进入独立的方法分派。</p>
                <p>cutile-rs/cutile-compiler/src/compiler/compile_expression.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_expression.rs#L3776-L3806</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="复用实现  ·  compiler/compile_inline.rs" ID="ID_opt11f5170" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5170-compile_inline.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>有已选方法就复用实现和泛型绑定。进入方法体时换成本地的结果表，返回后恢复外层表，局部编号就不会互相覆盖。</p>
                <p>cutile-rs/cutile-compiler/src/compiler/compile_inline.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_inline.rs#L372-L408</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="12  能解码就能确定 Tile IR 正确吗？" ID="ID_opt12" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-12" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>解码器能显示名称、签名和区段，但没有重建函数体。要验证编译结果，还要分别查值的可见性、目标能力和每个操作的字节布局。</p>
              <p>同一个模块通过了哪一层检查？（解码实测与字节断言）</p>
              <p>空内核 → 3 字节，体内只有一条 return。输出显示约 3 个操作。当前计数函数直接返回函数体长度，不能拿它做指令统计。</p>
              <p>加法内核 → 87 字节，操作数目未知。输出显示约 87 个操作。往返测试只断言内核名和视图类型出现，无法据此判断逐条操作是否等价。</p>
              <p>带令牌的打印 → 参数个数仍为 1。一项显示值加一个顺序令牌。写入器设置标志位，将令牌单独写在带长度的实参组之后。</p>
              <p>13.4 写预览调用 → 拒绝写入。preview$call 从 13.5 才支持。即使操作数全都满足类型要求，旧格式仍无法承载这条指令。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="查值编号  ·  ir/module.rs" ID="ID_opt12f5264" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-ir/5264-module.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>前者检查操作数在这个位置能否被使用。后者另查读写两端分配值编号时是否会同步前进。函数体作用域正确也可能写错结果数。</p>
                <p>cutile-rs/cutile-ir/src/ir/module.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/ir/module.rs#L217-L245</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="对照版本  ·  requirements.rs" ID="ID_opt12f5270" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-ir/5270-requirements.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每项特性分别定义最早格式和硬件限制。版本号通过后，还要按该特性要求比较硬件。</p>
                <p>cutile-rs/cutile-ir/src/requirements.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/requirements.rs#L34-L65</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="验操作数  ·  verify_target.rs" ID="ID_opt12f5272" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-ir/5272-verify_target.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>令牌表达顺序依赖。支持某个操作码的格式仍可能收到不合法的令牌数量、类型或分组。</p>
                <p>cutile-rs/cutile-ir/src/verify_target.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/verify_target.rs#L569-L580</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="辨线格式  ·  bytecode/opcode.rs" ID="ID_opt12f5255" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-ir/5255-opcode.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>操作码表一边定义预览操作和版本要求，一边区分固定结果数量与需要在字节流中说明数量的操作。</p>
                <p>cutile-rs/cutile-ir/src/bytecode/opcode.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/opcode.rs#L248-L263</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查实际字节  ·  bytecode/op_writer.rs" ID="ID_opt12f5254" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-ir/5254-op_writer.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>令牌的存在由标志位声明，实际编号跟在实参组之后。误把它计入实参数会改变读端理解的操作边界。</p>
                <p>cutile-rs/cutile-ir/src/bytecode/op_writer.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/op_writer.rs#L37-L49</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="识别占位值  ·  bytecode/decoder.rs" ID="ID_opt12f5250" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-ir/5250-decoder.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>在这个快照里，操作条数的估算直接返回函数体的字节长度。一次编码变短就会让数字变小，即使实际操作数目不变。</p>
                <p>cutile-rs/cutile-ir/src/bytecode/decoder.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/src/bytecode/decoder.rs#L6-L12</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="13  170 个线程块怎样算完 256 块输出？" ID="ID_opt13" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-13" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>每个物理线程块从自己的编号出发，每次加上网格宽度。输出块的编号除以宽度，余数决定谁来算，商决定第几轮算。</p>
              <p>16×16×1 的网格用 170 个线程块，谁还要跑第二轮？（单测与推演）</p>
              <p>块 0 到 85 → 各算两块。首轮取自身编号，第二轮取 170 到 255。编号 85 最后处理 255，坐标为 (15, 15, 0)。</p>
              <p>块 86 到 169 → 各算一块。86 加 170 正好是 256。判断使用严格小于，第二轮直接退出。这 84 个线程块都没有尾部工作。</p>
              <p>换成 8×32×1 → 总数相同，坐标改变。编号 16 在两个网格分别是 (0, 1, 0) 和 (0, 2, 0)。只改操作携带的网格而沿用旧工作块类型，验证器会拒绝。</p>
              <p>游标加法溢出 → 维持结束状态。按 64 位无符号数计算，最大值减 2 再加 4 会绕回 1。导出器将这种结果改为最大值，避免重新领取编号 1。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="分配块号  ·  utils/scheduler.rs" ID="ID_opt13f2791" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2791-scheduler.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>设物理网格宽度为 W，逻辑编号 i 只会交给编号 i % W 的线程块。各线程块独自按固定步长前进，无需争用全局计数器。代价是工作量按块数均分，慢块的耗时不会自动转给别人。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L163-L179</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="保留形状  ·  scheduler/mod.rs" ID="ID_opt13f1191" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1191-mod.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>总数足以决定退出时间，却无法还原坐标。要让后续降级还原 M、N 和批次，必须在通用结构体转换之前保留形状。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/scheduler/mod.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/scheduler/mod.rs#L48-L60</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="拆开状态  ·  scheduler/emit.rs" ID="ID_opt13f1190" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1190-emit.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>调度器在 Rust 中仍是普通的两字段值。只有当前选中的工作块需要特殊类型，循环携带的是下一次判断要用的游标。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/scheduler/emit.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/scheduler/emit.rs#L293-L318</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查类型边界  ·  scheduler/tests.rs" ID="ID_opt13f3041" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3041-tests.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>局部检查负责操作数类型、网格一致性和结果顺序。它无法单独证明一条退出边不会错误地执行取块操作。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/ops/scheduler/tests.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/scheduler/tests.rs#L26-L50</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="沿回边检查  ·  verify/scheduler.rs" ID="ID_opt13f3068" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3068-scheduler.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>验证器既跟踪整数来自哪个初始化操作，也检查实际控制流。文本中先判断再取块，无法排除把工作体接到了退出分支。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/verify/scheduler.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/verify/scheduler.rs#L115-L166</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核实算术  ·  scheduler/sm120.rs" ID="ID_opt13f878" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/878-sm120.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>SM120 导出器把调度拆成特殊寄存器读取、无符号比较和常规整数运算。线程块宽度给出步长，逻辑网格给出界限。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/scheduler/sm120.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/scheduler/sm120.rs#L62-L85</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="14  V 为什么能换个读法，省掉一次转置？" ID="ID_opt14" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-14" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>TMA 按原矩阵的物理行列搬 V。乘法把同一份共享存储解释为 MN 主序，换坐标就能读到转置视图。概率 P 已经打包在张量内存，寻址时又换了一套单位。</p>
              <p>同样向前走 16 个 K 元素，指令的地址加多少？（算例与导出测试）</p>
              <p>Q 或 K → 共享描述符加 2。K 主序的连续方向走 16 个 FP16 元素，共 32 字节。跨越 64 元素的分段边界时还须重算所在段。</p>
              <p>V → 共享描述符加 128。MN 主序先跨过 16 行，每行在当前段占 64 个元素。16 × 64 × 2 字节，换成 16 字节单位得到 128。</p>
              <p>P → 张量内存地址加 8。每列容纳两个 FP16 概率，16 个概率占 8 列。这里没有共享内存描述符。</p>
              <p>切换整块 V → 共享描述符加 2,048。128 × 128 × 2 字节除以 16。整块位移与块内 K 偏移分开计算，前者必须保持重排的相位。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="拆物理列  ·  cpasync/sm100_host.rs" ID="ID_opt14f2761" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2761-sm100_host.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把长行拆成若干连续小段，让 TMA 的最内层恰好覆盖一次重排所用的跨度。MN 主序改变块的解释方式，物理矩阵仍按原来的行距寻址。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/sm100_host.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/sm100_host.rs#L46-L64</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="对齐坐标  ·  cpasync/sm100.rs" ID="ID_opt14f2760" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2760-sm100.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>设备调用接收物理行列，沿用主机确定的跨度。主机拆维度，设备拆坐标，二者必须约定相同的轴顺序。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/sm100.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/sm100.rs#L38-L66</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="保留基址  ·  tcgen05/shared.rs" ID="ID_opt14f2768" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2768-shared.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>TMA 需要当前块的指针，MMA 可以复用一份分配的描述符。将整块偏移另存，两条路径就能共享同一份地址信息。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/shared.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/shared.rs#L155-L182</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分清输入  ·  tcgen05/mma.rs" ID="ID_opt14f2766" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2766-mma.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Q 和 K 都由共享内存提供。PV 直接读取张量内存中的 P，只有 V 需要共享描述符。两条路径的可选形状也不同。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/mma.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/mma.rs#L296-L305</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="还原计划  ·  cute/sm100_attention.rs" ID="ID_opt14f1193" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1193-sm100_attention.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>同一输入位置在 QK 中是共享指针，在 PV 中却是张量内存的整数地址。操作类别决定哪些值应转换地址空间。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/sm100_attention.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/sm100_attention.rs#L83-L99</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="验范围  ·  sm100/attention.rs" ID="ID_opt14f3042" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-cute/3042-attention.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>它会拒绝复用同一个 IR 值作为源和目标。两个不同表达式仍可能指向相交区间，调用方需要按列数和生存时间安排空间。</p>
                <p>cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/attention.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/sm100/attention.rs#L95-L121</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="看信号  ·  copy/sm100_attention.rs" ID="ID_opt14f860" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/860-sm100_attention.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>普通双 CTA 加载让每个 CTA 填自己的共享块，完成信号送到组内编号 0 的屏障。目的数据和通知对象要分开追踪。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/sm100_attention.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/sm100_attention.rs#L65-L81</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="换单位  ·  mma/sm100_attention.rs" ID="ID_opt14f870" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/870-sm100_attention.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每条指令沿 K 推进 16 个元素。前一条留下的部分和要保留，因此只有第一条读取外部的累加开关。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm100_attention.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/sm100_attention.rs#L57-L83</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="15  在线 softmax 为何把历史分母乘一半？" ID="ID_opt15" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-15" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>分两路累加时，每路只继承一半旧分母，最后相加正好计入一次。最大值变大后，旧输出分子也要同比缩小。另一组线程要等旧分数读完，才能在重叠的列里写新概率。</p>
              <p>四个分数分两批读，怎样算出与整行相同的结果？（标量推演）</p>
              <p>两边都修正 → 21 ÷ 3 = 7。两路各以 2 × 1/2 × 1/2 = 0.5 起步，各加一个新权重 1，合计 3。旧分子 6 减半，再加 8 和 10 得 21。</p>
              <p>删掉额外的 0.5 → 21 ÷ 4 = 5.25。两路各继承整份修正后的旧分母 1。合并后历史项被计算了两次。</p>
              <p>只修正分母 → 24 ÷ 3 = 8。旧分子仍是 6，没有随最大值变化。归一化无法弥补分子与分母所用尺度不同。</p>
              <p>只放行前两个键 → 6 ÷ 2 = 3。后两个分数在归约前就应被屏蔽。若只抹去对应的 V，键仍占据分母，结果会偏小。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="算一行  ·  kernel.rs" ID="ID_opt15f3224" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/others/3224-kernel.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>这里的 P 存放尚未除以行和的指数权重。分子由乘加与校正线程维护，分母由 softmax 线程维护。两边必须采用同一轮最大值，最后才能相除。</p>
                <p>cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/kernel.rs#L127-L144</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="区分信号  ·  pipeline/sm100.rs" ID="ID_opt15f2780" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2780-sm100.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>P 槽的空闲信号只说明旧概率已用完。P 的物理列也属于另一组的 S，需要额外的交接信号。两件事用不同的屏障记录。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/sm100.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/pipeline/sm100.rs#L711-L743</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查等待位置  ·  tcgen05/copy.rs" ID="ID_opt15f2765" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cute-rs/2765-copy.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>延迟接口把等待时机留给调用方。依赖刚读到的寄存器值、允许其他线程覆写存储、确认整组写入完成，分别需要不同依据。</p>
                <p>cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/copy.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/tcgen05/copy.rs#L54-L68</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="查导出结果  ·  nvvm/tcgen05.rs" ID="ID_opt15f905" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/905-tcgen05.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>读写指令和等待指令独立导出。计算有多少条读写，推不出等待的数量或方向。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/tcgen05.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/tcgen05.rs#L765-L779</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="辨数值模式  ·  nvvm/attention.rs" ID="ID_opt15f898" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/898-attention.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>近似程度和次正规数处理方式都影响实际指令。标量算例只说明更新公式，不能判断设备会在哪些值上舍入到零。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/attention.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/attention.rs#L70-L104</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="验算再计时  ·  main.rs" ID="ID_opt15f3225" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/others/3225-main.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>示例先排查数值异常，计时后还比较首尾两次的 FP16 位模式。一次在容差内的结果无法保证重复执行一致。</p>
                <p>cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/main.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/sm100_fmha_prefill_cute/src/main.rs#L102-L125</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="16  一个字节怎样表示编号 299 的变体？" ID="ID_opt16" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-16" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>枚举的声明值、变体序号和物理编码各有用途。借用载荷中原本无效的位模式时，先按物理位宽判断是否命中，再按逻辑位宽算出编号。</p>
              <p>八位存储从 255 起，给变体 298、299 各留一个编码，会发生什么？（组合推演）</p>
              <p>读到 255 → 返回 298。减去起点 255 后为 0，在保留区间。将 0 扩到 16 位再加 298。</p>
              <p>读到 0 → 返回 299。八位无符号减法中，0 减 255 回绕为 1。1 仍在范围内，结果为 298 加 1。</p>
              <p>读到 1 → 返回 0。相对值为 2，越过两个保留位置，属于直接存载荷的变体。数字 1 是载荷的一部分。</p>
              <p>用八位做最后加法 → 错误地得到 43。当相对值为 1，299 截成低八位等于 43。即使前面的范围判断正确，错误的加法宽度仍破坏结果。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="辨三种值  ·  translator/types.rs" ID="ID_opt16f1321" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1321-types.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>有些枚举显式存整数标签，有些借用载荷中不能表示合法值的编码，这种空位称为 niche。导入器要把两者都还原为 MIR 能查询的判别值。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/types.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L939-L951</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="读常量  ·  rvalue/const_enum.rs" ID="ID_opt16f1208" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1208-const_enum.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>主机的索引位宽可能小于被解析的存储。先截断再比较会把本该落在区间外的值误认成某个变体。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/rvalue/const_enum.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/const_enum.rs#L319-L338</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="检查类型  ·  ops/enum_ops.rs" ID="ID_opt16f957" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-mir/957-enum_ops.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>指针指向的枚举决定哪些变体能实际构造，也决定应在哪个位置存什么。地址仍有类型时就要核对这些信息。</p>
                <p>cuda-oxide/crates/dialect-mir/src/ops/enum_ops.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/enum_ops.rs#L113-L153</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="定位字节  ·  types/enum_layout.rs" ID="ID_opt16f1429" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1429-enum_layout.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>字段在源代码中的顺序与 rustc 记录的物理顺序可以不同。LLVM 槽位要保留真实地址、对齐以及指针的类型信息。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/enum_layout.rs#L328-L361</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="编码变体  ·  aggregate/enum_layout.rs" ID="ID_opt16f1398" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1398-enum_layout.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>选择直接保存载荷的变体时，载荷本身已经决定类别。向其编码位置再写一个数字可能直接毁掉有效数据。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enum_layout.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enum_layout.rs#L26-L52</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="还原编号  ·  aggregate/enums.rs" ID="ID_opt16f1399" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1399-enums.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>范围比较和逻辑编号加法使用两套位宽。前者保留存储的回绕行为，后者必须能表示高编号变体。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/enums.rs#L293-L312</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="17  同样检查小于 256，哪一条可以删？" ID="ID_opt17" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-17" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>编译器要把条件与受验证的那次访问配对，才能在证明成功后移除断言。控制流简化可以消去跳转，仍要保留可达的失败行为。</p>
              <p>两个共享数组各有一次读和一次写，候选数如何变化？（翻译测试）</p>
              <p>验证 A 和 B → 4 个候选。对两个数组分别跟踪读和写。每次实际访问都配上对应的下标检查。</p>
              <p>再加同界限断言 → 仍为 4 个。即使在同一个基本块里又判断了一次小于 256，多出的检查没有配对访问，必须留下。</p>
              <p>仅验证 A → 减至 2 个。B 使用相同上界，仍不在指定的验证范围内。不能顺带删除它的两条检查。</p>
              <p>只计算一个额外指针 → 仍为 4 个。如果从来没有经这个指针读写，便没有对应的访问证明可用。原来的断言却可能失败。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="界定语义  ·  ops/control_flow.rs" ID="ID_opt17f955" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-mir/955-control_flow.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>Rust MIR 的断言终结符在这里拆成一个有副作用的检查和一个普通跳转。检查通过才继续执行，失败必须陷入终止路径。</p>
                <p>cuda-oxide/crates/dialect-mir/src/ops/control_flow.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/control_flow.rs#L365-L387</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="配对访问  ·  translate/program.rs" ID="ID_opt17f1133" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/lean-exporter/1133-program.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>从条件出发跟踪到指针，再跟到真正访问它的操作。共享内存路径要求下标值、声明长度、数组身份和实际使用共同匹配。</p>
                <p>cuda-oxide/crates/lean-exporter/src/translate/program.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L1376-L1382</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="检查证明  ·  runner.rs" ID="ID_opt17f1128" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/lean-exporter/1128-runner.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>运行器先准备所有带验证属性的内核，再核查各组证明。整组成功后才统一修改 IR，避免部分成功时已经改掉前面的函数。</p>
                <p>cuda-oxide/crates/lean-exporter/src/runner.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L111-L136</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="拆失败块  ·  ops/control_flow.rs" ID="ID_opt17f1407" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1407-control_flow.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每次动态条件都需要保留。若源位置相同，多个条件可以共享同一个终止块，仍能把错误定位到原行。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/control_flow.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/control_flow.rs#L232-L263</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对导出  ·  mir/memory.rs" ID="ID_opt17f894" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/894-memory.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>CUTLASS 路径把 Rust 检查的失败行为显式写成条件区域，绕开下游可以关闭的断言操作。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/memory.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/memory.rs#L1099-L1115</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="传递诊断  ·  intrinsics/debug.rs" ID="ID_opt17f1230" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1230-debug.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>设备的断言失败调用有单独的五参数接口。普通的条件陷阱只需一个布尔值，两者的调试信息不能混为一谈。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/debug.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/debug.rs#L37-L65</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="截断后继  ·  intrinsics/debug.rs" ID="ID_opt17f1373" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1373-debug.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>LLVM 降级明确声明设备函数不返回，才能删除失败调用之后同一基本块的内容，收束为一条终止路径。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/intrinsics/debug.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/debug.rs#L36-L60</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="18  能导出 PTX，外部函数就都找到了吗？" ID="ID_opt18" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/optimization.md#step-18" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>外部声明让调用方先通过类型检查。PTX 可以留下待解析的函数，直接生成 cubin 时要补上实现。链接后还要查入口表，只有设备函数名不足以证明它能被启动。</p>
              <p>调用方 A 计算 from_b(25)，另一个模块 B 定义加 17。去掉 B 会怎样？（SM120 实机对照）</p>
              <p>只有 A，输出 PTX → 795 字节，外部引用仍在。文本里保留 from_b 的外部函数声明。能得到文本，尚未验证缺少定义的模块能直接运行。</p>
              <p>只有 A，输出 cubin → 链接失败。完成链接时 ptxas 报 from_b 未解析。此处要提供实际定义，仅有相符的函数签名仍不够。</p>
              <p>同时提供 A 和 B → 两次都读回 42。PTX 为 550 字节，cubin 为 5,176 字节。两种镜像分别装载、各启动一个线程，输出都从 −777 变为 42。</p>
              <p>要求启动 from_b → 两种产物都报缺少入口。它只是辅助函数。两份入口表都只有 entry_sum，不能把普通设备函数也列为应当保留的内核。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="标记外部  ·  device.rs" ID="ID_opt18f489" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/489-device.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>源码仍可按原名调用，设备收集器又需要可靠地识别外部声明。宏把对外的包装函数与收集器看到的名字拆开，最终链接时再对齐。</p>
                <p>cuda-oxide/crates/cuda-macros/src/device.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/device.rs#L336-L359</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="先立声明  ·  lower.rs" ID="ID_opt18f817" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/817-lower.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>降低调用时需要知道每个形参属于哪个地址空间。先插入没有函数体的 LLVM 声明，就能在设备链接之前核对实参。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs#L57-L67</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="解析调用  ·  ops/call.rs" ID="ID_opt18f1404" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1404-call.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>外部函数的调用名在 MIR 里带身份标记。降级时先恢复对方提供的符号名，还要根据声明准备类型正确的参数。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/call.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/call.rs#L1294-L1317</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="保留签名  ·  export/externs.rs" ID="ID_opt18f1143" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/llvm-export/1143-externs.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>旧版 LLVM 文本需要写出所指类型。现代方言使用 ptr，地址空间仍是签名的一部分。窄整数还要保留调用边界的扩展方式。</p>
                <p>cuda-oxide/crates/llvm-export/src/export/externs.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/externs.rs#L10-L32</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="交付中间码  ·  commands/ltoir.rs" ID="ID_opt18f181" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cargo-oxide/181-ltoir.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>单个 SIMT crate 可以先交付 LTOIR，后续再组合多个模块。目标和编译选项随中间产物一起保存，让下一步知道如何处理。</p>
                <p>cuda-oxide/crates/cargo-oxide/src/commands/ltoir.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/ltoir.rs#L39-L57</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对入口  ·  commands/interop.rs" ID="ID_opt18f179" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cargo-oxide/179-interop.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>这里对照另一条命令行路径。请求直接生成 cubin 时，后端写出的目标、选项和内核清单都要读回，再把期望名字传给最终处理库。</p>
                <p>cuda-oxide/crates/cargo-oxide/src/commands/interop.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L431-L455</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
    <node TEXT="决策实验" ID="ID_decideoverview" POSITION="right" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md" FOLDED="true">
      <richcontent TYPE="NOTE">
        <html>
          <head />
          <body>
            <p>先选一个问题，打开备注对照条件。沿子节点查对应的源码和笔记。</p>
          </body>
        </html>
      </richcontent>
      <node TEXT="01  同为 64 线程，能把 8×8 换成 16×4 吗？" ID="ID_decide01" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-01" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>只限制线程总数时可以。指定三轴形状后，即使乘积没有变，驱动也会拒绝。两者同时出现时，导入器先查矛盾，导出器再保留更强的约束。</p>
              <p>保持一个线程块，只改块的形状。（SM120 空内核）</p>
              <p>8×8×1 → 两个入口都通过。三轴全相同，乘积也是 64。重复前面的失败用例后再发这一组，两个入口仍都返回 0。</p>
              <p>16×4×1 → 精确形状返回 1，总数上限返回 0。线程总量仍为 64，x 和 y 已改变。按 8 列展平或划分协作单元的代码不能只检查线程总数。</p>
              <p>8×4×1 → 精确形状返回 1，总数上限返回 0。减半后的线程数符合上限，但没有补足规定的 y 轴。同一个入口若只给上限，还要自行处理覆盖不足。</p>
              <p>8×8×2 → 两个入口都返回 1。z 已改变，128 也越过上限。仅用这组反例无法区分两个约束，所以还需要 16×4×1 的对照。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="生成标记  ·  launch_attrs.rs" ID="ID_decide01f494" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/494-launch_attrs.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>线程上限可以依赖泛型参数。宏保留待求值的表达式，精确形状则有独立的三轴标记。下游能同时拿到两种意图。</p>
                <p>cuda-oxide/crates/cuda-macros/src/launch_attrs.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/launch_attrs.rs#L88-L100</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="隔离入口  ·  kernel/scope.rs" ID="ID_decide01f492" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-macros/492-scope.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>一个函数体可以同时服务于可启动的包装入口和设备内部调用。线程上限跟着前者，不能随着内联扩散到调用方。</p>
                <p>cuda-oxide/crates/cuda-macros/src/kernel/scope.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/kernel/scope.rs#L554-L571</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="选择表示  ·  export/state.rs" ID="ID_decide01f1152" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/llvm-export/1152-state.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>上限和精确形状在收集阶段需要并存，进入导出状态时已经有足够信息二选一。把这个时间点放错会丢掉前面的矛盾检查。</p>
                <p>cuda-oxide/crates/llvm-export/src/export/state.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/state.rs#L34-L48</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="写入 NVVM  ·  export/metadata.rs" ID="ID_decide01f1147" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/llvm-export/1147-metadata.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>注解的键名决定语义。上限表里的两个 1 不能读成 y 与 z 各自必须等于 1。实机的 16×4×1 对照直接区分两种解释。</p>
                <p>cuda-oxide/crates/llvm-export/src/export/metadata.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/export/metadata.rs#L128-L150</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="对照 MLIR  ·  mir/core.rs" ID="ID_decide01f893" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/893-core.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先处理精确形状，再处理余下的上限和驻留提示。处理顺序决定了是否会把两份互斥信息一起交出去。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs#L163-L191</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="02  初筛最快，为什么没有换掉原配置？" ID="ID_decide02" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-02" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>搜索器决定接下来测谁，初筛决定谁能参加复测，最终替换还要和现用配置成对比较。分开看这三处，才能解释初筛记录与实际选择为何不同。</p>
              <p>假定门槛为 2%，每轮的数值已按配对改善率计算。（多轮复测）</p>
              <p>一次异常快 → A 初筛第一，B 最终入选。A 四次分别节约 90%、−10%、−10%、−10%，下四分位为 −10%。B 四次都省 20%，三轮稳定通过。</p>
              <p>最好的一轮更快 → 三轮都省 5% 的配置胜出。对手三轮分别省 10%、5%、3%。两者都过线，但前者最差一轮有 5%，后者只有 3%。本例每轮各次改善率相同。</p>
              <p>刚好 2% → 保留原配置。唯一候选某轮下四分位恰等于门槛，严格大于的条件不成立。这里的等号指程序已经算出的数值。</p>
              <p>只跑完两轮 → 未完成的候选不能胜出。要求三轮时，两轮都领先也不够。若另一候选先完成全部轮次并合格，后续取消并不必然清空已有结果。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="区分接口  ·  tune.rs" ID="ID_decide02f5350" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile/5350-tune.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>顺序搜索可以做一次前两名对比。带保留预算和现用配置的确认流程另有入口。分析结果时先确认具体调用了哪一个接口。</p>
                <p>cutile-rs/cutile/src/tune.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune.rs#L186-L197</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分开准备  ·  tune/pipeline.rs" ID="ID_decide02f5351" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile/5351-pipeline.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>准备任务交给有上限的工作线程，评估闭包仍在协调方按就绪结果逐个调用。若评估只提交异步工作，如何界定完成仍要由计时实现负责。</p>
                <p>cutile-rs/cutile/src/tune/pipeline.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline.rs#L390-L415</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="决定下一项  ·  pipeline/bayesian.rs" ID="ID_decide02f5352" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile/5352-bayesian.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>策略把当前预测均值暂时填入等待中的位置，降低相似位置的探索吸引力。这个临时值不会直接进入已测最优记录。</p>
                <p>cutile-rs/cutile/src/tune/pipeline/bayesian.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/bayesian.rs#L153-L181</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="控制误差  ·  bayesian/gp.rs" ID="ID_decide02f5354" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile/5354-gp.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>小样本使用稠密矩阵和三角求解，既有求解成本，也可能遇到接近重复的样本点。预测的不确定性会直接改变搜索顺序。</p>
                <p>cutile-rs/cutile/src/tune/pipeline/bayesian/gp.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/bayesian/gp.rs#L13-L29</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="确认替换  ·  pipeline/confirmation.rs" ID="ID_decide02f5357" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile/5357-confirmation.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>每个入围者都与当前配置重新配对。所有轮次都要给出足够稳定的改善，最后用表现最差一轮的中位数选出胜者。</p>
                <p>cutile-rs/cutile/src/tune/pipeline/confirmation.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs#L126-L163</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="03  同样做加法，入口为什么从 11 项变成 4 项？" ID="ID_decide03" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-03" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>传张量时，生成器要为视图和分区准备维度与步长。直接传指针时，调用方把三组形状约束收紧成同一个长度、同一条连续步长。运算相同，负责保证条件的人变了。</p>
              <p>32 个元素，分成 8 片，每片 4 个。（实机入口对照）</p>
              <p>传入三个张量 → 5 + 3 + 3 = 11 项。可写项有地址、维度、步长、分区维度、分区步长。只读项各有前三项。特化时视图步长可成为常数，签名仍保留相应位置。</p>
              <p>借用三个张量 → 仍为 11 项。主机调用者保留原来的对象，用同一流连续提交两次并分别核对输出。借用影响主机端复用方式，在这组输入下没改变 Tile IR 形参。</p>
              <p>三个指针加统一长度 → 3 + 1 = 4 项。内核内部从同一长度和固定步长 1 重建三个视图。主机必须保证三段存储都有效、布局相符、写入不冲突。这个版本没有展示任意步长的能力。</p>
              <p>初始化时报错 → 先查 full_entry。第一次失败时，反汇编显示入口是初始化，尚未到目标加法。按模块分开后再检查汇编器与工具目录是否一致，不能先改加法逻辑。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="设定问题  ·  gpu/add_basic.rs" ID="ID_decide03f5388" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/others/5388-add_basic.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>输出每片四个值。长度 32 恰好需要 8 个块，每块从两个输入的同一片读入，计算后写入自己的片。</p>
                <p>cutile-rs/cutile/tests/gpu/add_basic.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_basic.rs#L13-L26</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="找初始化  ·  api.rs" ID="ID_decide03f5338" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile/5338-api.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>张量构造也是设备操作。要分析第一份生成的字节码，先确认函数名，避免拿填充内核解释加法。</p>
                <p>cutile-rs/cutile/src/api.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L507-L530</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="展开形参  ·  kernel_entry_generator.rs" ID="ID_decide03f5188" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5188-kernel_entry_generator.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>对秩 r 的张量，入口先准备 1 + 2r 项。可写参数另有 2r 项分区信息。这里的公式针对该生成器的张量分支，不适用于普通标量或其他编程模型。</p>
                <p>cutile-rs/cutile-compiler/src/kernel_entry_generator.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/kernel_entry_generator.rs#L177-L202</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="构建视图  ·  _tileir.rs" ID="ID_decide03f5337" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile/5337-_tileir.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>视图把地址、范围、布局和内存顺序带到编译器。构造后仍然依赖底层存储的生命周期。这里标注的是编译器识别的操作。</p>
                <p>cutile-rs/cutile/src/_tileir.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_tileir.rs#L1352-L1372</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="选择加法  ·  compiler/compile_binary_op.rs" ID="ID_decide03f5164" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5164-compile_binary_op.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>二元表达式先根据运算类别决定怎样求值。普通浮点加沿用操作数的 Tile IR 类型，片宽来自输入，与入口的参数个数无关。</p>
                <p>cutile-rs/cutile-compiler/src/compiler/compile_binary_op.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_binary_op.rs#L76-L109</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="手动重建  ·  gpu/add_ptr.rs" ID="ID_decide03f5389" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/others/5389-add_ptr.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>这个例子把三份一维张量约束成相同长度、步长 1。改变布局后必须重新审视这些前提。</p>
                <p>cutile-rs/cutile/tests/gpu/add_ptr.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_ptr.rs#L22-L41</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="分开证据  ·  dump.rs" ID="ID_decide03f5181" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cutile-compiler/5181-dump.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>按函数过滤和按模块过滤是两条路径。看一份日志时，先辨别它来自哪一层。</p>
                <p>cutile-rs/cutile-compiler/src/dump.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/dump.rs#L6-L20</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="04  第二个字段一定能从第 1 号槽取吗？" ID="ID_decide04" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-04" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>声明编号用来指明要读哪个字段，LLVM 槽号用来从值里取，字节偏移用来从内存里找。编译器得分别保存这三种信息，才能处理重排、填充和零大小类型。</p>
              <p>标签 u8 后面放一个 u32，所有编号从零开始。（主机布局与降低测试）</p>
              <p>C 布局 → 偏移 4，步长 8。标签后面要留 3 字节。本实现给这段填充单独一个槽，声明编号 1 对应 LLVM 槽 2。</p>
              <p>packed → 偏移 1，步长 5。没有填充，值的声明编号和槽号恰好都为 1。不能仅凭字段类型是 u32 就让加载指令宣称 4 字节对齐。</p>
              <p>packed(2) → 偏移 2，步长 6。标签与数值之间保留 1 字节，值在槽 2。数组前四项的这个字段从字节 2、8、14、20 开始。</p>
              <p>夹入零大小字段 → 没有对应的实体槽。零大小字段有合法的声明编号，取值时直接构造对应类型的空值表示。字段编号超界则应报错，不能把两种情况一起吞掉。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="求跨度  ·  types/layout.rs" ID="ID_decide04f1432" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1432-layout.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>优先沿用前端记录的完整对象尺寸，包括末尾填充。降到另一套类型后再数可见字段，可能已经丢掉原先的步长。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/types/layout.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/layout.rs#L284-L315</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="建立槽表  ·  types/struct_layout.rs" ID="ID_decide04f1436" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1436-struct_layout.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先按内存次序安排字段和显式空隙，再比较自然布局与前端记录。只有逐字段和总大小都能对上，才使用紧凑的 LLVM 结构来修正差异。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs#L153-L181</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="按槽构造  ·  aggregate/construct.rs" ID="ID_decide04f1397" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1397-construct.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>地址路径能退到字节偏移，构造完整值还要确认整体表示。前者成功不能作为后者的凭据。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/construct.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/construct.rs#L62-L81</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="还原字段  ·  aggregate/fields.rs" ID="ID_decide04f1400" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1400-fields.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>字段提取和字段插入必须与构造使用同一张表。能证明下标映射恒等的少数类型才允许省略。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/fields.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/fields.rs#L49-L83</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="计算地址  ·  aggregate/addressing.rs" ID="ID_decide04f1392" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1392-addressing.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>按值取槽与通过指针找地址是两条路径。后者还要保证指令携带的对齐信息不会强于可证明的地址条件。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L65-L76</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="05  指针占 4 还是 8 字节，谁来保住字段位置？" ID="ID_decide05" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-05" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>在短共享指针模式下，直接存放共享地址会缩小某些紧凑结构。编译器在允许的位置用通用指针保存字段，在值的边界换回共享地址。是否能改写，还取决于局部地址会被谁使用。</p>
              <p>一个字节的标签后面接共享内存指针。（同一 NVVM 布局）</p>
              <p>直接存共享指针 → 紧凑步长 5 字节。标签 1 字节，地址 4 字节。若数组寻址的另一端仍按 9 字节移动，第一项起点相同，第二项就开始错位。</p>
              <p>改用通用指针存放 → 紧凑步长 9 字节。标签 1 字节，通用地址 8 字节。持久表示统一后，做共享内存操作前仍要转换回正确的地址空间。</p>
              <p>16 项换成 17 项 → 超过数组展开上限。在标签加单个指针数组的测试里，16 个共享指针能走专门的局部存储路径。17 个不再符合条件。这个数限制编译器展开量，与设备上的线程或硬件容量无关。</p>
              <p>把局部地址传给函数 → 停止这条降低路径。被跟踪的是保存该结构的局部地址。它跨调用、强制转换或分支参数继续传播时，当前分析无法确保所有读写都采用同一份物理布局。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="限定形状  ·  types/packed_shared_shape.rs" ID="ID_decide05f1434" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1434-packed_shared_shape.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先查看类型树能否递归拆开。这个判断只回答是否认识各个组成部分，不能替代大小、展开量和使用位置的核验。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/types/packed_shared_shape.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/packed_shared_shape.rs#L19-L37</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="替换存储类型  ·  convert/target_stable_storage.rs" ID="ID_decide05f1426" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1426-target_stable_storage.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>保留计算所需的类型树，另生成一棵用于存储的类型树。结构本身仍按原先的紧凑或自然方式排列。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/target_stable_storage.rs#L6-L14</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="追踪局部地址  ·  packed_shared_local_storage.rs" ID="ID_decide05f1443" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1443-packed_shared_local_storage.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先在 MIR 中收集编译器拥有的局部分配，沿字段和数组地址传播已知布局。确认全部用途以后再写回转换所需的信息。</p>
                <p>cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/packed_shared_local_storage.rs#L195-L234</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="定位字段  ·  aggregate/carrier_field_addr.rs" ID="ID_decide05f1395" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1395-carrier_field_addr.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>源字段按原始聚合布局解释，真正取地址时使用已确定的存储类型和已证明的对齐。两份信息都不能缺。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_field_addr.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_field_addr.rs#L43-L70</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对数组  ·  aggregate/carrier_array_element_addr.rs" ID="ID_decide05f1394" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1394-carrier_array_element_addr.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>数组索引只给出了第几项，实际跨多少字节由元素的物理表示决定。相邻两个元素比只看第一个更容易暴露问题。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_array_element_addr.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/carrier_array_element_addr.rs#L28-L51</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="06  局部数组一定会占用设备局部内存吗？" ID="ID_decide06" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-06" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先看 MIR 能否把读取改为直接取值，再看优化后的 LLVM 是否还留有可识别的栈槽，最后查询已装载内核。数组的源代码大小、寄存器数和每线程局部帧是三个不同的量。</p>
              <p>从局部数组动态选一项，与直接读原输入作对照。（SM120 驱动实测）</p>
              <p>32 项 → 38 个寄存器，0 字节。32 个 i32 在 IR 中有 128 字节的数组类型，最后没有局部帧。寄存器用量仍高于直接读取。不能从帧为零推断这段逻辑免费。</p>
              <p>64 项 → 38 个寄存器，0 字节。数组翻倍，两个资源数字都没变。只凭声明长度乘以元素宽度，无法预测实际占用。</p>
              <p>128 项 → 40 个寄存器，512 字节。本机该版本开始观察到局部帧。固定取第 17 项仍只有 8 个寄存器且没有局部帧，改成固定下标会改变程序能回答的问题。</p>
              <p>256 项 → 48 个寄存器，1,024 字节。同一个动态下标直接从原输入读取仍得到相同答案。该对照没有测算吞吐，不能据此宣称某个倍数的加速。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="识别多返回值  ·  terminator/helpers.rs" ID="ID_decide06f1225" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1225-helpers.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>某些设备操作一次返回多项，但 Rust 接口希望得到一个数组。导入器必须先适配语义，同时留下恢复原值的线索。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/terminator/helpers.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/helpers.rs#L264-L273</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="限定候选数  ·  ops/aggregate.rs" ID="ID_decide06f949" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/dialect-mir/949-aggregate.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>验证器能检查将要取值的数组、下标类型和结果类型。优化还需要证明下标的范围，并限制展开成本。</p>
                <p>cuda-oxide/crates/dialect-mir/src/ops/aggregate.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/src/ops/aggregate.rs#L1174-L1184</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="证明可替换  ·  forward_compiler_result_bundles.rs" ID="ID_decide06f1471" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-transforms/1471-forward_compiler_result_bundles.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>把一次临时存取替换为原始 SSA 值，需要证明读到的确实是刚构造的结果。动态下标只有少数可识别形式会被接受。</p>
                <p>cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/forward_compiler_result_bundles.rs#L19-L31</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="在 SSA 中选  ·  aggregate/array_extract.rs" ID="ID_decide06f1393" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1393-array_extract.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>候选来自常量下标提取。最后一个可以直接作默认值，前面只需三次相等比较和选择。这个省略依赖无符号余数已经在界内。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/array_extract.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/array_extract.rs#L57-L67</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="保留来源  ·  memory/common.rs" ID="ID_decide06f1410" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1410-common.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先在编译器内部保留来源，再由文本导出器选择可识别的 SSA 名称。来源、对齐和最终占用各有各的证据。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/memory/common.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/common.rs#L151-L165</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="读诊断  ·  local_memory_diagnostic.rs" ID="ID_decide06f816" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/816-local_memory_diagnostic.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>这项诊断只查提交给 llc 前仍有来源标识的栈分配。它不读取最终设备资源属性，也不覆盖后续寄存器分配产生的所有开销。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/local_memory_diagnostic.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/local_memory_diagnostic.rs#L6-L16</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="07  源码没动，为什么还要重编设备代码？" ID="ID_decide07" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-07" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先选能与当前依赖一起使用的后端，再区分后端文件是否变过、设备生成选项是否变过。产物旁的来源记录另回答交付的是哪一份文件。几个判断的输入和失效范围不同。</p>
              <p>固定 Rust 内核文本，每次只换一个条件。（Cargo 与设备编译）</p>
              <p>后端同路径替换 → 全局编译参数变化。测试替换内容后恢复原来的修改时间，长度也相同。编码后的 rustflags 仍改变，设备配置的环境指纹保持原值。</p>
              <p>只改目标架构 → 设备编译标识变化。目标进入设备策略记录。使用相应宏的包将它登记成环境依赖，不需要为每种设备配置重新安装一次后端。</p>
              <p>两套 Git 依赖 → 先停止选择后端。元数据出现多个来源时无法选出唯一匹配的后端。不能取遍历到的第一项或假设较新的版本可混用。</p>
              <p>只换特性顺序 → 规范化后的特性列相同。比较产物旁的记录时，逗号分隔的特性会去空白、排序和去重。这里仅说该列相同，仍要单独查目标、来源与产物内容。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="确定依赖来源  ·  backend_source.rs" ID="ID_decide07f168" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cargo-oxide/168-backend_source.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>取 Cargo 实际解析的包，再据清单位置和 Git 提交还原源码目录。包在清单里写的是分支名还是版本号，不能单独回答实际选中的来源。</p>
                <p>cuda-oxide/crates/cargo-oxide/src/backend_source.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend_source.rs#L154-L186</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="判断可复用  ·  backend.rs" ID="ID_decide07f167" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cargo-oxide/167-backend.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>能确认不匹配和缺乏信息是两种情况。工具链记录缺失时继续比较其他依据，已知要求 Git 提交时则必须能对上记录。</p>
                <p>cuda-oxide/crates/cargo-oxide/src/backend.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L416-L443</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="汇总有效配置  ·  commands/fingerprint.rs" ID="ID_decide07f176" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cargo-oxide/176-fingerprint.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>编译器实际收到的选项才影响这条路径。先把不同来源收敛为最终配置，再按确定顺序记录，避免环境遍历次序制造无效差异。</p>
                <p>cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/fingerprint.rs#L46-L80</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="区分失效范围  ·  commands/codegen_env.rs" ID="ID_decide07f172" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cargo-oxide/172-codegen_env.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>后端是 rustc 实际加载的程序，设备策略只与产生相关设备代码的包有关。两者若都做成全局参数，会扩大普通主机依赖的重编范围。</p>
                <p>cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L415-L428</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="追溯产物  ·  artifact_identity.rs" ID="ID_decide07f166" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cargo-oxide/166-artifact_identity.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>版式中分列实际输出、规范化特性、目标和所选输入。可以追问哪些源码随产物变化，不能用它代替一整份构建环境记录。</p>
                <p>cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/artifact_identity.rs#L31-L57</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="08  关闭自动融合还能看到乘加指令吗？" ID="ID_decide08" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-08" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>先问源代码有没有点名这一次乘加只舍入一次，再看普通表达式能否合并。控制融合与清零次正规数是两件事。相同的两个输入即使都接近 1，抵消后也能看出差别。</p>
              <p>在同一个 GPU 内核中切换普通乘加与显式 FMA。（一次舍入与两次舍入）</p>
              <p>普通乘加关 → 得到正零。先把精确乘积 1 − 2⁻⁴⁶ 舍入到单精度，得到 1。再减去 1 后没有残差。</p>
              <p>普通乘加开 → 得到 −2⁻⁴⁶。这一版实际发生了融合，乘法低位一直保留到加法之后。允许融合不保证所有程序都融合。</p>
              <p>显式乘加关 → 仍得到 −2⁻⁴⁶。关闭普通乘加的自动合并，输入 IR 中明确写出的融合操作仍然生效。需要分两步验证时，应连同表达式本身一起检查。</p>
              <p>次正规数清零 → 两种策略下都为零。取 2⁻¹²⁷ 乘以 2。保留输入能得到正规数 2⁻¹²⁶，而 FTZ 在计算前已清零这个输入。只查最后的舍入解释不了这次差异。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="选择编译策略  ·  api.rs" ID="ID_decide08f724" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/724-api.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>独立 API 分开表达优化等级、乘加融合、循环展开和调试信息。做数值对照，应记录各选项的值和目标架构。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/api.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/api.rs#L115-L141</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="检查环境开关  ·  options.rs" ID="ID_decide08f819" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-codegen/819-options.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>这条环境读取路径检查变量能否作为字符串读取。影响基线实验的陷阱是把字符串 0 当成取消设置。</p>
                <p>cuda-oxide/crates/cuda-oxide-codegen/src/options.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs#L121-L130</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="恢复显式运算  ·  intrinsics/float_math.rs" ID="ID_decide08f1232" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1232-float_math.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>导入器只识别一组已知模板，把它们还原成带类型的数学操作。模板名称和输入输出关系都得匹配。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/float_math.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/float_math.rs#L235-L264</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="标记普通乘加  ·  ops/arithmetic.rs" ID="ID_decide08f1403" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1403-arithmetic.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>允许收缩时只设置 CONTRACT。仅凭这条规则不能推导出可任意重排长归约，也不能假设数值永远有限。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/arithmetic.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/arithmetic.rs#L121-L139</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="区分快速运算  ·  ops/float_math.rs" ID="ID_decide08f1408" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-lower/1408-float_math.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>快速运算从更宽松的初始集合出发，只撤回收缩。这一点解释了关掉乘加融合后归约仍可能出现的次序差异。</p>
                <p>cuda-oxide/crates/mir-lower/src/convert/ops/float_math.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/float_math.rs#L111-L120</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="导出显式乘加  ·  nvvm/numeric.rs" ID="ID_decide08f901" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-oxide-mlir-export/901-numeric.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>这一小组导出规则只承诺特定的乘加组合。未覆盖的舍入和饱和模式要在这里暴露，静默改成最近舍入会改变数值结果。</p>
                <p>cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/numeric.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/nvvm/numeric.rs#L398-L419</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="09  单线程读得宽，整组就读得近吗？" ID="ID_decide09" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-09" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>单线程能否用宽访存看类型、地址与长度。一个 warp 的线程一起触及多少行看各自的地址。用同一内核交换方阵行列的部分位，可以只改变后一个条件。</p>
              <p>把同一批 32 位字原样拷贝，只改谁搬哪一个。（交换方阵的行列位）</p>
              <p>连续 → 1 行，16.6 至 17.4 μs。32 个线程依次搬 32 个字。假定基址对齐，访问落在同一行内，作为本次的参照。</p>
              <p>交换低两位 → 4 行，17.5 至 17.9 μs。32 个字分散到 4 行，每行用到 8 个字。72 个配对里有 49 个比连续慢。这个差异比最分散的情况小得多。</p>
              <p>交换低四位 → 16 行，29.0 至 29.5 μs。每行只有两个字属于当前 warp，其他 warp 可能继续使用余下的字。仅数首个 warp 不足以反推整块的显存流量。</p>
              <p>交换全部五位 → 32 行，66.3 至 66.8 μs。相邻线程间隔 32 个字。每个线程仍各读写一个字，输出数组逐项相同。行数增至 32 倍，实测时间约为 4 倍。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="计算地址跨度  ·  access.rs" ID="ID_decide09f209" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-device/209-access.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先估算每线程能搬几个元素，再用一组明确的偏移算行。前者看元素和宽度，后者还需要知道线程排布。</p>
                <p>cuda-oxide/crates/cuda-device/src/access.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/access.rs#L184-L213</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="验证向量视图  ·  vector.rs" ID="ID_decide09f281" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-device/281-vector.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>视图重解释不会重新分配或补齐数据。长度与起点对齐共同决定能否安全建立新引用。</p>
                <p>cuda-oxide/crates/cuda-device/src/vector.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/vector.rs#L253-L265</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对生成指令  ·  main.rs" ID="ID_decide09f2553" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/others/2553-main.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>示例分别验证编译期形状、运行时视图与 PTX 指令拼法。三种证据各自回答不同问题。</p>
                <p>cuda-oxide/crates/rustc-codegen-cuda/examples/vectorization/src/main.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/vectorization/src/main.rs#L293-L308</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="拆解宽加载  ·  main.rs" ID="ID_decide09f1552" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/others/1552-main.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>两个字段恰好占八字节不保证任意实例的起点都八字节对齐。额外的类型对齐让编译器有条件把它们合读。</p>
                <p>cuda-oxide/crates/rustc-codegen-cuda/examples/aligned_field_loads/src/main.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/aligned_field_loads/src/main.rs#L34-L54</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="核对独占窗口  ·  main.rs" ID="ID_decide09f1556" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/others/1556-main.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>流式版本每线程写一对，热写版本每线程反复更新一小段。为了让同一块缓冲区服务两种情况，主机要按较大跨度分配。</p>
                <p>cuda-oxide/crates/rustc-codegen-cuda/examples/aligned_field_stores/src/main.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/aligned_field_stores/src/main.rs#L82-L111</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
      <node TEXT="10  共享内存转置该补一列还是换地址？" ID="ID_decide10" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/map/decisions.md#step-10" FOLDED="true">
        <richcontent TYPE="NOTE">
          <html>
            <head />
            <body>
              <p>把全局读写保持连续，在共享内存里把行换成列。补列靠步长把各行错开，异或靠地址计算分散各行。进入矩阵指令后，还得让搬运方和使用方描述同一份物理布局。</p>
              <p>让 32 个线程读同一列的 32 个不同字。（按 4 字节一格计算 bank）</p>
              <p>原布局 → 1 个 bank，最多 32 个请求。行步长 32 个字，取模后全部去同一处。32 个不同的字不能当成同地址广播。32 × 32 矩阵用 4096 字节。</p>
              <p>异或三位 → 8 个 bank，各 4 个请求。只把行号的低三位混入列号，同一列有八个落点。长窗口共 72 对观测，67 对快于原布局。</p>
              <p>异或五位 → 32 个 bank，各 1 个请求。把五个行位混入列号。每行仍有 32 个字，物理空间可保持 4096 字节。长窗口有 68 对快于原布局。</p>
              <p>补一列 → 32 个 bank，各 1 个请求。把行步长改成 33，存储开销增加 128 字节。长窗口有 71 对快于原布局，和五位异或之间没有稳定的速度排序。</p>
            </body>
          </html>
        </richcontent>
        <node TEXT="推算冲突  ·  swizzle.rs" ID="ID_decide10f276" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-device/276-swizzle.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>保留作为来源的那组位，两次异或就会抵消。在 32 列的单字矩阵里，低五位是列号，接下来五位是行号。</p>
                <p>cuda-oxide/crates/cuda-device/src/swizzle.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/swizzle.rs#L90-L114</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="对齐读写布局  ·  main.rs" ID="ID_decide10f2471" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/others/2471-main.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>转置交换逻辑坐标，重排把一个逻辑坐标送到物理槽位。生产者与消费者必须使用同一套映射。</p>
                <p>cuda-oxide/crates/rustc-codegen-cuda/examples/swizzle_smem/src/main.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/swizzle_smem/src/main.rs#L36-L49</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="读懂描述符  ·  tcgen05.rs" ID="ID_decide10f277" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/cuda-device/277-tcgen05.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>矩阵读取通过描述符得到地址、两种跨度和重排模式。编码使用压缩字段，必须先保证地址和步长可表示。</p>
                <p>cuda-oxide/crates/cuda-device/src/tcgen05.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/tcgen05.rs#L1028-L1041</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="联查搬运和计算  ·  main.rs" ID="ID_decide10f2031" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/others/2031-main.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>先让主机张量图描述新的复制盒，再调整共享内存上的矩阵读取。减少提交次数与减少搬运字节数要分开统计。</p>
                <p>cuda-oxide/crates/rustc-codegen-cuda/examples/gemm_sol/src/main.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/gemm_sol/src/main.rs#L375-L401</p>
              </body>
            </html>
          </richcontent>
        </node>
        <node TEXT="区分数据和尺度  ·  smem_mma/mod.rs" ID="ID_decide10f1195" LINK="https://github.com/Waye/cuda-rust/blob/study/rust-from-zero/rust-from-zero/cuda-study/walk/packages/mir-importer/1195-mod.rs.md">
          <richcontent TYPE="NOTE">
            <html>
              <head />
              <body>
                <p>识别一份共享张量时同时看元素语义、实际存储、布局和角色。数据和尺度都送给同一矩阵操作，却各有自己的地址计算。</p>
                <p>cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/mod.rs</p>
                <p>https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/smem_mma/mod.rs#L116-L130</p>
              </body>
            </html>
          </richcontent>
        </node>
      </node>
    </node>
  </node>
</map>
