# mir-lower · 同一声明和同一名字各由谁保证

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/context.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs) · 207 行 · 11 段 · 5 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同一个共享对象的重复声明要先核对物理布局。调试身份有冲突时可以舍弃元数据，存储不一致却不能合并。　[L109–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L109-L122)

<details>
<summary>逐段核对原文（11 段）</summary>

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L1-L17)**　通用的转换框架已经负责值和基本块映射。此处抽出需要跨操作共享的 CUDA 状态，避免把内存对象、目标配置与普通 SSA 映射混为一谈。

**[L18–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L18-L39)**　`set_lowering_options` 通过专门的键把选项存进本次编译的上下文。已有索引就替换内容，第一次才插入并登记索引。单个操作转换器无需再从进程环境读取策略。

**[L40–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L40-L51)**　`lowering_options` 由键取出动态类型，向下转换后复制。键缺失或类型不符时使用默认值，兼容没有显式传选项的旧入口。

**[L52–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L52-L76)**　`module_namespaced_symbol` 把内存类别、可选的 16 位十六进制数字串和模块内后缀组合。不同编译单元可能复用依赖里的同一静态名或同一 helper。直接合并 PTX 时需要区分它们，防止重复定义，或只保留了某一方的动态对齐。对照 [仍然匹配短名字的检查器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L534-L546)。

**[L77–108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L77-L108)**　`SharedGlobalKind` 区分固定大小分配与动态外部声明。SharedGlobalDeclaration 还留存类型、大小、对齐和可选调试信息，连函数局部静态量属于哪个函数都有位置可记。

**[L109–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L109-L122)**　`same_storage` 只比较物理存储的四项。调试身份冲突可以选择丢弃元数据，真实布局冲突必须拒绝。派生的完整相等仍包含调试字段，要看具体复用点调用哪种比较。

**[L123–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L123-L139)**　SharedGlobalRecord 同时保存生成符号和当初承诺的声明。SharedGlobalsMap 的键只能找到候选，复用仍要校验一致性。

**[L140–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L140-L158)**　普通设备全局另设声明，记录地址空间、初始化字节、重定位、调试信息及是否不可变。这些信息决定同名对象能否共享，不应按字节长度一项合并。

**[L159–179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L159-L179)**　`is_typed_view_of` 仅在只读初始化对象上允许 MIR 视图类型不同。实现用自己的 mir_type 替换另一个声明中的该字段后做整体相等。结构整体和其中有效载荷经不同类型到达同一分配，仍可保留地址身份。

**[L180–198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L180-L198)**　DeviceGlobalRecord 和 DeviceGlobalsMap 对应普通设备静态项。对可写或未初始化对象继续要求精确匹配，防止错误复用。

**[L199–207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L199-L207)**　DynamicSmemAlignmentMap 按使用该内存的函数名保存实际符号和最强对齐。这个值由前置分析填好，单个访问的局部需求可能低于它。

</details>
