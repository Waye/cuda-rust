# cuda-artifact-finalizer · 同一个编译选择如何送达三套工具

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs) · 362 行 · 11 段 · 19 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同一个浮点选项必须在编译器、链接器和汇编器中保持同一语义。诊断开关应另行传递。　[L300–362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L300-L362)

<details>
<summary>逐段核对原文（11 段）</summary>

## 按源码顺序

**[L1–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L1-L43)**　DebugPolicy 将无调试、行映射和完整调试分开。parse_env_override 对 CUDA_OXIDE_DEBUG 去空白并忽略大小写，统一别名。未知值返回 Option 的 None，明确要求关闭则返回 Some(DebugPolicy::None)。

**[L44–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L44-L90)**　FinalizationOptions 用三个字段表示架构、允许乘加收缩、调试。new 默认允许收缩且无调试。两个 with 方法按值更新，三个 getter 让后续阶段复用而不重新解释环境变量。

**[L91–103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L103)**　nvvm_compile_options 取 compute 目标，显式请求 LTO 和 FMA 策略。完整调试再带 -g 与 -opt=0。只有行号时此阶段不会加同一组参数。

**[L104–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L104-L112)**　nvjitlink_ltoir_options 切换成 sm 目标并附加 -lto，只有请求 PTX 输出时再加 -ptx。后续通用选项保持顺序，便于真正执行和计算缓存身份共用。

**[L113–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L113-L130)**　nvjitlink_ptx_options 不带 -lto。源码注释描述 CUDA 13.3 在 PTX 输入上的 FMA 观察。即便某版本的工具接受参数却未改变代码，保留在调用与摘要里仍能处理未来行为变化。

**[L131–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L131-L153)**　ptxas_options 给独立可执行文件使用 --gpu-name 和 --fmad，调试选项拼法也不同。append_nvjitlink_codegen_options 统一两条库链接路径的 -fma 和调试参数。

**[L154–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L154-L184)**　nvjitlink_diagnostic_options 将诊断单独列出。cubin 的报告请求加 -verbose、-Xptxas=-v 和 -no-cache，让工具真正执行并交回日志。PTX 输出只加第一项。fma_option 将布尔值变为数字开关。

**[L185–209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L185-L209)**　FinalizerOutput 选择目标结果，NamedInput::new 借用名字和载荷。序列本身表达链接顺序，构造时不复制大字节串。

**[L210–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L210-L242)**　别名测试把数字和文本写法逐一对照，另含大小写、空白和无效输入，防止构建驱动与后端各认一套拼法。

**[L243–299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L243-L299)**　顺序测试以 sm_90a 核对 compute 与 sm 之间的切换、输出 PTX 的标志、行号和全调试有何不同。另列三种 ptxas 选择。

**[L300–362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L300-L362)**　诊断参数不能混进两条语义参数列表。将 FMA 同时切换开关，检查编译与两条链接路径各恰有一次目标设置。这只能证实入参，还需看生成的指令。

</details>

<details>
<summary>按函数名查定义（19 项）</summary>

## 直接查定义

[`DebugPolicy::parse_env_override` L34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L34-L41) · [`FinalizationOptions::new` L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L54-L60) · [`FinalizationOptions::with_fma_contraction` L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L64-L67) · [`FinalizationOptions::with_debug_policy` L71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L71-L74) · [`FinalizationOptions::target` L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L77-L79) · [`FinalizationOptions::allow_fma_contraction` L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L82-L84) · [`FinalizationOptions::debug_policy` L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L87-L89) · [`FinalizationOptions::nvvm_compile_options` L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L102) · [`FinalizationOptions::nvjitlink_ltoir_options` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L104-L111) · [`FinalizationOptions::nvjitlink_ptx_options` L125](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L125-L129) · [`FinalizationOptions::ptxas_options` L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L132-L143) · [`FinalizationOptions::append_nvjitlink_codegen_options` L145](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L145-L152) · [`FinalizationOptions::nvjitlink_diagnostic_options` L163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L163-L174) · [`FinalizationOptions::fma_option` L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L176-L182) · [`NamedInput<'a>::new` L205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L205-L207) · [`tests::debug_policy_env_override_accepts_every_alias` L215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L215-L241) · [`tests::option_order_preserves_target_lto_output_fma_and_debug_policy` L244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L244-L298) · [`tests::resource_diagnostics_are_separate_from_semantic_link_options` L301](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L301-L325) · [`tests::fma_policy_is_explicit_in_both_stages` L328](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L328-L361)

</details>
