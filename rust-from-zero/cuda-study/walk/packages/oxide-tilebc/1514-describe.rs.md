# oxide-tilebc · 从同一份 JSON 建两张表

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tilebc/src/describe.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs) · 350 行 · 15 段 · 15 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同一份导出描述要同时服务调用方与实现方。把形状和参数映射放在一处，能避免静态打包与按需生成各自解释一遍。　[L1–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L1-L29)

<details>
<summary>逐段核对原文（15 段）</summary>

给定 N=256、F=4、sync=warp，第 173 项先落在第 1 个组，余 45 项对应 lane 11 的窗口内第 1 项，编号从 0 开始。反算 `1×128 + 11×4 + 1 = 173`。这是 fragmap。窗口内四项怎样排在寄存器或缓冲中，另看 mem_layout。

## 按源码顺序

**[L1–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L1-L29)**　文档中的两种消费者共用一条映射规则。静态库提前写实现，提供者按请求给出目录。`EXTENT_PARAM` 固定符号维度名 N。

**[L30–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L30-L60)**　`library` 遵循每个描述的形状，`parametric_library` 强制全部改成参数化。二者把不同的单项构造函数交给 `build_library`，同序积累声明和实现，最后再做跨项验证。单项成功仍可能遇到同名冲突。

**[L61–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L61-L74)**　`export` 先看 static_extent。能取到第一项才按原描述验证，否则走参数化。手工构造 `Some(vec![])` 时 validate 会拒绝，但直接调用 export 会把空向量当作缺长度。在 [CLI 路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L364-L398) 还有一轮先验验证。

**[L75–93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L75-L93)**　`parametric_export` 复制描述，把探测长度设为 64 倍首个窗口大小，至少按 1 计。这个探测点对普通和 warp 布局都可整除，能检查与具体长度无关的错误。真正建图仍使用变量 N。

**[L94–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L94-L114)**　`build` 已经依赖上方参数非空的前提。仍复查所有窗口大小相同。若一个参数每次给四项、另一个每次给一项，两个同长度的 tile 就不能由同一组调用完整处理。

**[L115–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L115-L131)**　对每个参数先做声明侧 TileArg，形状是共享的 extent，保留名字、元素和访问方式。另算设备侧 fragmap，发生问题时加上导出名及参数名，便于追溯原始签名。

**[L132–142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L132-L142)**　传值输入的 fragment 形状仍为 [1]，内存布局却是零阶。指针的形状与连续内存布局都使用 F。两者都用 Local，不能根据 F=1 就把只读引用错判成按值输入。

**[L143–162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L143-L162)**　看 extent 是否为字面量来构造静态或参数化实现，后者用 N 同名转发。同步、架构和按值 BF16 到 i16 的 frontend_abi 只记在实现表。声明仍只讲逻辑 Tile。

**[L163–174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L163-L174)**　参数化声明用 Index(N) 作为形参。返回的一对对象都保留原始顺序。逐项转换不替代 `Library::verify` 对同一模块全部对象的检查。

**[L175–195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L175-L195)**　`fragmap` 固定三轴为调用组、组内参与者、每位参与者负责的元素。先检查正 F，再检查已知长度是否能被 F 整除。本机 N=66、F=4、无同步的宏能展开，正是在这一步失败。

**[L196–217](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L196-L217)**　参与者为 1 或 32。F=1 时最后一轴恒为 0，可选零步幅。普通窗口得到 `(N/F,1,F):(F,0,1)`，warp 窗口得到 `(N/(32F),32,F):(32F,F,1)`，静态 warp 另查整组，符号除法留待实例化。

**[L218–247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L218-L247)**　`scalar_type` 合并同位宽整数的符号差别，保留四类浮点。`access` 对三种读写权限逐一转译。`synchronization` 以省略条款表示默认，用显式 Warp 表示整组参与。

**[L248–296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L248-L296)**　`relu` 测试夹具构造一个按值输入、一个尾槽。静态库测试检查实现符号关系、元素级布局、零阶内存和声明元素，避免错误地把实现窗口写进接口大小。

**[L297–323](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L297-L323)**　参数化测试连带转换原本有固定长度的两个导出。文本里同时查声明 N、实现转发 N、普通映射 N 和 warp 映射 N/32，四者必须一起变化。

**[L324–350](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L324-L350)**　静态 100 不满整组，128 可以。另查普通 F=4 的确切三轴、warp 参数化的 N/128。最后故意把输出窗口改成 2，使长度一致也因窗口不一而失败。

</details>

<details>
<summary>按函数名查定义（15 项）</summary>

## 直接查定义

[`library` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L31-L33) · [`parametric_library` L37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L37-L42) · [`build_library` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L44-L59) · [`export` L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L64-L73) · [`parametric_export` L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L81-L92) · [`build` L99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L99-L173) · [`fragmap` L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L216) · [`scalar_type` L220](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L220-L231) · [`access` L233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L233-L239) · [`synchronization` L241](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L241-L246) · [`tests::relu` L253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L253-L278) · [`tests::relu_becomes_an_elementwise_library` L281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L281-L295) · [`tests::relu_becomes_a_parametric_library` L298](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L298-L322) · [`tests::warp_sync_needs_whole_warps` L325](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L325-L340) · [`tests::footprints_must_agree` L343](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L343-L349)

</details>
