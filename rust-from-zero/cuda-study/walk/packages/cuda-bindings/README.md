# cuda-bindings · 拿不到 v2 时能否退回 v1

[逐段目录](../../README.md) · [`cuda-bindings/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs) · 267 行 · 15 段 · 13 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

缺少 v2 入口时，阻塞模式可以退回旧接口，自旋等待必须报错。已调用 v2 后收到的驱动错误不能触发降级。　[L79–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L79-L128)

**接着读**　[生成绑定](64-build.rs.md) → [加载驱动](65-dyn_load.rs.md)

<details>
<summary>逐段核对原文（15 段）</summary>

用一个问题检验兼容层。若调用者想测自旋回调的延迟，运行时发现缺少 v2，静默改成阻塞模式会让他实际测到什么？读第 85 行时必须区分工具包的头文件与运行驱动的导出表。

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L1-L17)**　类型与常量从构建目录的 types.rs 引入，实际驱动与 cuRAND 函数另外动态加载。放宽三种 Rust 命名要求保留 C 名称，减少查头文件时的翻译成本。

**[L18–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L18-L29)**　`set_mem_location_id` 在编译时选择匿名 union 内部字段或直接 id 字段。调用方只需提供可变位置结构体，避免在每个使用点重复判断头文件布局。

**[L30–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L30-L49)**　将两份生成 API 放进各自私有模块，各自导入上层类型。dyn_load 负责统一公开入口。`cuda_toolkit_dir` 用 `env!` 读构建时确定的路径，每次调用并不重新探测安装目录。

**[L50–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L50-L74)**　两个模式用 0、1 常量表示，旧头文件不需要认识较新枚举。注释明确指出工具包太老时只能调用 v1，而新版工具包加旧驱动还有机会识别请求不能兑现。

**[L75–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L75-L84)**　`cu_launch_host_func` 的原始回调和 arg 必须活到执行时，stream 必须有效。入队函数返回并没有结束这些义务。

**[L85–100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L85-L100)**　有 v2 声明时先调用并分类。已获得真实的驱动返回值就直接交回，只有缺符号且可等价退化时才重试 v1。若构建时根本没有 v2 分支，代码丢弃 sync_mode 并直接调用 v1。

**[L101–113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L101-L113)**　三态枚举把驱动结果、允许重试与功能不支持分开。这个设计让决定能否退化的逻辑可以单测，不用为每个组合安装一份驱动。

**[L114–129](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L114-L129)**　`host_func_v2_outcome` 用 NOT_FOUND 识别加载器的缺符号状态，依赖注释中“驱动本身不为此调用返回该码”的前提。未来若返回集合改变，必须重新检验这个区分。缺符号时只有 BLOCKING 可退回。

**[L130–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L130-L150)**　第一个测试枚举成功、非法句柄和不支持，再各试两种模式。尤其是驱动自己给出的 NOT_SUPPORTED 不能吞掉或重试。

**[L151–168](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L151-L168)**　第二个测试覆盖缺符号时的默认、自旋和未知值 7。最后一项防止将未来增加的模式误当成旧版已支持的默认行为。

**[L169–197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L169-L197)**　`cu_event_elapsed_time` 同样遇到带 v2 的驱动 API，这里只按头文件开关选择名字。此函数自身没有前一条路径那样的运行时重试。写回指针与同上下文事件由调用者保证。

**[L198–226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L198-L226)**　测试的 `init` 先初始化驱动，再用 MaybeUninit 接收设备和主上下文，成功断言后才取值，最后显式设为当前上下文。

**[L227–243](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L227-L243)**　`get_dptr`、`get_rng` 用同一模式接收显存与生成器句柄。`set_seed` 只改变随机序列初始条件，未提供结果校验器。

**[L244–250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L244-L250)**　第一个测试把函数赋给具体的 unsafe 函数指针以固定签名，不调用实际计时接口。

**[L251–267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L251-L267)**　`test_curand` 分配 32 个 f32，设置种子 123，发起正态分布生成并销毁句柄、释放内存。它核对返回码，没回读分布，也没有在这个函数中释放先前 retain 的主上下文。不能从此用例推出统计正确或资源完全对称。

</details>

<details>
<summary>按函数名查定义（13 项）</summary>

## 直接查定义

[`set_mem_location_id` L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L19-L28) · [`cuda_toolkit_dir` L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L46-L48) · [`cu_launch_host_func` L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L79-L99) · [`host_func_v2_outcome` L120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L120-L128) · [`host_func_dispatch_tests::driver_result_stands_when_the_v2_entry_point_exists` L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L135-L149) · [`host_func_dispatch_tests::missing_v2_symbol_falls_back_for_blocking_and_refuses_spinwait` L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L152-L166) · [`cu_event_elapsed_time` L183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L183-L196) · [`cuda_tests::init` L204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L204-L225) · [`cuda_tests::get_dptr` L227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L227-L231) · [`cuda_tests::get_rng` L233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L233-L238) · [`cuda_tests::set_seed` L240](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L240-L242) · [`cuda_tests::cu_event_elapsed_time_helper_signature` L245](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L245-L249) · [`cuda_tests::test_curand` L252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L252-L266)

</details>

<details>
<summary>同包文件与测试（8 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-bindings/README.md](63-README.md.md)<br>cuda-bindings 的使用说明怎样映射到实现 | 21 | 3 | 0 |
| [cuda-bindings/build.rs](64-build.rs.md)<br>cuda-bindings/build.rs · 如何让头文件变成能晚绑定的 Rust 函数 | 523 | 21 | 21 |
| [cuda-bindings/src/dyn_load.rs](65-dyn_load.rs.md)<br>dyn_load · 为什么第一次装载失败也会被记住 | 184 | 11 | 14 |
| [cuda-bindings/tests/fn_ptr_coercion.rs](67-fn_ptr_coercion.rs.md)<br>cuInit 为什么要写成 C 调用约定 | 15 | 2 | 1 |
| [cuda-bindings/tests/forward_declared_struct.rs](68-forward_declared_struct.rs.md)<br>前向声明之后仍应得到完整字段 | 38 | 2 | 1 |
| [cuda-bindings/tests/toolkit_target.rs](69-toolkit_target.rs.md)<br>用一个伪安装目录检查目标选择 | 218 | 8 | 12 |
| [cuda-bindings/toolkit_target.rs](70-toolkit_target.rs.md)<br>选择 targets 子目录时为什么不按字母序搜索 | 92 | 5 | 3 |
| [cuda-bindings/wrapper.h](71-wrapper.h.md)<br>两个头文件共用一份类型空间 | 5 | 1 | 0 |

</details>
