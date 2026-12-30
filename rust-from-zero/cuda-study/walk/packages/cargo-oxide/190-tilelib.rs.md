# cargo-oxide · 两组身份，三种产物与真正的打包边界

[逐段目录](../../README.md) · [`cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs) · 896 行 · 23 段 · 21 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [main.rs](README.md)

声明告诉调用端怎样传参，实现目录说明有哪些候选，设备代码才参与链接。三者必须能按符号对应起来。　[L1–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L1-L40)

<details>
<summary>逐段核对原文（23 段）</summary>

用 [这五个导出](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L44-L84) 阅读。Rust 函数 `scale`、Tile 声明 `scale_in_place` 与 NVVM 符号 `scale_in_place_impl` 各有使用者。缺掉其中一个，报错不会发生在同一层。见 [实机对照](../../tilelib-lab.md)。

## 按源码顺序

**[L1–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L1-L40)**　开头的流程图把可供调用的声明、实现目录和可链接的设备代码分开。声明没有固定大小时，调用点才知道 N，静态目录不能为每个 N 准备符号。预览字节码还要求写入汇编器当前的版本。

**[L41–85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L41-L85)**　协议常量有三类。和 cuTile 共用 CUTILE_TILEIRAS_PATH，使用不同文件后缀区分两半描述、文本与最终库，另外保留三条稳定的命令行标记供外部脚本判定交付阶段。

**[L86–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L86-L144)**　`tilelib` 把目标架构、特性、数值策略、调试策略送进 emit_ltoir。输出覆盖项只留给最终库，不能把任意 .tilelib 的路径当作 .ll 的前缀。读取导出说明失败直接退出 1。

**[L145–166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L145-L166)**　在筛选静态项之前检查所有描述。打包器本身可以把不匹配的代码装进包，所以单独核对 .ll 中的定义，并把收集到的问题一次报告。这里信任同一构建生成的 LTOIR 与 .ll 一致。

**[L167–197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L167-L197)**　从说明形成声明和实现两张表，再用 oxide-tilebc 的 verify 检查彼此关系。静态模式逐项列出排除的参数化导出，并提示 provider 入口。观察列表就能解释本例为什么 5 → 3。

**[L198–216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L198-L216)**　探测进程未能启动是配置错误。没有汇编器或运行后没有可用版本，仍先按 PREVIEW_FIRST 写描述。此设计可把生产描述和消费工具链拆到两台机器。

**[L217–259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L217-L259)**　两个字节码和文本先在内存生成，再依次写盘。后一次写失败可能留下前一次成果。`--print` 只加文本输出，脚本可用 DESCRIPTIONS_WRITTEN_MARKER 检查步骤是否完成。

**[L260–282](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L260-L282)**　provider 额外构建共享库，版本跟接口一致。源码里即使汇编器不够新也会尝试这步，`--library-optional` 不能屏蔽 [找不到共享对象](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L206-L215) 这一类错误。

**[L283–328](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L283-L328)**　版本门槛过后才在两条 argv 中二选一。子进程按数组传参，带空格路径可用。非零时转发 stderr，成功时元数据失败仍把长度显示为 0，所以复现脚本应另查产物并运行消费者。

**[L329–363](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L329-L363)**　TileLibraryPaths::new 集中用 crate stem 命名输入输出。`-o` 只覆盖 library 字段。自定义输出目录时要跟踪旁边仍留在示例目录的中间文件。

**[L364–398](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L364-L398)**　read_descriptions 区分没有该文件、其他 I/O、JSON 解码、空数组、单个描述不合法。验证之后才能把枚举和参数顺序交给后面的打包过程。

**[L399–455](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L399-L455)**　TileLibrary 用同次循环向 funcs 与 impls 各追加一项。from_descriptions 在静态模式排除需要后绑定的声明。全都被跳过是明确的输入错误，不能得到一个“成功”的空库。

**[L456–473](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L456-L473)**　library 复制两张表到同一模块名。library_dump 把两段文本放在注释标题下，方便从声明回查实现的访问模式和 fragmap。实际打包走的是两段字节码。

**[L474–502](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L474-L502)**　list_bytecode_versions 只从成功进程的 stdout 逐行解析数字版本。启动失败保留系统原因，非零进程返回空列表。这能兼容老工具，但工具自身出错时也可能被归为无可用版本。

**[L503–544](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L503-L544)**　LlDefine 只保存返回类型、参数类型与本地链接属性。local 与其他可忽略前缀分表，因为 private、internal、linkonce 等定义不能当成期望的外部入口。

**[L545–592](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L545-L592)**　ll_defines 逐行处理以 define 起头的头部，读取 @ 后的符号，去掉外层引号，压缩类型文本。不能指望它处理所有 LLVM 方言，尤其是跨行参数、复杂转义名、重复定义。

**[L593–633](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L593-L633)**　balanced_parameter_list 用嵌套深度取首对括号内文。split_top_level 仅在深度零时切逗号，避免拆开向量或聚合。两者都只计数，未验证成对符号是否同种。

**[L634–661](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L634-L661)**　parameter_type 删参数名、若干已知属性和带指定前缀的词。这是对生成器输出的轻量检查，`align 4` 里的独立数字等新语法仍值得用回归例检查。

**[L662–680](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L662-L680)**　llvm_type_matches 要求标量 LLVM 名精确相等，指针容许现代 ptr 和旧式星号结尾。expected_type_text 只用于诊断。相同指针类不携带访问方向、指向类型或元素个数的证明。

**[L681–754](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L681-L754)**　check_implementation_symbols 先查定义，再查外部可见性和 void 返回。参数个数不同先打印两行类型列表，只有长度一致时才按位置比较并带上参数名。最后统一返回所有问题。

**[L755–792](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L755-L792)**　find_tileiras 的非空显式覆盖优先，实际能否执行留给探测。description_version 在满足预览下限的数字版本里取最大值。no_library_exit_code 只处理能力不足时返回 2 还是 0。

**[L793–830](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L793-L830)**　create_tile_lib_command 把 impl 字节码和 LTOIR 分别作为 implementation。provider_tile_lib_command 只交共享对象作为实现。两者都交接口。render_command 用空格拼接，仅供阅读，带空格路径重放时需另加引号。

**[L831–896](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L831-L896)**　explain_no_library 区分未找到工具、没列出版本和版本偏旧，打印输入目录、目标路径和稍后可用的命令。此路径能留下可复现材料，但没有给出消费者已成功链接的证据。

</details>

<details>
<summary>按函数名查定义（21 项）</summary>

## 直接查定义

[`tilelib` L105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L105-L327) · [`TileLibraryPaths::new` L348](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L348-L361) · [`read_descriptions` L367](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L367-L397) · [`TileLibrary::from_descriptions` L420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L420-L454) · [`TileLibrary::library` L457](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L457-L459) · [`library_dump` L465](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L465-L472) · [`list_bytecode_versions` L481](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L481-L501) · [`ll_defines` L549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L549-L591) · [`balanced_parameter_list` L594](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L594-L609) · [`split_top_level` L612](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L612-L632) · [`parameter_type` L636](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L636-L660) · [`llvm_type_matches` L666](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L666-L671) · [`expected_type_text` L674](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L674-L679) · [`check_implementation_symbols` L684](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L684-L753) · [`find_tileiras` L765](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L765-L770) · [`description_version` L778](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L778-L784) · [`no_library_exit_code` L789](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L789-L791) · [`create_tile_lib_command` L794](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L794-L807) · [`provider_tile_lib_command` L812](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L812-L825) · [`render_command` L827](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L827-L829) · [`explain_no_library` L834](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L834-L896)

</details>
