# Rust 写的设备函数，怎样让另一个 Rust 内核调用

[总览](../map/README.md) · [两套编程模型怎样互调](../map/G.md#g3) · [cuTile 的三层缓存](../map/E.md#e3) · [复现实验](#repro) · [直接调用提供者的三个回调](provider-lab.md)

从 [warp_sum 的五轮异或交换](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L61-L70) 出发。它只接收一个 `f32`，函数里没有数组参数。为什么另一个包能向它交付 `Tile<f32, {[128]}>`，还让第 37 项只得到 32 至 63 之和？

关键是把**每次设备调用看见的片段、一次 Tile 调用处理的形状、实际参与的线程**区分开。`128` 决定逻辑范围。这里的 footprint 是 1，每个线程调用时处理一项。`sync = "warp"` 对应映射 `(4,32,1):(32,1,0)`，第 37 项属于第 1 组的 lane 5。五轮异或距离 16、8、4、2、1，使每个 lane 的覆盖集合依次扩大到 2、4、8、16、32 项。对于输入 0 至 127，第 37 项和同组其余位置都应得到 1,520。整个数组按组得到 496、1,520、2,544、3,568。

**实测结论**　Windows、RTX 5070 Laptop GPU、目标 `sm_120`。固定快照的 [示例说明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L142-L156) 明确提到尚未附带 Oxide → cuTile Rust 的执行测试。这里另写了消费端，走仓库里的两条编译链，对一组 **26,496 个 f32** 逐项用 `to_bits()` 比较，差异为零。另用两份等长库验证“内容已经变化，热启动是否看见变化”，找到了一个[需要保留相同时间戳才能复现的边界](#replace)。

[![一份设备实现从两种打包路径走到 Rust 调用者和实际 GPU](../map/tilelib.svg)](../map/tilelib.svg)

## 三种证据各自说明什么

| 谁在调用 | 实际走的路径 | 本机结果 | 尚未覆盖 |
| --- | --- | --- | --- |
| 示例中的普通 CUDA C++ 调用者 | JSON 生成声明和内核，两个 LTOIR 交给 nvJitLink | 5/5，每项 128 个值 | Tile 声明、目录选择和按 N 实例化 |
| 原有 Tile C++ | nvcc 打开 Tile 和 SIMT 预览，实际链接 .tilelib | 固定调用在两版各 3/3，参数化调用在提供者版 3/3 | Rust 消费端的 DSL 降低与缓存 |
| 外置 cuTile Rust | 宏还原模块，JIT 生成 preview$call，链接 Tile 库、装载并回读 | 以下三行全部逐位一致 | 任意输入、其他架构、所有预览版本 |

| 库与调用 | 一轮的形状 | 两轮逐位比较的项数 | 冷进程的首次调用 | 第二个进程的首次调用 | 两个进程内再发一次 |
| --- | --- | ---: | --- | --- | --- |
| 静态库 × 固定长度 | 9 × 128 × 4 | 9,216 | tileiras 一次 | 磁盘命中一次 | 后端新增 0 次 |
| 提供者 × 固定长度 | 9 × 128 × 4 | 9,216 | tileiras 一次 | 磁盘命中一次 | 后端新增 0 次 |
| 提供者 × 参数化 | 9 × (128 + 256 + 64) | 8,064 | tileiras 一次 | 磁盘命中一次 | 后端新增 0 次 |

一轮固定实验在 9 块中串联 `relu(x) → scale_in_place(r, f) → warp_sum(s)`。回读 r、s、组和与原始 x，验证 inout 的新值不会改掉调用者仍保留的 r。f 循环取 0.25、0.5、0.75、1。参数化实验在一个内核里分别处理三种宽度。第二轮整体改变输入，防止把第一轮留下的值当作新结果。

这 26,496 项按每条路径执行两轮计一次。两次独立建缓存、跨进程复用和 memcheck 重跑不重复计数。两个固定路径每轮 4,608 项，参数化路径每轮 4,032 项。三条路径均单独在 Compute Sanitizer memcheck 下重跑，均为 0 errors。数据是小整数和二进制可精确表示的倍数，普通顺序和树形顺序的参考和在这里都可精确表示。不要把此结论外推到任意浮点归约。

### 为什么把三个名字和两层参数表画出来

| Rust 设备代码 | Tile 调用者认识的名字 | 单次实现的 C 形状，示意 | 返回值在哪里 |
| --- | --- | --- | --- |
| `relu(x) -> f32` | `relu` | `void relu_impl(float x, float *out)` | 新增的 out |
| `scale(&mut x, f)` | `scale_in_place` | `void scale_in_place_impl(float *x, float f)` | 被写回的 x |
| `warp_sum(x) -> f32` | `warp_sum` | `void warp_sum_impl(float x, float *out)` | 新增的 out，整组协同 |
| `relu_any(x) -> f32` | `relu_any<[N]>` | 片段参数同 ReLU，符号按 N 选择 | 本次分别有 N=128、256 |
| `warp_sum_any(x) -> f32` | `warp_sum_any<[N]>` | 片段参数同组和，符号按 N 选择 | 本次 N=64，有两个 warp 的结果 |

普通内核入口接收的是整块缓冲区的地址。进入设备实现时 `x[i]` 是标量值，`&out[i]` 是本线程负责的槽地址。库描述里纯输出也有参数位。cuTile Rust 声明把它写成返回类型，编译器在调用处补出相应实参。C++ 示例显式传入占位 tile。用 [原型生成](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L332-L416)、[Tile C++ 声明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L30-L55) 和 [Rust 调用降低](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L384-L551) 三方交叉检查。

## 跟踪 12 个位置

<a id="i0"></a>

### 01　导出 Rust 函数 · `#[tile_export] · 5 项`

Rust 函数写的是单次调用处理的值。ReLU 接收一个 f32，返回一个 f32。warp_sum 还要求完整 warp 同时参与。负责处理一个 tile 的 128 个元素，是上层把这份工作分给了多次调用。

不要混淆 Rust 的 scale、Tile 公开名 scale_in_place 和链接符号 scale_in_place_impl。三者可用不同名字。

[回到 G31](../map/G.md#g31) · [`relu` L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L46-L48) · [`scale` L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L56-L58) · [`warp_sum` L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L62-L70) · [`relu_any` L76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L76-L78) · [`warp_sum_any` L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L82-L84) · [`expand_tile_export` L406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L406-L688)

<a id="i1"></a>

### 02　保留设备实现 · `NVVM IR → LTOIR`

后端生成 2,973 字节的文本 IR，把五个设备入口的地址保存在 llvm.used。本机在生成阶段用 libNVVM 得到 3,240 字节 LTOIR。可链接的实现必须在外部调用者出现前活下来。

静态版也用这整份载荷。设备代码里找到某个符号，仍不能证明 Tile 的接口已公开它。

[回到 D12](../map/D.md#d12) · [`collect_tile_exports` L1080](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L1080-L1169) · [`write_tile_export_descriptions` L1016](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1016-L1029) · [`rust_ltoir` L286](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L286-L307) · [`check_implementation_symbols` L684](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L684-L753)

<a id="i2"></a>

### 03　写出导出描述 · `.tileexports.json`

五个条目把声明名、符号、形状、访问方向、片段大小和同步政策留给后续工具。relu 的 x 按值传入，函数返回降成最后一个输出指针。inout 已是可写片段，scale 无需再添一个输出指针。

CLI 对照 .ll 的定义，检查链接可见性、void 返回和参数种类。此检查无法单独验证每个线程实际写的地址。

[回到 G32](../map/G.md#g32) · [`validate` L488](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L606) · [`abi_params` L626](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L626-L641) · [`ll_defines` L549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L549-L591) · [`check_implementation_symbols` L684](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L684-L753)

<a id="i3"></a>

### 04　独立验证原生 ABI · `C++ mock · 5 / 5`

按同一份描述生成普通 CUDA 调用者。nvcc 生成 4,708 字节的调用端 LTOIR，再与 Rust 载荷由 nvJitLink 合成 16,570 字节的 cubin。五项各检查 128 个值。

这条旁路没有运行 Tile 内核。它可以帮助区分错误来自设备 ABI，还是来自库目录和 Tile 调用者。

[回到 G32](../map/G.md#g32) · [`run` L138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L138-L199) · [`caller_source` L335](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L335-L416) · [`compile_caller` L461](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L461-L507) · [`check_export` L576](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L576-L646)

<a id="i4"></a>

### 05　静态打包 · `3 项 · 4,199 B`

已知 N=128 的 relu、scale_in_place 和 warp_sum 进入 259 字节接口与 556 字节目录。实现片段映射和 3,240 字节的设备代码都能提前准备。

relu_any 和 warp_sum_any 要等调用处给出 N。静态方式略去它们，只有参数化项的库还会显式报错。

[回到 G34](../map/G.md#g34) · [`from_descriptions` L420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L420-L454) · [`export` L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L64-L73) · [`fragmap` L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L216) · [`create_tile_lib_command` L794](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L794-L807)

<a id="i5"></a>

### 06　构建提供者 · `5 项 · 666,112 B`

用 408 字节的接口和含 IR 与描述的 665,600 字节宿主 DLL 打包。调用处给出 N 后，回调向汇编器提交目录，再按被选择的符号批量编译。DLL 在编译器进程里运行。另用驱动直接调用评分回调，三个候选都被改写为 0 分，两个相同请求共用一份代码。

本机 Cargo 成功产出 DLL，但 CLI 硬编码了 .so。本次显式交给汇编器实际的 DLL，未改上游。967 字节总目录也被写出，却没有作为该包的输入。

[回到 G34](../map/G.md#g34) · [`build_provider` L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L101-L219) · [`provider_tile_lib_command` L812](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L812-L825) · [`entry` L67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L67-L152) · [`provide_impls` L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L202-L306) · [`filter_and_rank` L308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L308-L368) · [`instantiate` L370](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L370-L432) · [`instantiate_calls` L451](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L451-L624) · [`build` L45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L45-L120) · [`with_wrappers` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L44-L76)

<a id="i6"></a>

### 07　选一个可链接的库 · `TileLibrarySpec`

一份配置可包含路径、依赖文件、影响生成代码的设置。本机使用独立目录保存静态版和提供者版。对固定调用可以任取一版，对参数化调用需要后者。

设置参与 JIT 身份，不能指望 setting() 自动改变提供者进程的环境。开发中替换文件要让缓存观察到变化。

[回到 E31](../map/E.md#e31) · [`new` L52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L52-L58) · [`dependency` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L63-L66) · [`setting` L71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L71-L74) · [`resolve_tile_libraries` L247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308) · [`link` L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347)

<a id="i7"></a>

### 08　声明外部调用 · `#[cutile::foreign]`

cuTile Rust 内核通过 unsafe 声明约定名称、类型、形状和方向。relu 的纯输出用返回类型表达。scale_in_place 的第一个值标 inout，新结果与调用者保留的旧值可以同时使用。

同名并非兼容。把 128 项的 relu 声明成 64 项，rustc 可接受，两端合到一起时汇编器拒绝第 0 个操作数。

[回到 G33](../map/G.md#g33) · [`from_item_fn` L139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L139-L198) · [`implicit_out_results` L208](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L208-L210) · [`check_written_results` L225](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L225-L254) · [`rustc_stub` L260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/foreign_decl.rs#L260-L278) · [`inout_calls_leave_the_callers_tile_unchanged` L1113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L1113-L1146)

<a id="i8"></a>

### 09　还原结果和顺序 · `preview$call · token`

调用者补足缺省的纯输出槽，为实际操作数选择类型和常量。令牌承接先前的读写依赖，并把未知外部副作用传到后续操作。Rust 侧拿到新值后，可同时保存初值、ReLU 和缩放结果。

令牌约束执行顺序。外部设备代码能否履行访问和同步约定，还需要结合声明、实现和实测来判断。

[回到 G33](../map/G.md#g33) · [`compile_foreign_call` L384](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L384-L551) · [`foreign_call_token` L558](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L558-L579) · [`join_ffi_token_into_views` L670](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L670-L695) · [`publish_ffi_token` L700](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L700-L711) · [`zero_tile` L778](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L778-L798)

<a id="i9"></a>

### 10　选择调用实例 · `128 · 256 · 64`

额外的 Rust 消费端在同一内核里调用两种 relu_any 和一种 warp_sum_any。每个张量的总长度不同，分区后都是 9 块。实际调用时同时选择形状和外部常量。

固定实验串联三步。参数化实验则为三种尺寸准备独立输入输出。两种实验不能仅凭回读元素数比较性能。

[回到 E24](../map/E.md#e24) · [`foreign_call_generic_vars` L49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L49-L87) · [`foreign_tile_type` L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L135-L179) · [`foreign_const_arg` L341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/compile_foreign.rs#L341-L380) · [`relu_any` L76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L76-L78) · [`warp_sum_any` L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L82-L84)

<a id="i10"></a>

### 11　按需链接 · `tileiras · 13.5`

有外部调用才把配置的库交给汇编器。提供者版根据调用点生成候选目录，随后实例化所选符号。相同的固定内核，两个库各有自己的持久化缓存键，最终得到的两份设备二进制逐字节相同。

这次相同只说明这两个实现对这份输入产生同一结果。编译前仍须按不同输入建键，不能预先假设提供者的行为永远不变。

[回到 E34](../map/E.md#e34) · [`link` L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347) · [`filter_and_rank` L308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L308-L368) · [`instantiate` L370](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L370-L432) · [`instantiate_calls` L451](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L451-L624) · [`encode_entry` L824](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L824-L850) · [`decode_entry` L856](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L856-L894)

<a id="i11"></a>

### 12　读回每个位置 · `RTX 5070 Laptop · sm_120`

两种固定路径各比较 9,216 项，参数化路径比较 8,064 项。一组共 26,496 个 f32 按位核对。两个入口的 SASS 各有五条 SHFL.BFLY，匹配五轮异或交换。

完整 cubin 里各有 15 条这类指令，其他设备函数也保留了副本。要先按函数边界定位，不能把全文计数直接当作一次求和的执行次数。

[回到 H31](../map/H.md#h31) · [`warp_sum` L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L62-L70) · [`host_model` L527](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L527-L572) · [`check_export` L576](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L576-L646) · [`compile_for_launch_site` L1132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252)

## 提供者在什么时候被调用

Windows 这次先在命令行看到 `the provider build left no …libtilelib_relu_provider.so`。[后半段构建](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L188-L219) 显示 Cargo 执行和检查输出名是两个步骤。实际生成的 MSVC cdylib 为 `tilelib_relu_provider.dll`。这里保留 CLI 失败的事实，直接给 `tileiras` 传入 **真实 DLL 文件名** 后成功打包。[构建脚本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L36-L76) 在未指定头文件目录时用了仓库自带绑定。

下表来自编译 **Tile C++ 消费者** 时启用 `OXIDE_TILE_PROVIDER_LOG=1` 的回调记录。该次 provider 报出 ABI 0.0.1、目标 `sm_120a`、每个 CTA 四个 worker warp。CLI 的请求目标为 `sm_120`。Rust 消费端用回读和缓存验证，表中回调字节数不当作它单独报告的数值。

| 调用批次 | 实现名 | 目录字节 | 回调的 scope 数值 |
| --- | --- | ---: | ---: |
| 固定 | `relu_impl` | 286 | 1 |
| 固定 | `scale_in_place_impl` | 306 | 1 |
| 固定 | `warp_sum_impl` | 290 | 2 |
| 参数化 | `relu_any_impl__N128` | 311 | 1 |
| 参数化 | `relu_any_impl__N256` | 311 | 1 |
| 参数化 | `warp_sum_any_impl__N64` | 327 | 2 |

固定批次 2,973 字节 NVVM IR 生成 3,536 字节 LTOIR。参数化批次加了按名称转发的包装，3,638 字节 IR 生成 3,876 字节 LTOIR。相同 relu_any 两次拿到各 311 字节的目录，随后请求的符号不同。先给候选描述，等选择完成再生成具体代码，可以不为从未请求过的 N 预置实现。本次回调是编译阶段的 CPU 工作，没有在每个 GPU 线程中加载 DLL。

<a id="probes"></a>
## 十四个编译对照

按顺序在同一个进程用 `api::meta` 和 `.compile()` 做对照。失败用例止于编译，没有把不匹配的参数提交到 GPU。“累计安装”取 `jit_compile_count()` 增量，衡量成功安装了多少内核。它不能单独区分后端编译与持久化命中。

| 序号 | 变动 | 编译 | 观测 | 累计安装 |
| ---: | --- | --- | --- | ---: |
| 1 | 不提供库 | 拒绝 | link 列出 relu | 0 |
| 2 | 给出不存在的库 | 拒绝 | 解析必要的文件时失败 | 0 |
| 3 | 添加库后重设整份选项 | 拒绝 | 原库被移除 | 0 |
| 4 | 两份配置同键异值 | 拒绝 | 归并时报冲突 | 0 |
| 5 | 缺声明的依赖文件 | 拒绝 | 错误指向依赖项 | 0 |
| 6 | 64 项调用 128 项声明 | 拒绝 | 汇编器检查操作数 0 | 0 |
| 7 | 向静态库请求 relu_any | 拒绝 | 汇编阶段失败，工具只报通用错误 | 0 |
| 8 | 无外部调用但给出缺失库 | 通过 | 无需链接 | 1 |
| 9 | 正常固定调用 | 通过 | 首次安装 fixed | 2 |
| 10 | 同库配置两次 | 通过 | 去重复用 | 2 |
| 11 | 路径夹带点目录 | 通过 | 归一后复用 | 2 |
| 12 | 附加 mode=1 | 通过 | 新键，不把设置传给汇编器 | 3 |
| 13 | 改成 mode=2 | 通过 | 再次得到新键 | 4 |
| 14 | 向 provider 请求 relu_any | 通过 | 参数化成功 | 5 |

第 6 项的具体诊断为 `operand type mismatch at index 0`。第 7 项工具只报 `failed to compile Tile IR program`。结合静态接口里确实没有 relu_any，以及第 14 项改用提供者成功，可以定位到库选择。这里没有把推断写成汇编器原话。

## 同一机器码为何还能占用两个缓存键

[磁盘条目格式](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/jit_cache.rs#L824-L893) 在 cubin 前还有 96 字节定长头、GPU 名和汇编器指纹。这个环境两段字符串分别为 6、275 字节。检查长度和载荷校验后从偏移 377 取出 ELF，才能交给 `cuobjdump --dump-sass`。直接查整个缓存文件时工具报告找不到设备代码。

| 入口 | 本组相同载荷的文件数 | 缓存文件字节 | ELF 字节 | 入口内 SHFL.BFLY | 整个映像内 | 载荷 SHA-256 前 12 位 |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| fixed_entry | 2 | 87,865 | 87,488 | 5 | 15 | `c8f3f7c95c9c` |
| param_entry | 1 | 90,881 | 90,504 | 5 | 15 | `a4ce36768fd4` |

两份固定内核的完整 ELF 逐字节相同。缓存键还记录库路径与内容等输入，编译前不能预测这两份输入最终会产生同一个 ELF。这组库的路径和内容均不同，不单凭这组结果断言哪一项足以改变键。第 10、11 项测试的是同一文件的重复及等价路径。这里统计的是静态指令数，不能据此推算动态执行次数或性能。

### 把同一个参数化内核独立编译六次

为了把同一键下的重用与每次重新编译区分开，固定可执行文件、输入公式、目标、提供者路径和编译选项，启动六个进程，每次使用新建的空缓存目录。以下各条目的缓存文件名与头部字节码摘要相同。记录的是本机 debug 构建、优化级别 0 的现象。

| 载荷摘要前 12 位 | 第几次 | 第一条 SHFL.BFLY 偏移 | BSSY.RECONVERGENT | BSYNC.RECONVERGENT | WARPSYNC.ALL | BAR.SYNC.DEFER_BLOCKING | SHFL.BFLY |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: |
| `954c3833d555` | 1、5、6 | 0x11d0 | 1 | 1 | 10 | 7 | 5 |
| `a4ce36768fd4` | 2、3、4 | 0x11e0 | 2 | 2 | 9 | 6 | 5 |

两个版本长度都是 90,504 字节。比较六个函数的反汇编，差别落在 param_entry，两份载荷里的其他五个设备函数逐段相同。以偏移 0x0de0 为例，一版是带谓词的分支，另一版是 BSSY.RECONVERGENT。六次回读都通过。这里能说明同一请求可能得到两份不同的机器码，尚未隔离差异具体由哪一步产生，也不能据此比较执行速度。附带脚本默认复用同一个缓存。若要重复这个对照，把参数化运行的第三个参数逐次换成新的目录，每轮把该目录交给 entry.py 即可。

<a id="replace"></a>
## 两个文件同名、等长，还保留相同修改时间

[![十轮逐项换库、回读和重新查键](../map/swap.svg)](../map/swap.svg)

**实验问题**　连续启动经过同一个宏生成的入口，库重建后能否继续复用之前的解析？通常修改时间会变化。为了分离时间和内容的作用，实验只在私有目录中更换副本。两份 .tilelib 都是 4,199 字节。P 使用原始 IR，文件与默认静态打包结果逐字节相同。N 只把 IR 中两处 ReLU 比较由 `fcmp ogt` 改成 `fcmp olt` 后重新编译和打包，不改 ABI 或原仓库。实验仅调用固定的 relu。

输入 −64 到 63。P 保留正数，N 保留负数。两种参考向量恰有 127 项不同。每轮替换后先回读文件核对，再调用内核、回读 GPU 的 128 项，**最后**另行调用 `l1_cache_key()`，用结构相等性识别 P 或 N。这个查询会参与文件解析，所以表中顺序也是实验条件。未启用持久缓存。

| 轮次 | 条件 | 修改时间代号 | 磁盘 | GPU 实际 | 差异项 | 重新取键 | 新安装 |
| ---: | --- | :---: | :---: | :---: | ---: | :---: | ---: |
| 1 | [初次安装正半轴](#swap0) | A | P | P | 0 | P | 1 |
| 2 | [正常切换负半轴](#swap1) | B | N | N | 0 | N | 1 |
| 3 | [切回已安装实现](#swap2) | C | P | P | 0 | P | 0 |
| 4 | [等长替换且保留旧时间](#swap3) | C | N | P | **127** | P | 0 |
| 5 | [仅推进默认库世代](#swap4) | C | N | P | **127** | P | 0 |
| 6 | [只更改旧时间](#swap5) | D | N | N | 0 | N | 0 |
| 7 | [另起一组新时间](#swap6) | E | P | P | 0 | P | 0 |
| 8 | [等长替换且保留新时间](#swap7) | E | N | P | **127** | N | 0 |
| 9 | [再推进一次世代](#swap8) | E | N | N | 0 | N | 0 |
| 10 | [正常收尾](#swap9) | F | N | N | 0 | N | 0 |

A、B、C、D、F 是预设相隔一分钟的旧时间，E 是第 7 轮开始时记录的新时间。三次进程的第 7 至 9 轮都在两秒内完成，测到的最大时长为 5 毫秒。前两个进程正常运行，第三个在 memcheck 下运行，十行结果相同。首次带检测的试跑曾在起始处就记下新时间，冷启动跨过了两秒窗口，第 9 轮仍执行 P。修订版在第 7 轮单独取时间并断言年龄，避免把两组条件混在一起。

**为什么第 4 和第 8 轮都执行 P，另查键却不同**

1. [LaunchSite::get](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L545) 先问上次的快照能否继续用。[非 Unix 分支](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L152-L169) 只有长度和修改时间，没有 Unix 分支的 inode 与 ctime。替换动作在这两个字段上不可见，两次热启动都可能直接拿旧函数。
2. [hash_file](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235) 还有独立的复用表。文件足够旧时才把摘要放进去。第 4 轮用旧戳，另查键仍认成 P。第 8 轮的新戳尚未缓存摘要，重新解析读到了 N。问题发生在是否重新读取文件的判断上。
3. [重新设置空默认列表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L87-L91) 会推进世代，使启动点失效。第 5 轮这样做，仍拿回旧 P。第 9 轮重新计算后得到正确的 N。若只测时间自然变化时的换库，两个分支都不会显现。
4. [仓库原有换库用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L780-L833) 另测正常重建。这里的结论限于固定快照、Windows 这台机器及上述元数据条件。部署时可把每个构建放到独立且不再覆盖的路径，让启动配置明确随版本切换。依赖文件也应纳入 TileLibrarySpec。

<a id="swap0"></a>

**第 1 轮 · 初次安装正半轴**　首次放入 A 时刻的旧文件。GPU 保留正数，独立求得的完整键记为 P。后续实验的进程内缓存不会主动清空。　[`of` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L153-L170) · [`settled` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184) · [`_specialization_from_context` L383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433)

<a id="swap1"></a>

**第 2 轮 · 正常切换负半轴**　文件仍为 4,199 字节。修改时间变为 B，启动点察觉变化，进程内首次得到键 N 并安装负半轴实现。　[`unchanged` L440](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L440-L442) · [`get` L521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546) · [`compile_for_launch_site` L1132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252)

<a id="swap2"></a>

**第 3 轮 · 切回已安装实现**　时刻变为 C，内容切回正半轴。重新取键后可从进程缓存拿回 P。这次不需要再运行 tileiras。　[`_specialization_from_context` L383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433) · [`get` L521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546) · [`compile_for_launch_site` L1132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252)

<a id="swap3"></a>

**第 4 轮 · 等长替换且保留旧时间**　磁盘已经是负半轴版本，长度和修改时间仍与上一行相同。启动点直接沿用正半轴实现。显式再求键也得到 P。　[`of` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L153-L170) · [`hash_file` L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235) · [`get` L521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546)

<a id="swap4"></a>

**第 5 轮 · 仅推进默认库世代**　把默认列表从空重新设置为空，世代改变，启动点必须重查。旧文件符合至少两秒的稳定条件，路径与戳命中摘要表，依然得到 P。　[`set_default_tile_libraries` L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L87-L91) · [`default_tile_libraries_generation` L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L111-L113) · [`settled` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184) · [`hash_file` L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235)

<a id="swap5"></a>

**第 6 轮 · 只更改旧时间**　内容仍为负半轴。写入时间 D 后，两个快照都观察到变化。取回已装入的 N，不需要重编就能恢复正确输出。　[`hash_file` L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235) · [`unchanged` L440](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L440-L442) · [`compile_for_launch_site` L1132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1132-L1252)

<a id="swap6"></a>

**第 7 轮 · 另起一组新时间**　写入正半轴版本，使用此刻的时间 E。文件尚未稳定，不把新摘要追加进复用表。对照组读取的是已有的正半轴内核。　[`settled` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184) · [`hash_file` L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235) · [`get` L521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546)

<a id="swap7"></a>

**第 8 轮 · 等长替换且保留新时间**　磁盘已经是负半轴版本，保留时间 E。热启动点执行了 P，单独查询 L1 键却是 N。说明最近一次启动的快速判断比重新取完整键更早。　[`of` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L153-L170) · [`unchanged` L376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L376-L380) · [`unchanged` L440](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L440-L442) · [`get` L521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546)

<a id="swap8"></a>

**第 9 轮 · 再推进一次世代**　保留新时间并迫使启动点重新解析。此组在两秒内完成，重新读文件后得到 N，GPU 也恢复执行负半轴实现。　[`set_default_tile_libraries` L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L87-L91) · [`settled` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184) · [`hash_file` L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235) · [`_specialization_from_context` L383](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L383-L433)

<a id="swap9"></a>

**第 10 轮 · 正常收尾**　改用时间 F，负半轴数据不变，再次得到 N。正式部署可以把两个构建放在不同且不再修改的路径，避免让同一路径承担两种身份。　[`resolve_tile_libraries` L247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308) · [`tile_libraries_digest` L351](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L351-L366) · [`get` L521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L521-L546)

<a id="repro"></a>
## 在 Windows 上复现

本机 CUDA 13.0 的原生命令第一次在 `cudafe++` 返回 0xC0000005。保留其输出的 Rust 设备代码与宿主验证器，切换工具和 MSVC 后重新跑通了 5 项。因为同时更换两个条件，不能从中单独归因。宿主绑定和静态 LTOIR 生成使用原有的 CUDA 13.0 环境。Tile 编译与打包使用 [NVIDIA 13.5.1 再分发清单](https://developer.download.nvidia.com/compute/cuda/redist/redistrib_13.5.1.json)中的 Windows x86_64 组件，在独立目录核对下载摘要后解压。nvcc、tileiras、libNVVM、nvJitLink 为 13.5.79，同目录还有 cuda_crt、cuda_cudart、cccl。只改子进程环境。已有可用 CUDA 13.5 工具链时可使用它自己的目录。

**[下载已跑通的实验源码包](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/walk/tilelib-sources.zip)**　解压后复现目录与 `cuda-rust` 仓库同级。`tile-lab` 是消费者，`interop` 保存两种库和测试材料。下面示例用编译好的 cargo-oxide、后端及示例，工具准备见 [示例命令](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/README.md#L68-L109)。需要能正常构建 Oxide 的固定工具链和 cuTile 的 Rust 工具链。使用干净的实验检出，示例每次重建会清理自己的生成物。运行日志路径和缓存键因电脑而异。源码包只含脚本和文本源文件。下面列出的 8 个文件与单独目录复跑时的副本逐一核对过，二进制、工具包和测试缓存未提交。

先保存下方七个源文件与脚本，使用 PowerShell 7 单独进程调用。`$toolkit` 指向含 `bin/tileiras.exe` 的 13.5 根目录，`$cc1`、`$cc2` 分别是第一阶段与 Tile 阶段的 cl.exe 完整路径。本机分别用 MSVC 14.30.30705、14.52.37025。运行前已有 13.0 编译环境、可用的 libclang、libffi、cuobjdump 与 compute-sanitizer。脚本只对本例已确认的 DLL 命名差异做显式处理，其他失败终止。每次复现使用新的空实验目录。

```powershell
pwsh -NoProfile -File ./lab-i.ps1 -Cuda135 $toolkit -HostCompiler $cc1 -TileCompiler $cc2
```

<details>
<summary>lab-i.ps1</summary>

```powershell
param(
  [Parameter(Mandatory)][string]$Cuda135,
  [Parameter(Mandatory)][string]$HostCompiler,
  [Parameter(Mandatory)][string]$TileCompiler
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$root = $PSScriptRoot
$ox = (Resolve-Path -LiteralPath "$root/../cuda-rust/cuda-oxide").Path
$ex = "$ox/crates/rustc-codegen-cuda/examples/tilelib_relu"
$env:CUTILE_TILEIRAS_PATH = (Resolve-Path -LiteralPath "$Cuda135/bin/tileiras.exe").Path
$env:NVCC_CCBIN = $HostCompiler
$oldpath = $env:PATH
$env:PATH = (Split-Path $HostCompiler) + ';' + $oldpath
$env:CUTILE_JIT_CACHE = $null
$env:OXIDE_TILE_PROVIDER_LOG = '1'
$env:CARGO_BUILD_JOBS = '4'
$env:CARGO_TARGET_DIR = $null
$env:CUDA_OXIDE_BACKEND = $null
$env:RUSTUP_TOOLCHAIN = $null
$env:RUSTC_BOOTSTRAP = $null
function Assert-ProgramSucceeded {
  if ($LASTEXITCODE) { throw "exit $LASTEXITCODE" }
}
function Save-TileArtifacts([string]$dst) {
  New-Item -ItemType Directory -Path $dst | Out-Null
  Get-ChildItem -Path "$ex/tilelib_relu.*" -File |
    ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $dst }
}
Push-Location $ox
try {
  $cli = "$ox/target/debug/cargo-oxide.exe"
  & $cli oxide build tilelib_relu --emit-nvvm-ir --arch sm_120
  Assert-ProgramSucceeded
  & $cli oxide tilelib tilelib_relu --arch sm_120 --print
  Assert-ProgramSucceeded
  Save-TileArtifacts "$root/interop/static13"
  $pdir = "$root/interop/dynamic13"
  $dll = "$ex/target/oxide-provider/tilelib_relu/target/release/tilelib_relu_provider.dll"
  $report = & $cli oxide tilelib tilelib_relu --arch sm_120 --provider 2>&1
  $status = $LASTEXITCODE
  $report | ForEach-Object { Write-Output "$_" }
  if ($status -ne 0 -and
      ("$report" -notmatch 'provider build left no .*libtilelib_relu_provider\.so' -or
       !(Test-Path -LiteralPath $dll -PathType Leaf))) {
    throw "unexpected provider error $status"
  }
  Save-TileArtifacts $pdir
  Copy-Item -LiteralPath $dll -Destination $pdir
  & $env:CUTILE_TILEIRAS_PATH --preview-create-tile-lib "--preview-interface=$pdir/tilelib_relu.iface.tilebc" "--preview-implementation=$pdir/tilelib_relu_provider.dll" -o "$pdir/tilelib_relu.tilelib"
  Assert-ProgramSucceeded
} finally { Pop-Location }
Push-Location "$root/tile-lab"
try {
  cargo +1.98.0 build --bins
  Assert-ProgramSucceeded
} finally { Pop-Location }
Push-Location "$root/interop"
try {
  cargo +1.98.0 run --manifest-path variant/Cargo.toml
  Assert-ProgramSucceeded
  $env:CUDA_PATH = $Cuda135
  $env:CUDA_TOOLKIT_PATH = $Cuda135
  $env:NVCC_CCBIN = $TileCompiler
  $env:PATH = (Split-Path $TileCompiler) + ";$Cuda135/bin;$Cuda135/nvvm/bin/x64;$Cuda135/bin/x64;" + $oldpath
  & "$ex/target/release/tilelib_relu.exe"
  Assert-ProgramSucceeded
  $env:OXIDE_TILEBC_TILEIRDISASM = "$Cuda135/bin/tileirdisasm.exe"
  $env:OXIDE_TILEBC_BYTECODE_VERSION = "13.5"
  foreach ($a in 'static13','dynamic13') {
    Push-Location $a
    try {
      foreach ($f in Get-ChildItem -File -Filter '*.tilebc') {
        & $env:OXIDE_TILEBC_TILEIRDISASM --preview=simt $f.FullName
        Assert-ProgramSucceeded
      }
      $examples = @('tile_caller')
      if ($a -eq 'dynamic13') { $examples += 'tile_caller_parametric' }
      foreach ($name in $examples) {
        & "$Cuda135/bin/nvcc.exe" --enable-tile --tile-preview simt '-Xtileiras=-l=tilelib_relu.tilelib' '-std=c++20' '-arch=sm_120' -o "$name.exe" "$ex/cpp/$name.cu"
        Assert-ProgramSucceeded
        & ".\$name.exe"
        Assert-ProgramSucceeded
      }
    } finally { Pop-Location }
  }
  $bin = "$root/tile-lab/target/debug"
  $env:CUTILE_JIT_TIMING = '1'
  foreach ($sample in 'static13 fixed','dynamic13 fixed','dynamic13 param') {
    $parts = $sample.Split(' ')
    foreach ($i in 1..2) {
      & "$bin/interop.exe" @parts cache
      Assert-ProgramSucceeded
    }
    compute-sanitizer --tool memcheck --error-exitcode 77 --target-processes application-only "$bin/interop.exe" @parts
    Assert-ProgramSucceeded
  }
  & "$bin/contracts.exe"
  Assert-ProgramSucceeded
  foreach ($i in 1..2) {
    & "$bin/swap.exe" "trial-$i"
    Assert-ProgramSucceeded
  }
  compute-sanitizer --tool memcheck --error-exitcode 77 --target-processes application-only "$bin/swap.exe" trial-memcheck
  Assert-ProgramSucceeded
  python -X utf8 entry.py cache
  Assert-ProgramSucceeded
} finally { Pop-Location }
```

</details>

### 外置小程序

把下列源码按折叠标题保存在复现目录中。入口均为外置样例。只有独立进程实验可以像这里这样重设进程默认库。真实软件应协调默认项的所有使用者。

<details>
<summary>tile-lab/Cargo.toml</summary>

```toml
[workspace]
[package]
name = "tile_view_probe"
version = "0.1.0"
edition = "2021"
[dependencies]
cutile = { path = "../../cuda-rust/cutile-rs/cutile" }
```

</details>

<details>
<summary>tile-lab/src/bin/interop.rs</summary>

```rust
use cutile::{
    jit_cache::{self, FileSystemJitStore},
    prelude::*,
    tile_kernel::{jit_compile_count, CompileOptions, TileLibrarySpec},
};
use std::path::PathBuf;

#[cutile::module]
mod bridge {
    use cutile::core::*;

    #[cutile::foreign]
    pub unsafe fn relu(x: Tile<f32, { [128] }>) -> Tile<f32, { [128] }>;
    #[cutile::foreign]
    pub unsafe fn scale_in_place(
        #[inout] x: Tile<f32, { [128] }>,
        factor: Tile<f32, { [128] }>,
    ) -> Tile<f32, { [128] }>;
    #[cutile::foreign]
    pub unsafe fn warp_sum(x: Tile<f32, { [128] }>) -> Tile<f32, { [128] }>;
    #[cutile::foreign]
    pub unsafe fn relu_any<const N: i32>(x: Tile<f32, { [N] }>) -> Tile<f32, { [N] }>;
    #[cutile::foreign]
    pub unsafe fn warp_sum_any<const N: i32>(x: Tile<f32, { [N] }>) -> Tile<f32, { [N] }>;

    #[cutile::entry()]
    fn fixed(
        a: &mut Tensor<f32, { [128] }>,
        b: &mut Tensor<f32, { [128] }>,
        c: &mut Tensor<f32, { [128] }>,
        d: &mut Tensor<f32, { [128] }>,
    ) {
        let x = a.load();
        let f = b.load();
        let r = unsafe { relu(x) };
        let s = unsafe { scale_in_place(r, f) };
        let w = unsafe { warp_sum(s) };
        a.store(r);
        b.store(s);
        c.store(w);
        d.store(x);
    }

    #[cutile::entry()]
    fn param(
        a: &mut Tensor<f32, { [128] }>,
        b: &mut Tensor<f32, { [256] }>,
        c: &mut Tensor<f32, { [64] }>,
    ) {
        let ta = a.load();
        a.store(unsafe { relu_any::<128>(ta) });
        let tb = b.load();
        b.store(unsafe { relu_any::<256>(tb) });
        let tc = c.load();
        c.store(unsafe { warp_sum_any::<64>(tc) });
    }
}

fn counts() -> [u64; 3] {
    [
        jit_compile_count(),
        jit_cache::jit_backend_compile_count(),
        jit_cache::jit_disk_hit_count(),
    ]
}
fn check(tag: &str, p: Partition<Tensor<f32>>, want: &[f32]) {
    let got: Vec<f32> = p.unpartition().to_host_vec().sync().unwrap();
    assert_eq!(got.len(), want.len());
    for (i, (x, y)) in got.iter().zip(want).enumerate() {
        assert_eq!(x.to_bits(), y.to_bits(), "{tag}[{i}] got {x}, expected {y}");
    }
    println!(
        "PASS {tag} {} {} {} {}",
        got.len(),
        got[0],
        got[31],
        got[got.len() - 1]
    );
}
fn put(v: &[f32], n: usize) -> Partition<Tensor<f32>> {
    api::copy_host_vec_to_device(&Arc::new(v.to_vec()))
        .sync()
        .unwrap()
        .partition([n])
}
fn relu(x: f32) -> f32 {
    if x > 0.0 {
        x
    } else {
        0.0
    }
}
fn sum32(x: &[f32]) -> Vec<f32> {
    x.chunks_exact(32)
        .flat_map(|v| [v.iter().sum::<f32>(); 32])
        .collect()
}

fn run() {
    let args = std::env::args().collect::<Vec<_>>();
    let file = PathBuf::from(&args[1]).join("tilelib_relu.tilelib");
    let lib = TileLibrarySpec::new(file);
    let options = CompileOptions::new().tile_library(lib);
    if let Some(cache) = args.get(3) {
        jit_cache::enable(Arc::new(FileSystemJitStore::new(cache).unwrap()));
    }
    for round in 0..2 {
        let blocks = 9;
        let x: Vec<f32> = (0..blocks * 256)
            .map(|i| ((i * 37 + round) % 257) as f32 - 128.)
            .collect();
        let before = counts();
        if args.get(2).map(|a| a.as_str()) == Some("param") {
            let a = &x[..blocks * 128];
            let c = &x[..blocks * 64];
            let (r, s, w) = bridge::param(put(a, 128), put(&x, 256), put(c, 64))
                .compile_options(options.clone())
                .sync()
                .unwrap();
            check(
                "relu_any128",
                r,
                &a.iter().copied().map(relu).collect::<Vec<_>>(),
            );
            check(
                "relu_any256",
                s,
                &x.iter().copied().map(relu).collect::<Vec<_>>(),
            );
            check("warp_sum_any64", w, &sum32(c));
        } else {
            let a = &x[..blocks * 128];
            let f: Vec<f32> = (0..a.len()).map(|i| ((i % 4) + 1) as f32 * 0.25).collect();
            let z = vec![-7.; a.len()];
            let (r, s, w, t) = bridge::fixed(put(a, 128), put(&f, 128), put(&z, 128), put(&z, 128))
                .compile_options(options.clone())
                .sync()
                .unwrap();
            let y: Vec<_> = a.iter().copied().map(relu).collect();
            let u: Vec<_> = y.iter().zip(&f).map(|(v, k)| v * k).collect();
            check("relu", r, &y);
            check("scale_in_place", s, &u);
            check("warp_sum", w, &sum32(&u));
            check("original", t, a);
        }
        let after = counts();
        let delta: [u64; 3] = std::array::from_fn(|i| after[i] - before[i]);
        println!("JIT {round} {} {} {}", delta[0], delta[1], delta[2]);
    }
}
fn main() {
    std::thread::Builder::new()
        .stack_size(32 << 20)
        .spawn(run)
        .unwrap()
        .join()
        .unwrap();
}
```

</details>

<details>
<summary>tile-lab/src/bin/contracts.rs</summary>

```rust
use cutile::{
    prelude::*,
    tile_kernel::{jit_compile_count, CompileOptions, TileLibrarySpec},
};

#[cutile::module]
mod decl {
    use cutile::core::*;
    #[cutile::foreign]
    pub unsafe fn relu(x: Tile<f32, { [128] }>) -> Tile<f32, { [128] }>;
    #[cutile::foreign(name = "relu")]
    pub unsafe fn bad_width(x: Tile<f32, { [64] }>) -> Tile<f32, { [64] }>;
    #[cutile::foreign]
    pub unsafe fn relu_any<const N: i32>(x: Tile<f32, { [N] }>) -> Tile<f32, { [N] }>;
    #[cutile::entry()]
    fn plain(a: &mut Tensor<f32, { [128] }>) {
        let t = a.load();
        a.store(t + t);
    }
    #[cutile::entry()]
    fn fixed(a: &mut Tensor<f32, { [128] }>) {
        let t = a.load();
        a.store(unsafe { relu(t) });
    }
    #[cutile::entry()]
    fn width(a: &mut Tensor<f32, { [64] }>) {
        let t = a.load();
        a.store(unsafe { bad_width(t) });
    }
    #[cutile::entry()]
    fn dynamic(a: &mut Tensor<f32, { [128] }>) {
        let t = a.load();
        a.store(unsafe { relu_any::<128>(t) });
    }
}
fn run() {
    let s = TileLibrarySpec::new("static13/tilelib_relu.tilelib");
    let d = TileLibrarySpec::new("dynamic13/tilelib_relu.tilelib");
    let missing = TileLibrarySpec::new("absent/not-a-library.tilelib");
    let opts = |spec| CompileOptions::new().tile_library(spec);
    let a = || api::meta::<f32>(&[128]).partition([128]);
    let before = jit_compile_count();
    macro_rules! probe {
        ($name:expr,$call:expr,$expected:expr) => {{
            let x = $call.compile();
            let msg = x.as_ref().err().map(|e| e.to_string()).unwrap_or_default();
            println!(
                "PROBE {} {} {} {}",
                $name,
                x.is_ok(),
                jit_compile_count() - before,
                msg.replace(['\n', '\r'], " ")
            );
            assert_eq!(x.is_ok(), $expected);
        }};
    }
    probe!("unconfigured", decl::fixed(a()), false);
    probe!(
        "missing",
        decl::fixed(a()).compile_options(opts(missing.clone())),
        false
    );
    probe!(
        "preempt",
        decl::fixed(a())
            .add_tile_libraries([s.clone()])
            .compile_options(CompileOptions::new()),
        false
    );
    probe!(
        "conflict",
        decl::fixed(a()).add_tile_libraries([
            s.clone().setting("mode", "1"),
            s.clone().setting("mode", "2")
        ]),
        false
    );
    probe!(
        "dependency",
        decl::fixed(a()).compile_options(opts(s.clone().dependency("not-here.xyz"))),
        false
    );
    probe!(
        "width",
        decl::width(api::meta::<f32>(&[64]).partition([64])).compile_options(opts(s.clone())),
        false
    );
    probe!(
        "param_static",
        decl::dynamic(a()).compile_options(opts(s.clone())),
        false
    );
    probe!(
        "plain",
        decl::plain(a()).compile_options(opts(missing)),
        true
    );
    probe!(
        "single",
        decl::fixed(a()).compile_options(opts(s.clone())),
        true
    );
    probe!(
        "duplicate",
        decl::fixed(a()).add_tile_libraries([s.clone(), s.clone()]),
        true
    );
    probe!(
        "alias",
        decl::fixed(a()).compile_options(opts(TileLibrarySpec::new(
            "./static13/./tilelib_relu.tilelib"
        ))),
        true
    );
    probe!(
        "setting1",
        decl::fixed(a()).compile_options(opts(s.clone().setting("mode", "1"))),
        true
    );
    probe!(
        "setting2",
        decl::fixed(a()).compile_options(opts(s.clone().setting("mode", "2"))),
        true
    );
    probe!(
        "param_provider",
        decl::dynamic(a()).compile_options(opts(d)),
        true
    );
}
fn main() {
    std::thread::Builder::new()
        .stack_size(32 << 20)
        .spawn(run)
        .unwrap()
        .join()
        .unwrap();
}
```

</details>

<details>
<summary>tile-lab/src/bin/swap.rs</summary>

```rust
use cutile::{
    jit_cache::{jit_backend_compile_count, jit_disk_hit_count},
    prelude::*,
    tile_kernel::{jit_compile_count, CompileOptions, TileLibrarySpec},
};
use std::{
    fs,
    path::Path,
    time::{Duration, SystemTime},
};

#[cutile::module]
mod relay {
    use cutile::core::*;
    #[cutile::foreign]
    pub unsafe fn relu(x: Tile<f32, { [128] }>) -> Tile<f32, { [128] }>;
    #[cutile::entry()]
    fn single(a: &mut Tensor<f32, { [128] }>) {
        let x = a.load();
        a.store(unsafe { relu(x) });
    }
}

fn counts() -> [u64; 3] {
    [
        jit_compile_count(),
        jit_backend_compile_count(),
        jit_disk_hit_count(),
    ]
}
fn run() {
    let root = std::env::args().nth(1).unwrap();
    fs::create_dir(&root).unwrap();
    let path = Path::new(&root).join("active.tilelib");
    let mut keys = Vec::new();
    let x: Vec<f32> = (0..128).map(|i| i as f32 - 64.).collect();
    let pos: Vec<f32> = x.iter().map(|&t| if t > 0. { t } else { 0. }).collect();
    let neg: Vec<f32> = x.iter().map(|&t| if t < 0. { t } else { 0. }).collect();
    let m = fs::read("pos.tilelib").unwrap();
    let n = fs::read("neg.tilelib").unwrap();
    assert_eq!(m.len(), n.len());
    assert_ne!(m, n);
    // Reproduce a release copy carrying a source file's old modification time.
    let t = SystemTime::UNIX_EPOCH + Duration::from_secs(1_600_000_000);
    let mut now = SystemTime::now();
    let one = Duration::from_secs(60);
    let cases = [
        ("base", true, t),
        ("normal", false, t + one),
        ("again", true, t + one * 2),
        ("same", false, t + one * 2),
        ("bump", false, t + one * 2),
        ("retime", false, t + one * 3),
        ("recent", true, now),
        ("recent_same", false, now),
        ("recent_bump", false, now),
        ("different", false, t + one * 4),
    ];
    for (tag, positive, stamp) in cases {
        if tag == "recent" {
            now = SystemTime::now();
        }
        let stamp = if tag.starts_with("recent") {
            now
        } else {
            stamp
        };
        let next = path.with_extension("stage");
        fs::write(&next, if positive { &m } else { &n }).unwrap();
        fs::File::options()
            .write(true)
            .open(&next)
            .unwrap()
            .set_modified(stamp)
            .unwrap();
        fs::rename(&next, &path).unwrap();
        let actual = fs::read(&path).unwrap();
        assert_eq!(&actual, if positive { &m } else { &n });
        if tag.ends_with("bump") {
            cutile::tile_kernel::set_default_tile_libraries([]);
        }
        let opts = CompileOptions::new().tile_library(TileLibrarySpec::new(&path));
        let before = counts();
        let a = api::copy_host_vec_to_device(&Arc::new(x.clone()))
            .sync()
            .unwrap()
            .partition([128]);
        let (a,) = relay::single(a)
            .compile_options(opts.clone())
            .sync()
            .unwrap();
        let y: Vec<f32> = a.unpartition().to_host_vec().sync().unwrap();
        let after = counts();
        let delta: [u64; 3] = std::array::from_fn(|i| after[i] - before[i]);
        let key = relay::single(api::meta::<f32>(&[128]).partition([128]))
            .compile_options(opts)
            .l1_cache_key()
            .unwrap();
        let idx = keys.iter().position(|k| k == &key).unwrap_or(keys.len());
        if idx == keys.len() {
            keys.push(key);
        }
        let seen = if y == pos {
            "pos"
        } else if y == neg {
            "neg"
        } else {
            panic!("unexpected computation")
        };
        let bad = y
            .iter()
            .zip(if positive { &pos } else { &neg })
            .filter(|(a, b)| a.to_bits() != b.to_bits())
            .count();
        if tag.starts_with("recent") {
            let ms = now.elapsed().unwrap().as_millis();
            println!("AGE {tag} {ms}");
            assert!(ms < 2000, "not testing a fresh file anymore");
        }
        let stamp = fs::metadata(&path)
            .unwrap()
            .modified()
            .unwrap()
            .duration_since(t)
            .unwrap()
            .as_nanos();
        println!(
            "SWAP {tag} {stamp} {} {seen} {bad} {idx} {} {} {}",
            if positive { "pos" } else { "neg" },
            delta[0],
            delta[1],
            delta[2]
        );
        if !tag.ends_with("same") && tag != "bump" {
            assert_eq!(bad, 0);
        }
    }
}
fn main() {
    std::thread::Builder::new()
        .stack_size(32 << 20)
        .spawn(run)
        .unwrap()
        .join()
        .unwrap();
}
```

</details>

<details>
<summary>interop/variant/Cargo.toml</summary>

```toml
[workspace]
[package]
name = "variant"
version = "0.1.0"
edition = "2024"
[dependencies]
cuda-artifact-finalizer = { path = "../../../cuda-rust/cuda-oxide/crates/cuda-artifact-finalizer" }
```

</details>

<details>
<summary>interop/variant/src/main.rs</summary>

```rust
use cuda_artifact_finalizer::{FinalizationOptions, NvvmCompiler};
use std::{error::Error, fs, process::Command};

fn main() -> Result<(), Box<dyn Error>> {
    let ir = fs::read_to_string("static13/tilelib_relu.ll")?;
    let goal = "fcmp ogt float";
    assert_eq!(ir.matches(goal).count(), 2);
    let compiler = NvvmCompiler::discover()?;
    let opts = FinalizationOptions::new("sm_120".parse()?).with_fma_contraction(true);
    for (tag, pred) in [("pos", "ogt"), ("neg", "olt")] {
        let modified = ir.replace(goal, &format!("fcmp {pred} float"));
        let data =
            compiler.compile_nvvm_ir_to_ltoir("tilelib_relu.ll", modified.as_bytes(), &opts)?;
        let input = format!("{tag}.ltoir");
        let output = format!("{tag}.tilelib");
        fs::write(&input, &data)?;
        let status = Command::new(std::env::var_os("CUTILE_TILEIRAS_PATH").unwrap())
            .arg("--preview-create-tile-lib")
            .arg("--preview-interface=static13/tilelib_relu.iface.tilebc")
            .arg("--preview-implementation=static13/tilelib_relu.impl.tilebc")
            .arg(format!("--preview-implementation={input}"))
            .args(["-o", &output])
            .status()?;
        assert!(status.success());
        println!("{tag} {} {}", data.len(), fs::metadata(output)?.len());
    }
    Ok(())
}
```

</details>

<details>
<summary>interop/entry.py</summary>

```python
from pathlib import Path
import hashlib,struct,subprocess,re,sys
for src in Path(sys.argv[1]).glob('*/*.cubin'):
    raw = src.read_bytes()
    assert raw[:12] == b"CUTILECUBIN\0" and raw[12:14] == b"\x01\0"
    gpu,fp,opt,flags,n=struct.unpack_from("<HHBBxxQ",raw,80)
    payload=raw[96+gpu+fp:]
    assert payload[:4] == b"\x7fELF"
    assert len(payload)==n and hashlib.sha256(payload).digest()==raw[16:48]
    elf = src.with_suffix('.elf')
    elf.write_bytes(payload)
    sass = subprocess.check_output(['cuobjdump','--dump-sass',str(elf)]).decode()
    elf.with_suffix('.asm').write_text(sass,encoding='utf8')
    print(src.stem[:8], len(raw), n, opt, flags, raw[96:96+gpu], raw[16:20].hex(), raw[48:52].hex(),len(re.findall('SHFL',sass)))
    for s in [l.strip()[:86] for l in sass.splitlines() if 'SHFL' in l or 'Function :' in l][:12]:print(s)
```

</details>

### 核对范围

原有的 [两项反汇编测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/tests/disasm.rs#L93-L166) 本次显式指定了反汇编器和字节码 13.5，均通过。另对静态和 provider 的两份接口与两份目录分别执行 `tileirdisasm --preview=simt`，确认 3 与 5。[Python 示例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/python/call_from_cutile.py#L90-L142) 的 dry-run 只负责调用者，本组数字不包含 Python。[仓库 C++ 测试夹具](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/static_tilelib.rs#L411-L443) 还有单独翻译器条件，额外写的 Rust 消费者直接使用 Oxide 产物。

[回到逐段目录](README.md) · [回到导图](../map/README.md)
