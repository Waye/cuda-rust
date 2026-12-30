# cuda-macros · 一份参数列表如何支持两种主机借用方式

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs) · 467 行 · 18 段 · 13 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同一套参数模型给同步和异步调用生成接口。带运行时行宽的写视图要额外传一项，按 Rust 参数个数分配槽位会少算。　[L212–230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L212-L230)

<details>
<summary>逐段核对原文（18 段）</summary>

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L1-L15)**　先用 syn 保存语法，生成时再用 quote 输出主机接口。模型层的产物既要能生成同步代码，也得为延迟执行保留足够的类型信息。

**[L16–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L16-L30)**　`CudaModuleKernel` 把相对模块路径、可见性和 cfg 一并收下。子模块内生成的方法已继承祖先 cfg，根目录生成的产物引用则要带整条链。主机是否需要 unsafe 单存，允许和设备函数分开判断。

**[L31–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L31-L43)**　名字与泛型决定入口身份。参数、簇、协作、程序化依赖和契约决定如何验证与启动。写全覆盖的目标名另存，不能从切片类型直接得出每个位置都有写者。

**[L44–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L44-L67)**　`CudaModuleParam` 同时保留设备原类型与两种主机类型。普通可变切片、受限写切片、grid constant、Uniform 和标量类别在后续不同检查处使用，不能仅凭最后的传输大小区分。

**[L68–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L68-L82)**　`CudaModuleParamMarshal` 的四种情况区分标量、读缓冲、写缓冲和额外携带行宽的写缓冲。对主机可变性的要求与 ABI 参数个数是两个维度。

**[L83–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L83-L121)**　`scalar_int_class` 先拆出 Uniform 再递归。只认普通单标识路径的整数拼写。Signed 也不能用于当前受检 u64 关系，其他路径、别名和未识别的泛型统一归 Other。这里做语法分类，未执行 rustc 名字解析。

**[L122–146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L122-L146)**　`cuda_module_params` 依原始顺序转换每个参数，遇 self 直接给出定位到接收者的错误。`cuda_module_param_from_typed` 要求标识符模式，主机关系检查才能在展开结果里准确引用变量。

**[L147–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L147-L175)**　一次计算 grid_constant 指向类型、同步与异步签名、打包枚举、普通切片可变性、受限写类型和 Uniform 的内外类型。部分信息刻意同时存入，用来让语法推断与稍后的 trait 校验交叉验证。

**[L176–211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L176-L211)**　`cuda_module_host_type` 优先处理 grid constant，把外层引用变成主机按值传递的被引用类型。普通读写切片同步时用设备缓冲引用，异步时改为显式生命期和 KernelSliceArg 或 KernelSliceArgMut。

**[L212–230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L212-L230)**　受限写视图若有运行期宽度，生成 RowWidth 包装并选择额外一槽。其余和普通写缓冲一样走可变借用。设备方实际的 SpaceLayout 还要经下方的语义约束确认。

**[L231–255](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L231-L255)**　Uniform 在主机侧由一个标量提供整次启动共用值。其他不支持的普通引用明确拒绝，剩余值先按标量处理。语法分类成功仍需满足外层生成的约束。

**[L256–291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L256-L291)**　`cuda_module_slice_elem` 只匹配引用包住的切片，带回元素 token 与可变性。`cuda_module_uniform_scalar` 匹配路径末段及首个类型实参，跳过非类型参数。

**[L292–348](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L292-L348)**　`cuda_module_disjoint_slice_has_row_width` 过滤生命期等非类型实参，从第二个类型实参读空间名。只识别 RuntimeRowMajorTiles 和 Runtime2DIndex 两类动态布局。`cuda_module_disjoint_slice_elem` 提取首个类型参数。

**[L349–373](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L349-L373)**　`add_cuda_module_disjoint_contract_bounds` 为完整设备类型构造高阶生命期约束。让编译器按别名展开后的真实类型核实元素与域，避免同名伪类型冒领启动能力。

**[L374–408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L374-L408)**　`add_cuda_module_disjoint_abi_bounds` 从实际选用的打包枚举得出 has_row_width，再让 [封闭 trait](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/disjoint.rs#L273-L306) 对照底层布局。即使选对了元素和域，少一个行宽槽仍会失败。

**[L409–427](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L409-L427)**　`add_cuda_module_uniform_bounds` 使用相同策略把包装类型同其标量绑定。主机传了一份 T，只有真实的透明包装才能按这套协议接收。

**[L428–455](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L428-L455)**　`cuda_module_disjoint_bound_type` 克隆设备类型，已有首个生命期就替换，没有就前插。返回显式类型与独立的绑定生命期，便于外层 impl 的 where 子句表达“对任意这样的借用”。

**[L456–467](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L456-L467)**　`cuda_module_kernel_marker_type` 对普通函数返回标记名。泛型按可用实参具体化，空列表时避免生成空尖括号。该标记随后承担区分内核或实例的工作。

</details>

<details>
<summary>按函数名查定义（13 项）</summary>

## 直接查定义

[`scalar_int_class` L98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L98-L120) · [`cuda_module_params` L122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L122-L135) · [`cuda_module_param_from_typed` L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L137-L174) · [`cuda_module_host_type` L176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L176-L254) · [`cuda_module_slice_elem` L256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L256-L265) · [`cuda_module_uniform_scalar` L274](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L274-L290) · [`cuda_module_disjoint_slice_has_row_width` L299](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L299-L324) · [`cuda_module_disjoint_slice_elem` L326](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L326-L347) · [`add_cuda_module_disjoint_contract_bounds` L355](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L355-L372) · [`add_cuda_module_disjoint_abi_bounds` L387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L387-L407) · [`add_cuda_module_uniform_bounds` L414](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L414-L426) · [`cuda_module_disjoint_bound_type` L430](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L430-L454) · [`cuda_module_kernel_marker_type` L456](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/model.rs#L456-L467)

</details>
