# cuda-bindings/build.rs · 如何让头文件变成能晚绑定的 Rust 函数

[逐段目录](../../README.md) · [`cuda-bindings/build.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs) · 523 行 · 21 段 · 21 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

构建脚本从选中的头文件生成 Rust 声明和转发函数。运行时仍需查找驱动入口，头文件只能回答编译时知道哪些签名。　[L410–437](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L410-L437)

<details>
<summary>逐段核对原文（21 段）</summary>

沿 `cuInit` 跟一次构建。第一遍读取共同类型，第二遍给每个库生成可缺符号的 API 对象，第三步从这些字段反推稳定的 C 函数外壳。类型声明、库加载、符号存在是三个独立条件。

## 按源码顺序

**[L1–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L1-L39)**　最低工具包整数 13000。绑定生成、语法树改写和文件系统访问都在构建主机上完成。CUDA_TOOLKIT_PATH 优先于 CUDA_HOME。手指定 targets 子目录的意图是避免交叉编译时宿主头文件覆盖目标版本。

**[L40–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L40-L56)**　`ApiSpec` 将虚拟头、文件名、类型、加载器、匹配模式和两种错误表达式一起参数化。生成器能共用逻辑，两个 C 库仍然保留自己的错误约定。

**[L57–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L57-L84)**　驱动库无法加载给 NOT_INITIALIZED，独个符号缺失给 NOT_FOUND。cuRAND 的两种失败都映射到 NOT_INITIALIZED，调用者仅靠这个返回值分不出是哪一步失败。

**[L85–102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L85-L102)**　`main` 统一输出错误并退出。`run` 明列 wrapper.h、共享选择表和相关环境变量的重跑条件。一旦显式设置重跑触发器，遗漏被 include 的文件就可能继续复用过时结果。

**[L103–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L103-L123)**　`CUTILE_RESOLVED_CUDA_TOOLKIT_PATH` 将选中的根目录送入编译。检查已选 cuda.h 的两个字符串，分别控制计时入口和 host function v2 的 cfg。这只反映编译时头文件，并未检查运行驱动。

**[L124–143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L124-L143)**　先生成 types.rs 再遍历两份 ApiSpec。ResolvedToolkit 同时保存安装根与实际 include 目录，重分发布局下后者未必等于前者加 include。

**[L144–174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L144-L174)**　`resolve_cuda_toolkit` 找到第一个已设置变量就决定，空值报错，路径无效也不降级。`resolve_explicit_cuda_toolkit` 把出错变量加入上下文。显式配置被当作用户承诺。

**[L175–206](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L175-L206)**　默认搜索不同。逐个验证、记录拒绝理由，成功就停止。所有候选失败才组合错误，这能让缺安装、缺头文件与版本过低分开排查。

**[L207–222](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L207-L222)**　`include!` 复用 [目标目录算法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/toolkit_target.rs#L42-L92)。`build_include_candidates` 使用 Cargo 的 target arch 和 OS。未指定时给空字符串，避免在构建脚本里错误地取运行主机架构。

**[L223–243](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L223-L243)**　`default_cuda_toolkit_candidates` 用 OnceLock 缓存按构建脚本平台决定的安装根。Windows 仅自动列举 13.3 和 13.2。13.0 达到了主机库最低门槛，却不一定能被自动发现。这正是本机脚本要显式指定工具包的原因。

**[L244–278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L244-L278)**　`validate_cuda_toolkit` 先验证根，选择首个含 cuda.h 的 include，再读这个头的版本。存在旧头文件时不会继续去其他 include 里挑更高版本。错误信息另提示 Tile 编译器门槛。

**[L279–302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L279-L302)**　`cuda_version_from_header` 按空白拆分，只接受前三项形如 #define、CUDA_VERSION、可解析数字，未实现一般 C 预处理器。`format_cuda_version` 用整数千位与余数的十位取得主次版本。

**[L303–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L303-L319)**　诊断开关只接受列出的字符串。`emit_setup_diagnostic` 通过 Cargo warning 告知采用或跳过的工具包。开关变化不应改变选择算法。

**[L320–357](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L320-L357)**　`generate_type_bindings` 对共同头屏蔽所有函数。先拿生成结果探测布局，再将九种指定枚举的有符号写法改成 c_uint，统一 Windows 与 Linux 的 Rust 层类型。它依赖完整文本行匹配，bindgen 输出样式是一个维护点。

**[L358–384](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L358-L384)**　`emit_layout_cfgs` 注册并按需打开匿名 union 开关。`cu_mem_location_uses_anon_union` 找具体结构体与字段名。解析失败或结构不匹配都返回 false。[写 id 的函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/src/lib.rs#L18-L28) 就会按直接字段布局编译。

**[L385–409](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L385-L409)**　`generate_dynamic_api` 每个库只生成相关函数，允许动态库缺失部分符号。先写 API 文件再反向生成包装。`bindgen_builder` 固定同一个 include 路径并让 Cargo 跟踪头文件。

**[L410–437](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L410-L437)**　`generate_shims_from_generated_api` 再次解析生成 Rust，定位 API 结构，把两个错误字符串解析成表达式。最终把整个 token 流解析成 File 再格式化，生成期即可发现格式或语法问题。

**[L438–444](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L438-L444)**　`find_api_struct` 只看文件顶层且精确匹配标识符。缺少目标结构直接失败，而字段形状不匹配的情况会在下一阶段跳过。

**[L445–478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L445-L478)**　`generate_field_shims` 只处理具名字段。找到可调用字段才生成包装。参数名缺失时按序补 arg_N，分别构建参数定义和转发列表，保留原返回类型。

**[L479–507](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L479-L507)**　选 `extern "C"` 以匹配下游函数指针。先取得库，再取得符号，再调用。错误都从函数正常返回。若允许 panic 跨过这个 ABI，进程可能终止。[签名测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/tests/fn_ptr_coercion.rs#L4-L15) 直接把 cuInit 赋给指定函数指针。

**[L508–523](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L508-L523)**　`result_bare_fn` 要求路径最后一段叫 Result，尖括号第一项是真正的函数指针类型。库对象自身或其他普通字段会被过滤。若 bindgen 将符号改成不同包装形状，需要一起修改这里。

</details>

<details>
<summary>按函数名查定义（21 项）</summary>

## 直接查定义

[`main` L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L85-L90) · [`run` L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L92-L133) · [`resolve_cuda_toolkit` L144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L144-L158) · [`resolve_explicit_cuda_toolkit` L160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L160-L173) · [`find_default_cuda_toolkit` L175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L175-L205) · [`build_include_candidates` L216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L216-L221) · [`default_cuda_toolkit_candidates` L223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L223-L242) · [`validate_cuda_toolkit` L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L249-L277) · [`cuda_version_from_header` L279](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L279-L297) · [`format_cuda_version` L299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L299-L301) · [`setup_diagnostics_enabled` L303](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L303-L312) · [`emit_setup_diagnostic` L314](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L314-L318) · [`generate_type_bindings` L320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L320-L356) · [`emit_layout_cfgs` L360](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L360-L365) · [`cu_mem_location_uses_anon_union` L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L367-L383) · [`generate_dynamic_api` L385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L385-L402) · [`bindgen_builder` L404](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L404-L408) · [`generate_shims_from_generated_api` L410](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L410-L436) · [`find_api_struct` L438](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L438-L443) · [`generate_field_shims` L445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L445-L506) · [`result_bare_fn` L508](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L508-L523)

</details>
