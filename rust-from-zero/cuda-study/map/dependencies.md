# 一个包为什么要依赖另一个包

[导图首页](README.md) · [同名包与特性实验](cargo-lab.md) · [全部关系矩阵](matrix.svg) · [跳到 17 组边界问题](#outside) · [逐段笔记](../walk/README.md)

**第一次读，先选两点。** 从 [cuda-device](#p8) 到 [cuda-macros](#p12) 没有主机加载接口，换成 [cuda-host](#p9) 就会打开。再对读 [cargo-oxide](#p6) 到 [rustc_codegen_cuda](#p47)，这两个协作紧密的包之间连一条普通依赖路径都没有。前一个例子要查特性，后一个例子要查命令行参数、谁来装载插件。

[![四个工作区与同名发布来源的有向依赖图](workspaces.svg)](workspaces.svg)

图上数字按清单统计。105 条声明在各自工作区内，跨工作区或指向单列发布包的有 30 条。只统计这里列出的 51 个主要包与同名发布包。箭头从使用方指向依赖方。[后端的根清单补丁](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21)会把后端这份解析图中按版本请求的发布包换成本地实现。

## 从这些关系反推分层

1. **先看共享类型。** `cuda-repr` 同时被 `cuda-core` 和 `cuda-device` 引用。设备原子需要与整数共享二进制表示，[实现 DeviceRepr](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/atomic.rs#L179-L187) 就能满足这一层要求。如果改成让设备端依赖完整主机包，就会额外引入驱动绑定与对象文件读取。
2. **再看哪些包有很多使用者，却几乎不向上依赖。** 在所列范围内，`dialect-mir` 和 `reserved-oxide-symbols` 分别有九个默认直接使用者，自身都没有指向其他所列包的普通依赖。前者承载类型和操作，后者保留命名规则。改动这些接口要反向检查多个消费者。
3. **找负责选择策略的地方。** `cuda-oxide-codegen` 有 15 个图内默认直接依赖，既认识保留语义的方言，也接入变换、验证和输出。看 [准备阶段](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L182-L215) 与 [降到 LLVM 方言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs#L33-L54)，可以判断哪些检查必须放在高层信息消失之前。
4. **最后，追查没有画出的连接。** `oxide-tile-provider` 在本图内没有默认直接使用者。[生成一份独立清单](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L55-L74) 后它才被引入。只靠清单入度删掉这样的包会破坏动态链接提供者路线。

[![51 个主要包与一个同名来源，按单包默认解析统计直接关系](dependencies.svg)](dependencies.svg)

## 怎么核对

- **清单矩阵**按行读取声明方，按列查依赖。蓝色圆点为普通依赖，橙色菱形为可选，紫色方框为开发依赖。`cuda-host` 对发布包同时有普通和开发两条，因此共 135 条声明、134 对包。120 条普通、3 条可选、12 条开发。按来源有 128 条路径、7 条注册表声明。
- **解析图**为 Windows MSVC 每个主要包单独采集五种 `cargo tree`，共 255 份。默认直接使用者按各自作根统计。最短路径只在起点那份解析图里计算，中途不换根。交互版也能比较关闭默认、全特性、含开发和开发与全特性。[五种配置与复现实验](cargo-lab.md) · [完整解析记录](cargo-graphs.json)。
- **使用依据**中有 129 条给出 Rust 源文件里的直接命名位置，包含重导出、测试、示例和宏。另 6 条仅列清单证据。可定位名称也不能证明这段程序在当前平台被调用。用途是依据代码得出的设计解释。其他外部依赖、构建脚本、运行时 DLL、编译器插件或工具子进程不会自动补成这里的包依赖。

[![135 条直接声明的源和目标](matrix.svg)](matrix.svg)

## 按工作区找包

<a id="ws-host"></a>

### 根工作区

共享主机资源、异步执行和表示契约。工作区排除两个子树，使它们可以独立选择工具链与 Cargo 解析策略。

[`cuda-async`](#p1) · [`cuda-bindings`](#p2) · [`cuda-core`](#p4) · [`cuda-core-derive`](#p3) · [`cuda-repr`](#p356)

<a id="ws-oxide"></a>

### cuda-oxide

把设备定义、导入、优化、输出和检查工具放在同一工作区，主机类型走根目录路径依赖。宏的默认特性在工作区统一关掉，再由具体使用者显式请求。

[`cargo-oxide`](#p6) · [`cuda-artifact-finalizer`](#p7) · [`cuda-device`](#p8) · [`cuda-host`](#p9) · [`cuda-intrinsics`](#p11) · [`cuda-intrinsics-gen`](#p10) · [`cuda-macros`](#p12) · [`cuda-oxide-codegen`](#p14) · [`cuda-oxide-mlir-export`](#p15) · [`cuda-target-spec`](#p16) · [`cuda-toolkit-discovery`](#p17) · [`cute-layout`](#p320) · [`cute-rs`](#p321) · [`cutlass-primitives`](#p322) · [`dialect-cute`](#p323) · [`dialect-iket`](#p18) · [`dialect-mir`](#p19) · [`dialect-nvvm`](#p20) · [`dialect-ptx`](#p21) · [`fuzzer`](#p22) · [`iket-lower`](#p30) · [`lean-exporter`](#p31) · [`libnvvm-sys`](#p32) · [`llvm-export`](#p33) · [`mir-importer`](#p34) · [`mir-lower`](#p35) · [`mir-transforms`](#p36) · [`nvjitlink-sys`](#p37) · [`nvvm-transforms`](#p38) · [`oxide-artifacts · 本地`](#p39) · [`oxide-tile-export`](#p40) · [`oxide-tile-provider`](#p42) · [`oxide-tile-provider-sys`](#p41) · [`oxide-tilebc`](#p43) · [`ptx-parse`](#p44) · [`ptx-schedule`](#p45) · [`reserved-oxide-symbols`](#p46)

<a id="ws-rustc"></a>

### 独立后端

rustc 私有接口和动态后端的构建要求独立。清单在本地路径上打补丁，以便后端与 MIR 导入器共用一份产物协议实现。

[`rustc_codegen_cuda`](#p47)

<a id="ws-tile"></a>

### cutile-rs

张量接口、宏、IR、运行时编译、算子和示例在这一侧。高成本的上游转换器包装不在默认成员内。cuTile 与 Oxide 之间可以通过产物协议交换实现。

[`cuda-tile-rs`](#p358) · [`cutile`](#p369) · [`cutile-benchmarks`](#p359) · [`cutile-compiler`](#p364) · [`cutile-examples`](#p365) · [`cutile-ir`](#p366) · [`cutile-kernels`](#p367) · [`cutile-macro`](#p368)

<a id="ws-reg"></a>

### crates.io

图中唯一单列的第三方同名来源。只纳入 oxide-artifacts 0.2.1，便于比较补丁前后。同名、同版本的包来自不同来源时，Rust 类型仍可能不相容。

[`oxide-artifacts · 发布`](#p39000)

<a id="outside"></a>

## 默认依赖里追不到的 17 组关系

下表中的第一项是追踪起点，第二项是想找的对象。每组都先核对默认解析下没有这样的有向路径，再查其他协作方式和工作区约束。

**编译器插件**　[`cargo-oxide`](#p6) → [`rustc_codegen_cuda`](#p47)。cargo-oxide 准备后端动态库，并把路径写入 -Zcodegen-backend。真正装入这个 dylib 的是 rustc，CLI 自身无需链接 rustc_private。　[backend.rs L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/backend.rs#L114) · [codegen_env.rs L426](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L426) · [Cargo.toml L11–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L11-L16)

**新生成的包**　[`cargo-oxide`](#p6) → [`oxide-tile-provider`](#p42)。打包工具替用户写出独立的 cdylib 项目，这份新清单才依赖 provider。运行库导出一个 C 回调入口给汇编器。　[tilelib_provider.rs L58–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L58-L74) · [tilelib_provider.rs L116–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib_provider.rs#L116-L121) · [lib.rs L111–117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L111-L117)

**识别设备标记**　[`rustc_codegen_cuda`](#p47) → [`cuda-device`](#p8)。收集器在用户程序中寻找设备库的定义路径与标记。编译器本体不需要把全部内核 API 链入自己。　[collector.rs L821–822](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L821-L822) · [collector.rs L838–857](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/collector.rs#L838-L857)

**展开后的名字**　[`cuda-macros`](#p12) → [`cuda-host`](#p9)。宏输出带 cuda_host 前缀的代码，名字要在调用方解析。切到含开发项后，宏包为验证实际展开也引入了主机包。　[contract.rs L758–761](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L758-L761) · [Cargo.toml L24–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L24-L35) · [launch_contract_uniform_scalar.rs L61–62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L61-L62)

**展开后的类型**　[`cuda-macros`](#p12) → [`cuda-core`](#p4)。过程宏能生成 cuda_core 的配置类型路径，实际类型检查在使用方进行。开发目标需要这些类型来编译正反例。　[launchers.rs L205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L205) · [Cargo.toml L47–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L47-L57) · [launch_contract_uniform_scalar.rs L58–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L58-L61)

**按定义路径识别**　[`mir-importer`](#p34) → [`cute-rs`](#p321)。导入器匹配 CuTe 类型的完整定义路径，再检查泛型槽和取值。重命名被识别的类型仍可能影响编译器。　[static_config.rs L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L43) · [static_config.rs L314–317](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L314-L317) · [mod.rs L141–148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/block_scaled/mod.rs#L141-L148)

**写入生成文件**　[`cuda-intrinsics-gen`](#p10) → [`cuda-intrinsics`](#p11)。指令生成器把声明写到兄弟包，声明包再 include!。生成流程可以改变这个包的内容，Cargo 编译关系仍是分开的。　[generate.rs L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L16) · [lib.rs L8–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/src/lib.rs#L8-L15)

**同一生成批次**　[`cuda-intrinsics-gen`](#p10) → [`cuda-device`](#p8)。生成器管理设备包下的一组文件。理解指令接口时要反查生成源，单看设备包的直接依赖无法追到生成器。　[generate.rs L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L17) · [async_copy.rs L6–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/generated/async_copy.rs#L6-L13)

**生成翻译规则**　[`cuda-intrinsics-gen`](#p10) → [`mir-importer`](#p34)。翻译器里的部分分派由指令工具生成，编译时再引用方言操作。变更指令签名要一起检查生成物。　[generate.rs L20–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L20-L21) · [tma.rs L64–69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/tma.rs#L64-L69)

**生成降级规则**　[`cuda-intrinsics-gen`](#p10) → [`mir-lower`](#p35)。管理输出目录包括 mir-lower 的转换代码。生成时的工具依赖和编译模板的目标包是两个维度。　[generate.rs L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/generate.rs#L22) · [active_mask.rs L6–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/generated_intrinsics/active_mask.rs#L6-L15)

**借 Tile 库交换**　[`cutile`](#p369) → [`oxide-tile-provider`](#p42)。cuTile 在 JIT 时把选好的 Tile 库送往汇编器。若库带动态 provider，由汇编器请求实现。静态库走预制实现，不要求回调。　[tile_kernel.rs L902–905](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L902-L905) · [tilelib.rs L13–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L13-L20) · [lib.rs L111–117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L111-L117)

**用文件传递接口**　[`cutile-compiler`](#p364) → [`oxide-tilebc`](#p43)。编译器接收已打包的 Tile 库。字节码生成器参与上游打包，消费者通过文件获得接口和实现。　[compile_api.rs L242–252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L242-L252) · [tilelib.rs L11–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L11-L20) · [describe.rs L11–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L11-L19)

**在对象中交换**　[`cuda-host`](#p9) → [`rustc_codegen_cuda`](#p47)。独立后端写宿主对象，运行时解析已嵌入的设备包。跨这个边界需要约定格式和版本，双方可以在不同 Cargo 图里编译。　[embedded.rs L109–111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L109-L111) · [lib.rs L1132–1139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1132-L1139) · [Cargo.toml L18–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21)

**同名的另一来源**　[`cuda-core`](#p4) → [`oxide-artifacts · 本地`](#p39)。cuda-core 直接选择注册表的 0.2.1，本地源码只在单独选包或打补丁的图里出现。若改动本地包后行为未变，先查来源。　[Cargo.toml L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L27) · [Cargo.toml L115–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121) · [Cargo.toml L18–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21)

**由根清单替换**　[`rustc_codegen_cuda`](#p47) → [`oxide-artifacts · 发布`](#p39000)。独立后端作为构建根，把本来指向 crates.io 的两处关系都换到本地。可以切到 mir-importer 单独解析，观察发布版本重新出现。　[Cargo.toml L18–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21) · [Cargo.toml L34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L34) · [Cargo.toml L115–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121)

**同一调用方换根**　[`mir-importer`](#p34) → [`oxide-artifacts · 本地`](#p39)。单查 mir-importer 得到注册表的 0.2.1。把它放进 rustc_codegen_cuda 的解析图，根的补丁会让它与后端共享本地版本。　[Cargo.toml L115–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121) · [Cargo.toml L18–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21)

**清单注释与本次解析**　[`cuda-artifact-finalizer`](#p7) → [`oxide-artifacts · 发布`](#p39000)。后端补丁的注释提到 finalizer。本快照下，从 cuda-artifact-finalizer 的普通依赖不能到达 oxide-artifacts。实际在后端图里指向本地副本的是后端本身和 mir-importer。　[Cargo.toml L18–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21) · [Cargo.toml L11–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L11-L20)

## 逐条看声明与使用证据

<a id="p1"></a>

### cuda-async

把惰性描述、调度、事件唤醒和完成后资源回收分离。提前丢弃 Future 时，已入队工作必须保留分配和访问记录。用额外状态换取 CPU 不必同步等待。

[工作区](#ws-host) · [清单逐段笔记](../walk/packages/cuda-async/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-async/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 5 · 关闭默认 2 / 5 · 全特性 2 / 5 · 含开发 2 / 5 · 开发与全特性 2 / 5。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cutile`](#p369) · [`cutile-benchmarks`](#p359) · [`cutile-compiler`](#p364) · [`cutile-examples`](#p365)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-core`](#p4) | 普通 · 保持底层所有权 | 异步对象需要持有真实的 RawDeviceBuffer。Future 被丢弃时，是否还能释放这块存储取决于提交状态与在途访问。 | [声明 L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml#L14) · [device_box.rs L24–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_box.rs#L24-L26) |
| [`cuda-bindings`](#p2) | 普通 · 探查图捕获 | 提交路径先向驱动查询流是否正在捕获。这里需要驱动原始状态码，不能只把操作包装成一次 await。 | [声明 L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml#L16) · [device_future.rs L111–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L111-L116) |

<a id="p2"></a>

### cuda-bindings

读 cuda.h 和 curand.h 生成 Rust 声明及动态符号表，把编译时看得见的函数与驱动运行时实际提供的函数区分开。加载库失败和库中缺少个别符号走不同错误码，调用者仍要维护裸指针契约。

[工作区](#ws-host) · [清单逐段笔记](../walk/packages/cuda-bindings/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-bindings/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-async`](#p1) · [`cuda-core`](#p4) · [`cutile-examples`](#p365)

<a id="p4"></a>

### cuda-core

把上下文、流、显存与模块组织成带所有权的对象。用同一分配身份追踪不同视图，在主机提交点核对跨流冲突。分配级保护会保守拒绝部分不相交的操作。

[工作区](#ws-host) · [清单逐段笔记](../walk/packages/cuda-core/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-core/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 4 / 4 · 关闭默认 4 / 4 · 全特性 4 / 4 · 含开发 4 / 4 · 开发与全特性 4 / 4。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-async`](#p1) · [`cuda-host`](#p9) · [`cutile`](#p369) · [`cutile-benchmarks`](#p359) · [`cutile-compiler`](#p364) · [`cutile-examples`](#p365)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-bindings`](#p2) | 普通 · 启动驱动调用 | 把网格、线程块、共享内存、流和参数表按驱动 ABI 交给 cuLaunchKernel，错误处理与资源策略留在上层。 | [声明 L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L16) · [api.rs L56–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L56-L67) |
| [`cuda-core-derive`](#p3) | 普通 · 派生复制契约 | 从核心包重导出 DeviceCopy 派生宏。语法树处理留在 proc-macro 包，使用者可以从一个路径取得 trait 和派生入口。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L17) · [lib.rs L43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L43) |
| [`cuda-repr`](#p356) | 普通 · 共享位表示 | 核心包重导出 DeviceRepr。主机端能按表示转换设备缓冲的元素类型，设备端也能实现同一个小 trait。 | [声明 L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L18) · [lib.rs L37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/lib.rs#L37) |
| [`oxide-artifacts · 发布`](#p39000) | 普通 · 读取对象中的包 | 从当前程序或给定二进制的字节取出 OwnedArtifactBundle。清单显式请求 object-read，实际开启的 feature 还要看解析结果。 | [声明 L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L27) · [embedded.rs L69–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/embedded.rs#L69-L70) |

<a id="p3"></a>

### cuda-core-derive

让编译器逐字段检查 DeviceCopy 的要求，减少用户重复写不安全标记的机会。它解决跨设备复制资格，不能替代启动时的指针、长度或流检查。

[工作区](#ws-host) · [清单逐段笔记](../walk/packages/cuda-core-derive/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-core-derive/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-core`](#p4)

<a id="p356"></a>

### cuda-repr

把元素表示能否互换独立为 no_std 契约，避免设备代码为了理解表示就引入完整驱动依赖。等宽仍不足以推出有效位模式与析构规则兼容。

[工作区](#ws-host) · [清单逐段笔记](../walk/packages/cuda-repr/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-repr/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-core`](#p4) · [`cuda-device`](#p8)

<a id="p6"></a>

### cargo-oxide

在 Cargo 外层协调工具链、后端、目标架构与构建指纹。将影响产物的选项传给编译器，避免构建缓存复用错误版本。它是编排入口，不执行用户算法。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cargo-oxide/Cargo.md) · [入口逐段笔记](../walk/packages/cargo-oxide/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 9 / 12 · 关闭默认 9 / 12 · 全特性 9 / 12 · 含开发 9 / 12 · 开发与全特性 9 / 12。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-artifact-finalizer`](#p7) | 普通 · 确认工具身份 | 物化前发现 Finalizer，并可用握手数据约束工具选择。命令行与实际编译共享同一个校验点。 | [声明 L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L22) · [工作区 L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L96) · [materialize.rs L304–305](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/materialize.rs#L304-L305) |
| [`libnvvm-sys`](#p32) | 普通 · 检查 NVVM 库 | 诊断命令主动尝试动态加载 libNVVM，单独定位工具缺失，避免把后面的 IR 错误与加载失败混为一谈。 | [声明 L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L23) · [工作区 L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L112) · [doctor.rs L542–546](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/doctor.rs#L542-L546) |
| [`nvjitlink-sys`](#p37) | 普通 · 检查链接库 | 独立探测 nvJitLink，回答系统能否进行设备链接。能加载 NVVM 还不足以证明链接器可用。 | [声明 L24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L24) · [工作区 L113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L113) · [doctor.rs L557–561](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/doctor.rs#L557-L561) |
| [`oxide-artifacts · 发布`](#p39000) | 普通 · 传递编译选项 | 按共同格式读取随产物输出的编译选项，保留目标和调试策略，让后续消费端可核对。 | [声明 L25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L25) · [工作区 L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121) · [interop.rs L472–474](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L472-L474) |
| [`oxide-tile-export`](#p40) | 普通 · 解释导出描述 | 进入 tilelib 时，需要与宏及后端共用 TileExportDesc、ABI 参数种类和描述文件后缀。 | [声明 L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L26) · [工作区 L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L124) · [tilelib.rs L45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L45) |
| [`oxide-tilebc`](#p43) | 普通 · 写 Tile 字节码 | 用统一的 Declaration、Implementation、Library 和版本定义生成接口与实现，命令行无需自己拼二进制字段。 | [声明 L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L27) · [工作区 L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L128) · [tilelib.rs L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/tilelib.rs#L46) |
| [`ptx-parse`](#p44) | 普通 · 查证 PTX 目标 | 从生成物的 .target 取出实际架构。命令行上的目标只是请求，后端可能作调整。 | [声明 L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L28) · [工作区 L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135) · [interop.rs L386–398](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/interop.rs#L386-L398) |
| [`ptx-schedule`](#p45) | 普通 · 发起多轮扰动 | 把调度实验选项交给 run_campaign。基线、种子与结果判定集中在同一库，CLI 负责入参和退出状态。 | [声明 L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L29) · [工作区 L136](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L136) · [main.rs L1011–1014](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/main.rs#L1011-L1014) |
| [`reserved-oxide-symbols`](#p46) | 普通 · 约定握手变量 | 前端设置物化及工具来源环境变量，后端用同一组常量读取，降低两端拼写漂移的风险。 | [声明 L30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml#L30) · [工作区 L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114) · [materialize.rs L12–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/materialize.rs#L12-L15) |

<a id="p7"></a>

### cuda-artifact-finalizer

在无需创建驱动上下文的阶段处理 NVVM IR 与 LTOIR 的收尾工作。分离链接和模块执行，便于离线构建和复用。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-artifact-finalizer/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-artifact-finalizer/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 3 / 5 · 关闭默认 3 / 5 · 全特性 3 / 5 · 含开发 3 / 5 · 开发与全特性 3 / 5。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cargo-oxide`](#p6) · [`cuda-host`](#p9) · [`mir-importer`](#p34) · [`oxide-tile-provider`](#p42) · [`rustc_codegen_cuda`](#p47)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`libnvvm-sys`](#p32) | 普通 · 同根加载 NVVM | 按工具包根目录配对 libdevice 和 libNVVM，宿主工具加载 provider 时可指定自己的工具包。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L12) · [工作区 L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L112) · [nvvm.rs L44–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L44-L52) |
| [`nvjitlink-sys`](#p37) | 普通 · 规范链接输入 | 在调用 nvJitLink 前统一解释 PTX 的终止符与字节范围，避免摘要和链接器看到不同输入。 | [声明 L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L13) · [工作区 L113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L113) · [link.rs L320–325](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L320-L325) |
| [`ptx-parse`](#p44) | 普通 · 清点可启动入口 | 从 PTX 的可调用项中只取 .entry。设备辅助函数即使同名可见也不能充当可启动内核。 | [声明 L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L14) · [工作区 L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135) · [entries.rs L132–138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L132-L138) |

<a id="p8"></a>

### cuda-device

将线程标识、独占写入、共享内存、线程束操作和设备指令暴露给内核。限制索引构造能把写入纪律放进类型，但仍需可信的启动几何。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-device/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-device/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 4 · 关闭默认 2 / 4 · 全特性 2 / 4 · 含开发 2 / 4 · 开发与全特性 2 / 4。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-host`](#p9) · [`cute-rs`](#p321) · [`cutlass-primitives`](#p322)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-macros`](#p12) | 普通 · 导出设备宏 | 内核作者从 cuda-device 取得宏。工作区为这条路径关闭宏的默认 host 特性，纯设备包可以只引入描述与命名工具。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml#L17) · [工作区 L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L102) · [lib.rs L15–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/lib.rs#L15-L20) |
| [`cuda-repr`](#p356) | 普通 · 原子与整数同布局 | 透明包装的设备原子类型为底层整数实现 DeviceRepr，允许更换缓冲的元素视图，仍需遵守原子的别名规则。 | [声明 L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml#L20) · [atomic.rs L187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/atomic.rs#L187) |

<a id="p9"></a>

### cuda-host

将宏推导的参数类型映射到驱动需要的指针、长度和标量，查找二进制内嵌的设备程序。负责衔接两侧表示，不判断算子数学结果。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-host/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-host/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 6 / 15 · 关闭默认 6 / 15 · 全特性 7 / 16 · 含开发 6 / 15 · 开发与全特性 7 / 16。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-device`](#p8) | 普通 · 验证原子视图 | 清单列作普通依赖。可直接定位的显式引用在 async 集成测试中，用原子视图验证提交后底层缓冲能否保持有效。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L12) · [工作区 L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L95) · [shared_launch_lifetimes.rs L87–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/tests/shared_launch_lifetimes.rs#L87-L90) |
| [`cuda-macros`](#p12) | 普通 · 生成主机入口 | 显式请求 host，重导出同步启动和模块宏。async 特性还会开放懒提交的启动宏。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L17) · [工作区 L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L102) · [lib.rs L175–184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L175-L184) |
| [`cuda-core`](#p4) | 普通 · 装入主机上下文 | 在加载层使用核心包的 CudaContext、CudaModule 与驱动错误，让产物选择和底层资源生命周期分开处理。 | [声明 L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L18) · [工作区 L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L110) · [ltoir.rs L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L90) |
| [`cuda-artifact-finalizer`](#p7) | 普通 · 补完 NVVM 产物 | 运行时选择到待编译 IR 后再发现 NVVM 编译器。复用离线物化使用的工具发现和选项模型。 | [声明 L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L19) · [工作区 L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L96) · [ltoir.rs L279–282](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L279-L282) |
| [`ptx-parse`](#p44) | 普通 · 诊断泛型入口 | 提取合并 PTX 中的 .entry 建立诊断索引，避免把 .func 算进类型 ID 查找。 | [声明 L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L20) · [工作区 L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135) · [entry_registry.rs L131–138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/entry_registry.rs#L131-L138) |
| [`oxide-artifacts · 发布`](#p39000) | 普通 · 解包宿主文件 | 读取二进制中的设备产物，再按模块、入口和目标决定可装载版本。与 cuda-core 共享发布包的类型身份。 | [声明 L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L22) · [工作区 L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121) · [embedded.rs L109–111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded.rs#L109-L111) |
| [`cuda-async`](#p1) | 可选 · 适配异步切片 | 打开 async 后为 DeviceBox 切片实现内核参数接口。默认启动路径可省掉异步执行层。 | [声明 L24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L24) · [工作区 L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L111) · [launch.rs L565–568](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/launch.rs#L565-L568) |
| [`oxide-artifacts · 发布`](#p39000) | 开发 · 构造测试产物 | 开发项供测试构造嵌入对象的输入。这里是带 Unix 路径接口的映射文件测试，Windows 解析到声明不代表会执行这个测试。 | [声明 L38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L38) · [工作区 L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121) · [mapped_image.rs L284–288](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/embedded/mapped_image.rs#L284-L288) |

[结合构建根对照实际来源与特性](cargo-lab.md)

<a id="p11"></a>

### cuda-intrinsics

生成底层固有函数及 ABI 目录，向不同编译阶段提供共同的指令身份。实际是否能发出该指令还取决于目标和降低路径。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-intrinsics/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-intrinsics/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

<a id="p10"></a>

### cuda-intrinsics-gen

从上游定义和项目规则抽取指令信息，确定性地产生声明和分派表。改生成规则后可以重建多处派生文件，代价是多了一致性验收环节。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-intrinsics-gen/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-intrinsics-gen/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 2 · 关闭默认 2 / 2 · 全特性 2 / 2 · 含开发 2 / 2 · 开发与全特性 2 / 2。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-target-spec`](#p16) | 普通 · 核对目标下限 | 查询 SM 首次可由哪个 PTX 版本表示，拒绝硬件下限和指令集版本自相矛盾的记录。 | [声明 L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml#L14) · [工作区 L76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L76) · [targets.rs L42–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/resolve/targets.rs#L42-L53) |
| [`ptx-parse`](#p44) | 普通 · 解析指令模板 | 共享 PTX 文档、解析错误和顶层拆分规则，让寄存器列表内部的逗号保留在同一操作数中。 | [声明 L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml#L19) · [工作区 L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135) · [ptx.rs L6](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/src/ptx.rs#L6) |

<a id="p12"></a>

### cuda-macros

从一次 kernel 声明同时生成设备标记和主机接口，避免手工维护两份签名。宏只看到语法，还要靠编译期 trait 与运行时检查核实真实类型和值。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-macros/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-macros/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 2 · 关闭默认 2 / 2 · 全特性 2 / 2 · 含开发 6 / 17 · 开发与全特性 6 / 17。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-device`](#p8) · [`cuda-host`](#p9)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`reserved-oxide-symbols`](#p46) | 普通 · 生成保留符号 | 生成常量内存符号时调用共享命名器。代码生成与运行时可以按协议恢复名称。 | [声明 L42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L42) · [工作区 L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114) · [constants.rs L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/constants.rs#L13) |
| [`oxide-tile-export`](#p40) | 普通 · 序列化导出签名 | tile_export 按共享词汇构建导出描述。宏可以只产出元数据，重型字节码工具留给后续阶段。 | [声明 L45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L45) · [工作区 L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L124) · [tile_export.rs L16–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L16-L19) |
| [`cutlass-primitives`](#p322) | 开发 · 编译描述符样例 | 测试用实际 TensorMap 和布局实例验证 grid_constant 参数形式，使用方能及早发现宏生成签名漂移。 | [声明 L48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L48) · [工作区 L84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L84) · [grid_constant_arguments.rs L7–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/grid_constant_arguments.rs#L7-L9) |
| [`cuda-host`](#p9) | 开发 · 解析主机展开 | 编译测试需要真实 RowWidth 与主机入口，并显式请求 async。由此出现回到 cuda-macros 的开发依赖环。 | [声明 L55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L55) · [工作区 L97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L97) · [launch_contract_uniform_scalar.rs L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L62) |
| [`cuda-core`](#p4) | 开发 · 检查启动维数 | 把核心包的二维 LaunchConfig 传给生成的 prepare 方法，能在类型检查时发现维数不匹配。 | [声明 L56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L56) · [工作区 L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L110) · [launch_contract_uniform_scalar.rs L61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L61) |
| [`cuda-device`](#p8) | 开发 · 验证设备语法 | 通过设备包公开的 Uniform、DisjointSlice 和宏编译样例，验证用户从设备入口实际看到的接口。 | [声明 L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L57) · [工作区 L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L95) · [launch_contract_uniform_scalar.rs L12–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/launch_contract_uniform_scalar.rs#L12-L14) |

[结合构建根对照实际来源与特性](cargo-lab.md)

<a id="p14"></a>

### cuda-oxide-codegen

组织从已导入 IR 到设备产物的准备、验证、降低和工具调用。接口与 rustc 分开，为其他前端复用后端留出位置，内部 IR 仍要匹配仓库修订。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-oxide-codegen/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-oxide-codegen/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 15 / 17 · 关闭默认 15 / 17 · 全特性 15 / 17 · 含开发 15 / 17 · 开发与全特性 15 / 17。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`mir-importer`](#p34)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-target-spec`](#p16) | 普通 · 解算目标架构 | 把目标字符串与设备提示交给统一 SM 下限策略，使架构选择与后面指令能力验证共享口径。 | [声明 L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L14) · [工作区 L76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L76) · [lib.rs L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lib.rs#L146) |
| [`ptx-parse`](#p44) | 普通 · 编辑发射的 PTX | 对 PTX 完成语法解析后再按位置编辑，保护指令之外的文本和嵌套参数。 | [声明 L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L16) · [工作区 L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135) · [ptx.rs L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/ptx.rs#L18) |
| [`dialect-mir`](#p19) | 普通 · 识别 MIR 函数 | 按操作类型读取 MirFuncOp，对前端构造的模块做结构化检查，避免从文本外形推断函数。 | [声明 L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L18) · [工作区 L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86) · [api.rs L378](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/api.rs#L378) |
| [`lean-exporter`](#p31) | 普通 · 插入证明检查 | 在准备阶段将带验证要求的内核交给 Lean 导出与检查路径，错误归到验证阶段，保留其消息。 | [声明 L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L19) · [工作区 L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L82) · [prep.rs L210–215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L210-L215) |
| [`dialect-iket`](#p18) | 普通 · 保留事件语义 | 在代码生成末段识别 mark、range 与 token 等操作，保留在高层选择插桩策略的机会。 | [声明 L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L20) · [工作区 L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L87) · [iket.rs L10–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L10-L17) |
| [`dialect-nvvm`](#p20) | 普通 · 落到内联 PTX | 晚期插桩可产生 NVVM 方言的 InlinePtxOp。这个方向从语义事件通往设备端表示。 | [声明 L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L21) · [工作区 L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89) · [iket.rs L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L22) |
| [`dialect-cute`](#p323) | 普通 · 检查 CuTe 操作 | 交给方言自己的语义检查器验证模块。能构造操作与满足拷贝、布局和协作约束是两道不同检查。 | [声明 L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L22) · [工作区 L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L85) · [pipeline.rs L1031–1034](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L1031-L1034) |
| [`cuda-oxide-mlir-export`](#p15) | 普通 · 选择 MLIR 导出 | 外部消费者要读取特定 MLIR 形式。渲染和兼容配置下沉到单独出口，主流程仍能选择原生路径。 | [声明 L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L23) · [工作区 L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L81) · [pipeline.rs L36–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L36-L39) |
| [`iket-lower`](#p30) | 普通 · 安排插桩元数据 | 复用占位 PTX、事件编码和规划逻辑，让何时插入与如何编码分别演进。 | [声明 L24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L24) · [工作区 L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L91) · [iket.rs L23–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/iket.rs#L23-L27) |
| [`mir-lower`](#p35) | 普通 · 降到 LLVM 方言 | 把 FMA 收缩开关、指令后端和模块消歧标识一并传下去。上层选策略，转换层处理每个操作。 | [声明 L25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L25) · [工作区 L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L90) · [lower.rs L42–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/lower.rs#L42-L49) |
| [`mir-transforms`](#p36) | 普通 · 选择展开策略 | 根据准备选项区分只处理显式展开提示和同时启用自动展开，复用同一分析状态。 | [声明 L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L26) · [工作区 L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L93) · [prep.rs L267–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L267-L269) |
| [`llvm-export`](#p33) | 普通 · 统一外部声明 | 把设备外部函数的签名适配到 LLVM 导出器要求的接口，输出端无需认识全部上层结构。 | [声明 L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L27) · [工作区 L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78) · [export.rs L73–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/export.rs#L73-L77) |
| [`libnvvm-sys`](#p32) | 普通 · 定位设备数学库 | 尝试定位 libdevice，将可用性带入后续编译选择。查找与真正链接是分开的阶段。 | [声明 L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L28) · [工作区 L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L112) · [pipeline.rs L503](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L503) |
| [`nvvm-transforms`](#p38) | 普通 · 适配 NVVM 版本 | 把已经生成的操作转到目标 NVVM 方言与能力允许的形式，后续序列化才有稳定输入。 | [声明 L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L29) · [工作区 L94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L94) · [pipeline.rs L637–640](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/pipeline.rs#L637-L640) |
| [`reserved-oxide-symbols`](#p46) | 普通 · 共享指针策略 | 按共享名字读取短指针开关，避免命令行写入和后端读取两套变量名。 | [声明 L36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml#L36) · [工作区 L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114) · [options.rs L95–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/options.rs#L95-L97) |

<a id="p15"></a>

### cuda-oxide-mlir-export

按输出配置映射并打印 MLIR。不同消费者只接受各自的操作与属性集合，映射失败要在交付下游前暴露。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-oxide-mlir-export/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-oxide-mlir-export/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 6 / 6 · 关闭默认 6 / 6 · 全特性 6 / 6 · 含开发 6 / 6 · 开发与全特性 6 / 6。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`dialect-mir`](#p19) | 普通 · 映射 MIR 元素类型 | MLIR 发射需要区分源方言的半精度类型，保留决定目标指令及数据形状的信息。 | [声明 L15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L15) · [工作区 L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86) · [elementwise.rs L302](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tensor/elementwise.rs#L302) |
| [`dialect-nvvm`](#p20) | 普通 · 分派矩阵操作 | 按注册的 RegisterMmaOp 标识分派发射逻辑，语义操作和目标表示之间保留检查点。 | [声明 L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L16) · [工作区 L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89) · [profile.rs L237–239](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/profile.rs#L237-L239) |
| [`dialect-cute`](#p323) | 普通 · 推断协作拷贝宽度 | 从 CuTe 方言取得元素宽度，导出时据此选择合法的协作拷贝路径。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L17) · [工作区 L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L85) · [cooperative.rs L45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L45) |
| [`cute-layout`](#p320) | 普通 · 限制静态枚举 | 调用布局检查的统一规模上限，防止大布局在静态验证时产生失控的枚举成本。 | [声明 L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L18) · [工作区 L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L83) · [ldmatrix.rs L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L90) |
| [`llvm-export`](#p33) | 普通 · 识别数组和向量 | MLIR 输出仍可能遇到 LLVM 方言的数组或向量。转换先判别确切类型再按目标语义渲染。 | [声明 L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L19) · [工作区 L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78) · [primitives.rs L195–200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/primitives.rs#L195-L200) |
| [`reserved-oxide-symbols`](#p46) | 普通 · 辨认设备导出 | 借共享谓词判断源符号是否已经具备设备身份，避免跨出口后命名不一致。 | [声明 L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml#L20) · [工作区 L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114) · [core.rs L226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/mir/core.rs#L226) |

<a id="p16"></a>

### cuda-target-spec

统一解析 GPU 目标和 PTX 版本下限。把硬件代号、可用指令与工具版本的约束集中起来，避免构建与加载各自猜测。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-target-spec/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-target-spec/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-intrinsics-gen`](#p10) · [`cuda-oxide-codegen`](#p14) · [`libnvvm-sys`](#p32)

<a id="p17"></a>

### cuda-toolkit-discovery

统一查找 CUDA Toolkit 路径。让多个动态加载库共享查找政策，避免分别命中不同安装位置。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cuda-toolkit-discovery/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-toolkit-discovery/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`libnvvm-sys`](#p32) · [`nvjitlink-sys`](#p37)

<a id="p320"></a>

### cute-layout

用形状和步长表达坐标到存储位置的映射，组合、切分、求逆都复用同一套代数。布局能脱离实际 GPU 测试，减少手算地址散落到内核中的机会。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cute-layout/Cargo.md) · [入口逐段笔记](../walk/packages/cute-layout/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-mlir-export`](#p15) · [`cute-rs`](#p321) · [`dialect-cute`](#p323) · [`mir-importer`](#p34)

<a id="p321"></a>

### cute-rs

让用户用张量视图、拷贝和 MMA 原语、操作数角色与流水线类型表达硬件计算。布局错误可以提前暴露，线程集体是否全部到达仍要单独保证。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cute-rs/Cargo.md) · [入口逐段笔记](../walk/packages/cute-rs/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 6 · 关闭默认 2 / 6 · 全特性 3 / 10 · 含开发 3 / 17 · 开发与全特性 4 / 17。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cute-layout`](#p320) | 普通 · 计算持久化分块 | 用 grouped-M 布局将线性工作编号映射到二维输出块。调度顺序和布局代数可一起检验。 | [声明 L11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L11) · [工作区 L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L83) · [scheduler.rs L352](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/utils/scheduler.rs#L352) |
| [`cuda-device`](#p8) | 普通 · 共享线程束操作 | 从设备库调用 shuffle_sync，把指定通道的值广播到参与线程，集体算法避免直接拼 PTX。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L12) · [工作区 L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L95) · [arch.rs L73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/arch.rs#L73) |
| [`cuda-core`](#p4) | 可选 · 允许主机传描述符 | 打开 host 特性才让 TensorMap 实现核心包的 DeviceCopy。纯设备路径无需承担主机接口依赖。 | [声明 L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L13) · [工作区 L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L110) · [mod.rs L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/src/nvgpu/cpasync/mod.rs#L101) |
| [`cuda-host`](#p9) | 开发 · 补足宏生成路径 | 清单注释说明混合工作区检查会让示例展开主机元数据。主机包用作开发依赖，在测试图里能看到这条边。 | [声明 L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml#L21) · [工作区 L97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L97) |

<a id="p322"></a>

### cutlass-primitives

提供入口属性和接近指令的类型化原语，供显式控制硬件的代码使用。它与完整的 CuTe 张量抽象有不同的职责范围。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/cutlass-primitives/Cargo.md) · [入口逐段笔记](../walk/packages/cutlass-primitives/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 1 / 5 · 关闭默认 1 / 5 · 全特性 2 / 9 · 含开发 2 / 16 · 开发与全特性 3 / 16。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-device`](#p8) | 普通 · 发出异步拷贝 | 把按字节数分类的拷贝原语接到设备库的 cp.async 封装上。高层继续负责共享内存地址与阶段调度。 | [声明 L11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L11) · [工作区 L95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L95) · [async_copy.rs L30–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/async_copy.rs#L30-L32) |
| [`cuda-core`](#p4) | 可选 · 主机编码 TMA | host 特性引入核心包的驱动接口，将 TensorMap 的主机编码能力与设备原语分开。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L12) · [工作区 L110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L110) · [tma.rs L10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/src/host/tma.rs#L10) |
| [`cuda-host`](#p9) | 开发 · 支持混合特性测试 | 宏测试在特性合并时也会生成主机端引用。清单把相关包放在开发图，默认设备图保持精简。 | [声明 L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml#L22) · [工作区 L97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L97) |

<a id="p323"></a>

### dialect-cute

将布局和操作数角色保留到 IR，在交付 CUTLASS 前检查整个模块，避免局部类型正确的片段拼接出不兼容的计算。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/dialect-cute/Cargo.md) · [入口逐段笔记](../walk/packages/dialect-cute/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 2 · 关闭默认 2 / 2 · 全特性 2 / 2 · 含开发 2 / 2 · 开发与全特性 2 / 2。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14) · [`cuda-oxide-mlir-export`](#p15) · [`mir-importer`](#p34)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cute-layout`](#p320) | 普通 · 检验布局对齐 | 从共享布局代数获得相位对齐并与相应操作要求比较，形状相符仍可能不满足硬件前提。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml#L17) · [工作区 L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L83) · [epilogue.rs L275–277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/attributes/epilogue.rs#L275-L277) |
| [`dialect-mir`](#p19) | 普通 · 检验拷贝指针 | 寄存器到全局内存的操作需要核对 MIR 指针、元素类型与地址空间，避免把布局正确等同于地址合法。 | [声明 L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml#L20) · [工作区 L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86) · [global.rs L8](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/copy/global.rs#L8) |

<a id="p18"></a>

### dialect-iket

记录在内核中希望观察的事件及其语义，暂不绑定采样手段。后端因此可以决定消除观测点或插入具体记录动作。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/dialect-iket/Cargo.md) · [入口逐段笔记](../walk/packages/dialect-iket/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14) · [`iket-lower`](#p30) · [`mir-importer`](#p34)

<a id="p19"></a>

### dialect-mir

用 Pliron 操作、类型与属性保存 Rust MIR 中的控制流、内存和类型信息。它给多个优化和检查过程提供共同表示，避免每个过程直接依赖 rustc 内部对象。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/dialect-mir/Cargo.md) · [入口逐段笔记](../walk/packages/dialect-mir/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14) · [`cuda-oxide-mlir-export`](#p15) · [`dialect-cute`](#p323) · [`dialect-nvvm`](#p20) · [`lean-exporter`](#p31) · [`mir-importer`](#p34) · [`mir-lower`](#p35) · [`mir-transforms`](#p36) · [`rustc_codegen_cuda`](#p47)

<a id="p20"></a>

### dialect-nvvm

为 GPU 专属操作提供明确的语义节点，让验证和变换能够识别特殊寄存器、同步及指令约束，避免依赖后期字符串匹配。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/dialect-nvvm/Cargo.md) · [入口逐段笔记](../walk/packages/dialect-nvvm/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 1 / 1 · 关闭默认 1 / 1 · 全特性 1 / 1 · 含开发 1 / 1 · 开发与全特性 1 / 1。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14) · [`cuda-oxide-mlir-export`](#p15) · [`lean-exporter`](#p31) · [`mir-importer`](#p34) · [`mir-lower`](#p35) · [`rustc_codegen_cuda`](#p47)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`dialect-mir`](#p19) | 普通 · 限制指针原子操作 | 原子操作验证时检查 MIR 指针的地址空间。前端类型一直参与合法性判定。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml#L12) · [工作区 L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86) · [atomic.rs L157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/src/ops/atomic.rs#L157) |

<a id="p21"></a>

### dialect-ptx

把 PTX 文本投影成结构化操作，在保留源码关系的同时支持指令级分析。与直接面向 Rust 的 MIR 方言处在不同阶段。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/dialect-ptx/Cargo.md) · [入口逐段笔记](../walk/packages/dialect-ptx/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 1 / 1 · 关闭默认 1 / 1 · 全特性 1 / 1 · 含开发 1 / 1 · 开发与全特性 1 / 1。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`ptx-schedule`](#p45)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`ptx-parse`](#p44) | 普通 · 保存可调用项类别 | 把解析器的 Entry 和 Function 转成方言属性，使后续分析无须重新识别 PTX 指令前缀。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml#L17) · [工作区 L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135) · [attributes.rs L24–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/attributes.rs#L24-L29) |

<a id="p22"></a>

### fuzzer

通过适配器和轨迹接口比较编译结果。内部 rustlantis 是独立生成工具，不作为业务运行时的 Cargo 依赖。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/fuzzer/Cargo.md) · [入口逐段笔记](../walk/packages/fuzzer/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

<a id="p30"></a>

### iket-lower

把语义事件、目标能力与兼容策略合成插桩计划，编码事件名和元数据。将测量策略与被测内核分离，便于比较不同观测开销。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/iket-lower/Cargo.md) · [入口逐段笔记](../walk/packages/iket-lower/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 1 / 1 · 关闭默认 1 / 1 · 全特性 1 / 1 · 含开发 1 / 1 · 开发与全特性 1 / 1。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`dialect-iket`](#p18) | 普通 · 编码事件载荷 | 在 CUBIN 事件元数据编码中复用方言的载荷类型，避免另造一套编号口径。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml#L12) · [工作区 L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L87) · [metadata.rs L9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/src/metadata.rs#L9) |

<a id="p31"></a>

### lean-exporter

将受支持的标量 MIR 子集导出给 Lean 验证模型。证明范围受可翻译操作和显式前提限制，不能从单个证明推出整个程序正确。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/lean-exporter/Cargo.md) · [入口逐段笔记](../walk/packages/lean-exporter/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 2 · 关闭默认 2 / 2 · 全特性 2 / 2 · 含开发 2 / 2 · 开发与全特性 2 / 2。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`dialect-mir`](#p19) | 普通 · 恢复高层值形状 | 翻译程序时保留切片、结构、枚举与指针种类。只有低层机器整数就很难恢复这些验证条件。 | [声明 L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml#L16) · [工作区 L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86) · [program.rs L15–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L15-L18) |
| [`dialect-nvvm`](#p20) | 普通 · 翻译硬件同步 | 从 NVVM 方言识别集群屏障与作用域原子操作，使同步参与语义翻译。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml#L17) · [工作区 L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89) · [program.rs L19–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L19-L25) |

<a id="p32"></a>

### libnvvm-sys

运行时装载 NVVM 编译接口，将 NVIDIA 编译库的存在性与主程序编译分离。此层仍需维护 C ABI 和资源释放顺序。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/libnvvm-sys/Cargo.md) · [入口逐段笔记](../walk/packages/libnvvm-sys/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 2 · 关闭默认 2 / 2 · 全特性 2 / 2 · 含开发 2 / 2 · 开发与全特性 2 / 2。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cargo-oxide`](#p6) · [`cuda-artifact-finalizer`](#p7) · [`cuda-oxide-codegen`](#p14)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-toolkit-discovery`](#p17) | 普通 · 定位动态编译库 | 使用工具包发现器产生 libNVVM 候选路径，FFI 层再负责加载并解析导出符号。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml#L12) · [工作区 L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L77) · [lib.rs L660](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L660) |
| [`cuda-target-spec`](#p16) | 普通 · 复用目标类型 | 重导出 CudaArch 和解析错误。工具封装及策略层处理同一种架构标识。 | [声明 L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml#L13) · [工作区 L76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L76) · [lib.rs L61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L61) |

<a id="p33"></a>

### llvm-export

把结构化 LLVM 方言输出成工具链消费的文本 IR。打印器负责语法和属性表示，语义变换由更早的阶段承担。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/llvm-export/Cargo.md) · [入口逐段笔记](../walk/packages/llvm-export/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 1 / 1 · 关闭默认 1 / 1 · 全特性 1 / 1 · 含开发 2 / 4 · 开发与全特性 2 / 4。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14) · [`cuda-oxide-mlir-export`](#p15) · [`mir-importer`](#p34) · [`mir-lower`](#p35) · [`nvvm-transforms`](#p38) · [`rustc_codegen_cuda`](#p47)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`reserved-oxide-symbols`](#p46) | 普通 · 保留参数有效性 | 用约定的属性键标记引用参数，并在后续按同样规则解析参数下标，避免丢失入参约束。 | [声明 L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml#L22) · [工作区 L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114) · [lib.rs L240–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/src/lib.rs#L240-L242) |
| [`libnvvm-sys`](#p32) | 开发 · 实测 PTX 参数存储 | 测试将 LLVM IR 交给真实 libNVVM 检查参数布局，找不到动态库的环境会跳过这一项。 | [声明 L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml#L26) · [工作区 L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L112) · [grid_constant.rs L247–253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/grid_constant.rs#L247-L253) |

<a id="p34"></a>

### mir-importer

把 Rust 编译器提供的具体函数和类型翻译成项目可操作的 IR。翻译阶段需要保留布局、类型与设备固有函数语义，过早丢失会使后续验证无据可依。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/mir-importer/Cargo.md) · [入口逐段笔记](../walk/packages/mir-importer/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 11 / 21 · 关闭默认 11 / 21 · 全特性 11 / 21 · 含开发 11 / 21 · 开发与全特性 11 / 21。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`rustc_codegen_cuda`](#p47)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`llvm-export`](#p33) | 普通 · 传递调试位置 | 把全局变量调试信息挂上操作，之后按 LLVM 导出器可识别的格式输出，保留源位置。 | [声明 L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L16) · [工作区 L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78) · [pipeline.rs L475–477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L475-L477) |
| [`dialect-mir`](#p19) | 普通 · 标识 Rust 静态量 | 导入时区分导出和内部静态量，采用与后续 MIR 操作一致的符号键。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L17) · [工作区 L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86) · [pipeline.rs L328–330](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L328-L330) |
| [`dialect-iket`](#p18) | 普通 · 映射事件令牌 | 遇到设备库的 RangeToken，构造语义方言的令牌类型。后续仍能区分事件与普通整数。 | [声明 L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L18) · [工作区 L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L87) · [types.rs L745](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/types.rs#L745) |
| [`dialect-nvvm`](#p20) | 普通 · 构造异步预取 | 生成的翻译器查找具体 NVVM 预取操作的注册信息。新增指令要同步更新声明、翻译与操作定义。 | [声明 L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L19) · [工作区 L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89) · [tma.rs L64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/terminator/intrinsics/generated/tma.rs#L64) |
| [`dialect-cute`](#p323) | 普通 · 检查流水线角色 | 根据接收者和 Producer 属性识别 producer_acquire，不能只凭方法名认定设备操作。 | [声明 L20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L20) · [工作区 L85](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L85) · [classify.rs L307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/classify.rs#L307) |
| [`cute-layout`](#p320) | 普通 · 计算 TMA 对齐 | 从共享布局和元素字节数计算相位对齐。这里有直接布局运算，也有用定义路径识别标记类型的另一套逻辑。 | [声明 L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L21) · [工作区 L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L83) · [static_config.rs L608–611](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/static_config.rs#L608-L611) |
| [`mir-lower`](#p35) | 普通 · 对读字节布局 | 清单列为普通项。这里是回归测试，用 lower 的字节保真判据防止导入时允许的聚合布局在下一层错位。 | [声明 L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L22) · [工作区 L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L90) · [promoted.rs L1542–1549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/rvalue/promoted.rs#L1542-L1549) |
| [`cuda-artifact-finalizer`](#p7) | 普通 · 输出预期入口 | 将内核集合写成最终化阶段认识的配套文本，使链接后还能检测入口丢失。 | [声明 L23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L23) · [工作区 L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L96) · [pipeline.rs L989–992](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L989-L992) |
| [`oxide-artifacts · 发布`](#p39000) | 普通 · 编码调试策略 | 把编译端的调试级别转换到产物协议的枚举。作为后端依赖时解析到本地副本，单独解析则用发布包。 | [声明 L24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L24) · [工作区 L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121) · [pipeline.rs L965–971](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L965-L971) |
| [`cuda-oxide-codegen`](#p14) | 普通 · 传递模块请求 | 翻译层通过内部接口组装 ModulePipelineRequest 并交给 compile_translated_module。生成器可以在没有 rustc 前端的场合独立使用。 | [声明 L25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L25) · [工作区 L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L92) · [pipeline.rs L40–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/pipeline.rs#L40-L43) |
| [`reserved-oxide-symbols`](#p46) | 普通 · 保存常量参数约束 | 用统一属性名前缀记录 grid_constant 参数的对齐和指向类型，避免到后端时只剩一个指针。 | [声明 L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml#L26) · [工作区 L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114) · [body.rs L45–47](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/body.rs#L45-L47) |

[结合构建根对照实际来源与特性](cargo-lab.md)

<a id="p35"></a>

### mir-lower

把 MIR 操作逐步改写成更接近 LLVM 的操作。此处必须决定地址计算、参数布局及控制流表示，后续文本输出很难再恢复原意。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/mir-lower/Cargo.md) · [入口逐段笔记](../walk/packages/mir-lower/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 5 / 5 · 关闭默认 5 / 5 · 全特性 5 / 5 · 含开发 5 / 5 · 开发与全特性 5 / 5。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14) · [`mir-importer`](#p34) · [`rustc_codegen_cuda`](#p47)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`llvm-export`](#p33) | 普通 · 创建 LLVM 操作 | 用导出层的内联汇编操作承载模板、约束、结果类型和汇编种类，然后替换原操作。 | [声明 L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L14) · [工作区 L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78) · [basic.rs L39–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/basic.rs#L39-L46) |
| [`dialect-mir`](#p19) | 普通 · 还原聚合字段地址 | 区分元组、结构、枚举与联合体的源类型，结合槽位布局计算字段地址。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L17) · [工作区 L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86) · [addressing.rs L12–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/aggregate/addressing.rs#L12-L13) |
| [`dialect-nvvm`](#p20) | 普通 · 理解 WGMMA 时序 | 延迟累加器逻辑必须认识矩阵操作、提交、围栏和等待操作，才能决定值何时可被消费。 | [声明 L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L18) · [工作区 L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L89) · [wgmma_deferred_accumulator.rs L69–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L69-L78) |
| [`mir-transforms`](#p36) | 普通 · 复用循环分析 | 使用归纳变量和循环结构分析来处理跨迭代的 WGMMA 累加，避免在低层重新猜测循环。 | [声明 L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L19) · [工作区 L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L93) · [wgmma_deferred_accumulator.rs L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L79) |
| [`reserved-oxide-symbols`](#p46) | 普通 · 还原外部函数名 | 导入器靠保留前缀发现设备外部符号。生成 LLVM 调用前还原原始名称，供外部定义参与链接。 | [声明 L21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml#L21) · [工作区 L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114) · [call.rs L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/call.rs#L106) |

<a id="p36"></a>

### mir-transforms

在较高层表示仍保留循环和聚合结构时进行分析、展开与标量化。必须先证明变换前提，并限制代码量膨胀。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/mir-transforms/Cargo.md) · [入口逐段笔记](../walk/packages/mir-transforms/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 2 · 关闭默认 2 / 2 · 全特性 2 / 2 · 含开发 2 / 2 · 开发与全特性 2 / 2。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14) · [`mir-lower`](#p35)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`dialect-mir`](#p19) | 普通 · 检查内联意图 | 标量化借用聚合之前读取 MIR 的内联属性。优化依据包含显式提示，不能单看局部指令形状。 | [声明 L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml#L13) · [工作区 L86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L86) · [scalarize_borrowed_aggregate_reads.rs L672–674](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L672-L674) |
| [`reserved-oxide-symbols`](#p46) | 普通 · 排除可外调符号 | 导出函数可能有模块外调用者。遇到设备导出就拒绝用当前模块的调用点证明所有实参都来自本地槽位。 | [声明 L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml#L14) · [工作区 L114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L114) · [scalarize_borrowed_aggregate_reads.rs L802–804](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/src/scalarize_borrowed_aggregate_reads.rs#L802-L804) |

<a id="p37"></a>

### nvjitlink-sys

动态发现并封装 nvJitLink 符号，承接设备代码链接。构建成功并不等于运行环境有正确版本的动态库。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/nvjitlink-sys/Cargo.md) · [入口逐段笔记](../walk/packages/nvjitlink-sys/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 1 / 1 · 关闭默认 1 / 1 · 全特性 1 / 1 · 含开发 1 / 1 · 开发与全特性 1 / 1。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cargo-oxide`](#p6) · [`cuda-artifact-finalizer`](#p7)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-toolkit-discovery`](#p17) | 普通 · 查找设备链接库 | 共享工具包搜索与平台路径逻辑，FFI 包只负责加载和调用 nvJitLink。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml#L12) · [工作区 L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L77) · [lib.rs L810](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L810) |

<a id="p38"></a>

### nvvm-transforms

根据目标与 NVVM 能接受的规则调整 LLVM 层操作。同一段中间代码在某个后端合法，不保证下一个工具能接收。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/nvvm-transforms/Cargo.md) · [入口逐段笔记](../walk/packages/nvvm-transforms/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 1 / 2 · 关闭默认 1 / 2 · 全特性 1 / 2 · 含开发 1 / 2 · 开发与全特性 1 / 2。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cuda-oxide-codegen`](#p14)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`llvm-export`](#p33) | 普通 · 检查可转换语义 | 读取 LLVM 方言的溢出标记、原子序、浮点标记和操作接口，旧版本没有等价形式时需要报错。 | [声明 L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/Cargo.toml#L13) · [工作区 L78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L78) · [legalize.rs L14–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/src/legalize.rs#L14-L26) |

<a id="p39"></a>

### oxide-artifacts · 本地

用架构无关的数据结构描述设备产物、目标和打包格式。默认只带元数据。本次实测中只请求 object-read 或 object-write 都会经 object 同时启用两端。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/oxide-artifacts/Cargo.md) · [入口逐段笔记](../walk/packages/oxide-artifacts/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`rustc_codegen_cuda`](#p47)

[结合构建根对照实际来源与特性](cargo-lab.md)

<a id="p40"></a>

### oxide-tile-export

给暴露到 Tile 库的设备函数定义可序列化描述。宏与打包工具交换这份约定，便于分开构建。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/oxide-tile-export/Cargo.md) · [入口逐段笔记](../walk/packages/oxide-tile-export/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cargo-oxide`](#p6) · [`cuda-macros`](#p12) · [`oxide-tile-provider`](#p42) · [`oxide-tilebc`](#p43) · [`rustc_codegen_cuda`](#p47)

<a id="p42"></a>

### oxide-tile-provider

作为动态提供者接收 Tile 汇编器回调，枚举、筛选与实例化可用实现。相较提前打包所有实现，动态选择要求调用双方保持 ABI 一致。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/oxide-tile-provider/Cargo.md) · [入口逐段笔记](../walk/packages/oxide-tile-provider/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 4 / 9 · 关闭默认 4 / 9 · 全特性 4 / 9 · 含开发 4 / 9 · 开发与全特性 4 / 9。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-artifact-finalizer`](#p7) | 普通 · 按请求编译实现 | provider 收到目标和实例化请求后使用 NVVM 编译器与统一选项物化设备实现。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L12) · [工作区 L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L96) · [codegen.rs L30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L30) |
| [`oxide-tile-provider-sys`](#p41) | 普通 · 暴露回调 ABI | 向导出宏重导出低层绑定，让生成的动态库入口与宿主期待的 FFI 布局一致。 | [声明 L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L13) · [工作区 L134](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L134) · [lib.rs L53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/lib.rs#L53) |
| [`oxide-tile-export`](#p40) | 普通 · 解析可服务项 | 随设备代码保存 TileExportDesc，回答汇编器请求某个导出时是否有匹配的参数和实现。 | [声明 L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L14) · [工作区 L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L124) · [payload.rs L9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L9) |
| [`oxide-tilebc`](#p43) | 普通 · 生成实现描述 | 复用描述转换器及字节码版本，与静态库生成路径对齐，实例化时才能返回汇编器能解释的实现。 | [声明 L15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml#L15) · [工作区 L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L128) · [payload.rs L10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L10) |

<a id="p41"></a>

### oxide-tile-provider-sys

按编译器头文件生成 Tile IR 链接提供者的 C ABI，集中处理版本与布局差异。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/oxide-tile-provider-sys/Cargo.md) · [入口逐段笔记](../walk/packages/oxide-tile-provider-sys/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`oxide-tile-provider`](#p42)

<a id="p43"></a>

### oxide-tilebc

根据导出描述生成 Tile 库需要的字节码。接口针对导出的库，不承担全套 cuTile 用户程序的前端编译。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/oxide-tilebc/Cargo.md) · [入口逐段笔记](../walk/packages/oxide-tilebc/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 1 / 1 · 关闭默认 1 / 1 · 全特性 1 / 1 · 含开发 1 / 1 · 开发与全特性 1 / 1。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cargo-oxide`](#p6) · [`oxide-tile-provider`](#p42)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`oxide-tile-export`](#p40) | 普通 · 建模访问与同步 | 把导出描述中的访问、元素和同步约束映射到 Tile 库模型，静态生成与动态 provider 共用。 | [声明 L12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml#L12) · [工作区 L124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L124) · [describe.rs L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L19) |

<a id="p44"></a>

### ptx-parse

保留原始文本位置并解析 PTX 结构。没有变动的内容可原样回写，降低分析工具破坏汇编细节的风险。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/ptx-parse/Cargo.md) · [入口逐段笔记](../walk/packages/ptx-parse/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cargo-oxide`](#p6) · [`cuda-artifact-finalizer`](#p7) · [`cuda-host`](#p9) · [`cuda-intrinsics-gen`](#p10) · [`cuda-oxide-codegen`](#p14) · [`dialect-ptx`](#p21) · [`ptx-schedule`](#p45)

<a id="p45"></a>

### ptx-schedule

从 PTX 构建调度分析并实施可复现的指令顺序扰动。得到候选顺序后还需用真实硬件验证性能和行为。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/ptx-schedule/Cargo.md) · [入口逐段笔记](../walk/packages/ptx-schedule/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 3 / 3 · 关闭默认 3 / 3 · 全特性 3 / 3 · 含开发 3 / 3 · 开发与全特性 3 / 3。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cargo-oxide`](#p6)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`dialect-ptx`](#p21) | 普通 · 构建控制流 | 用 PTX 方言的 ControlFlow 验证候选位置与分支关系，为插入扰动提供结构约束。 | [声明 L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml#L16) · [工作区 L88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L88) · [lib.rs L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L13) |
| [`oxide-artifacts · 发布`](#p39000) | 普通 · 选择待改写载荷 | 从可执行文件里取出嵌入包，按入口与种类筛选内容，防止把非 PTX 二进制当指令文本处理。 | [声明 L17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml#L17) · [工作区 L121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L121) · [campaign.rs L850–854](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L850-L854) |
| [`ptx-parse`](#p44) | 普通 · 提交局部编辑 | 在保留原始位置的 PTX 文档上组织 EditScript。编辑边界直接决定插入的行注释会不会吞掉下一条指令。 | [声明 L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml#L18) · [工作区 L135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L135) · [lib.rs L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L14) |

<a id="p46"></a>

### reserved-oxide-symbols

集中维护编译器、宏与构建工具约定的保留符号。重命名一端会使入口发现或产物关联失败，因此把这项协议与实际编译逻辑分开。

[工作区](#ws-oxide) · [清单逐段笔记](../walk/packages/reserved-oxide-symbols/Cargo.md) · [入口逐段笔记](../walk/packages/reserved-oxide-symbols/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cargo-oxide`](#p6) · [`cuda-macros`](#p12) · [`cuda-oxide-codegen`](#p14) · [`cuda-oxide-mlir-export`](#p15) · [`llvm-export`](#p33) · [`mir-importer`](#p34) · [`mir-lower`](#p35) · [`mir-transforms`](#p36) · [`rustc_codegen_cuda`](#p47)

<a id="p47"></a>

### rustc_codegen_cuda

接触 rustc 内部接口，收集单态化后的设备可达实例，再让宿主 LLVM 后端继续编译 CPU 代码并链接设备产物。独立工作区隔离固定 rustc-dev 版本带来的构建约束。

[工作区](#ws-rustc) · [清单逐段笔记](../walk/packages/rustc_codegen_cuda/Cargo.md) · [入口逐段笔记](../walk/packages/rustc_codegen_cuda/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 9 / 23 · 关闭默认 9 / 23 · 全特性 9 / 23 · 含开发 9 / 23 · 开发与全特性 9 / 23。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`mir-importer`](#p34) | 普通 · 移交设备代码 | 后端完成函数收集与配置转换，再调用 run_pipeline。rustc 私有类型的适配集中在入口侧。 | [声明 L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L26) · [device_codegen.rs L1303–1308](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1303-L1308) |
| [`mir-lower`](#p35) | 普通 · 声明降级库 | 后端把它列作普通依赖。该包的 Rust 文件未找到直接命名引用。转换入口可从 mir-importer 经 cuda-oxide-codegen 另行追踪。 | [声明 L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L27) |
| [`llvm-export`](#p33) | 普通 · 映射调试级别 | 把 rustc 的 DebugInfo 映射为 LLVM 导出层使用的 DebugKind，组织设备调试信息。 | [声明 L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L28) · [device_codegen.rs L1367–1374](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1367-L1374) |
| [`dialect-mir`](#p19) | 普通 · 保留内联指令 | 从收集到的函数记录 InlineIntentAttr，交给后续导入和优化处理。 | [声明 L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L29) · [device_codegen.rs L1108–1110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/device_codegen.rs#L1108-L1110) |
| [`dialect-nvvm`](#p20) | 普通 · 声明 NVVM 方言 | 后端直接列出这个包。未找到后端 Rust 文件中的直接命名引用，导入与降级层各有独立使用证据。 | [声明 L30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L30) |
| [`reserved-oxide-symbols`](#p46) | 普通 · 选出编译目标包 | 依据共享环境变量限定设备代码生成的包，避免把整个依赖图都当作用户内核入口。 | [声明 L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L31) · [lib.rs L436–438](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L436-L438) |
| [`oxide-tile-export`](#p40) | 普通 · 留下导出清单 | 将从元数据恢复的 TileExportDesc 写到约定后缀的文件，供后续 tilelib 读取。 | [声明 L33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L33) · [lib.rs L1019–1024](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1019-L1024) |
| [`oxide-artifacts · 发布`](#p39000) | 普通 · 封装宿主对象 | 把设备包写入目标平台的宿主对象。根清单明确要求 Windows 的本地 COFF 写入逻辑，解析结果要按构建入口看。 | [声明 L34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L34) · [lib.rs L1132–1139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1132-L1139) · [根补丁 L18–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21) |
| [`cuda-artifact-finalizer`](#p7) | 普通 · 物化设备镜像 | 显式请求物化时使用统一的最终化选项、编译器、输出和资源用量类型，复用命令行校验过的策略。 | [声明 L37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L37) · [materialize.rs L17–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L17-L20) |

[结合构建根对照实际来源与特性](cargo-lab.md)

<a id="p358"></a>

### cuda-tile-rs

构建上游 C++ 转换器并提供字节码解码入口。昂贵的 LLVM 构建被隔离在默认工作区成员之外。

[工作区](#ws-tile) · [清单逐段笔记](../walk/packages/cuda-tile-rs/Cargo.md) · [入口逐段笔记](../walk/packages/cuda-tile-rs/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

<a id="p369"></a>

### cutile

面向用户的张量、分区及启动 API，把可写输出区域转为工作网格，组织编译缓存和执行。存储是否有其他别名仍需运行时核实。

[工作区](#ws-tile) · [清单逐段笔记](../walk/packages/cutile/Cargo.md) · [入口逐段笔记](../walk/packages/cutile/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 5 / 9 · 关闭默认 5 / 9 · 全特性 5 / 9 · 含开发 5 / 9 · 开发与全特性 5 / 9。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cutile-kernels`](#p367)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-core`](#p4) | 普通 · 组织异步复制 | 张量 API 复用核心包的设备间、设备到主机以及主机到设备拷贝，保持流与指针语义一致。 | [声明 L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L26) · [工作区 L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L82) · [api.rs L152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L152) |
| [`cuda-async`](#p1) | 普通 · 返回设备操作 | 高层张量操作借用默认调度策略并产生 DeviceFuture，让调用者决定何时等待。 | [声明 L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L28) · [api.rs L143–148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/api.rs#L143-L148) |
| [`cutile-compiler`](#p364) | 普通 · 注册内建模块 | 把库中的核心接口和 Tile IR 模块加入编译器的分布式模块表，运行时能按路径恢复语法树。 | [声明 L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L29) · [工作区 L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90) · [lib.rs L175–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/lib.rs#L175-L183) |
| [`cutile-macro`](#p368) | 普通 · 标记内建模块 | 由 cutile 自身也调用过程宏，并通过 tile_rust_crate 指明展开所处环境，减少内外两套宏路径的差异。 | [声明 L30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L30) · [工作区 L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L91) · [_core.rs L323](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/_core.rs#L323) |
| [`cutile-ir`](#p366) | 普通 · 验证依赖启动能力 | 对程序化依赖启动调用 IR 的特性检查，预热阶段也能拒绝当前设备无法满足的请求。 | [声明 L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml#L31) · [工作区 L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L93) · [tile_kernel.rs L38–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L38-L41) |

<a id="p359"></a>

### cutile-benchmarks

把数据准备、算子调用、同步与计时条件放进基准。需要区分首次编译与稳态、算子与端到端时间。

[工作区](#ws-tile) · [清单逐段笔记](../walk/packages/cutile-benchmarks/Cargo.md) · [入口逐段笔记](../walk/packages/cutile-benchmarks/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 3 / 8 · 关闭默认 3 / 8 · 全特性 3 / 8 · 含开发 4 / 10 · 开发与全特性 4 / 10。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cutile`](#p369) | 开发 · 定义计时内核 | 基准目标用模块和入口宏声明内核。把应用层 API 放在开发依赖里，常规图不会直接连到 cutile。 | [声明 L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L19) · [工作区 L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L92) · [fmha.rs L16–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/fmha.rs#L16-L20) |
| [`cutile-compiler`](#p364) | 普通 · 引入编译能力 | 普通依赖中列出编译器。当前包的 Rust 源文件未见直接命名引用，不能据此断言每个基准都调用它。 | [声明 L58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L58) · [工作区 L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90) |
| [`cuda-async`](#p1) | 普通 · 隔离调度成本 | 以 DeviceOp 和 value 构造可控操作，对读同步提交与手动等待路径，估计线程本地执行锁的影响。 | [声明 L59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L59) · [工作区 L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L83) · [execution_lock.rs L13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/execution_lock.rs#L13) |
| [`cuda-core`](#p4) | 普通 · 建立测量环境 | 在新线程上创建上下文和流，避免已有线程状态混进执行锁基准。 | [声明 L60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml#L60) · [工作区 L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L82) · [execution_lock.rs L30–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/benches/execution_lock.rs#L30-L32) |

<a id="p364"></a>

### cutile-compiler

把内核语法、实参特化和目标能力转为 Tile IR，决定哪些边界检查可以消除或移到主机。编译条件和实际启动必须对应。

[工作区](#ws-tile) · [清单逐段笔记](../walk/packages/cutile-compiler/Cargo.md) · [入口逐段笔记](../walk/packages/cutile-compiler/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 3 / 7 · 关闭默认 3 / 7 · 全特性 3 / 7 · 含开发 3 / 7 · 开发与全特性 3 / 7。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cutile`](#p369) · [`cutile-benchmarks`](#p359) · [`cutile-examples`](#p365) · [`cutile-kernels`](#p367) · [`cutile-macro`](#p368)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cuda-core`](#p4) | 普通 · 读取驱动能力 | 直接查询驱动版本，把运行环境信息纳入编译工具能力检查。 | [声明 L26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml#L26) · [工作区 L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L82) · [cuda_tile_runtime_utils.rs L78–80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/cuda_tile_runtime_utils.rs#L78-L80) |
| [`cuda-async`](#p1) | 普通 · 保留启动检查 | 编译结果携带运行时 LaunchCheck 列表。静态可证明的部分提前处理，依赖真实入参的约束延到提交前。 | [声明 L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml#L27) · [工作区 L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L83) · [compile_api.rs L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L62) |
| [`cutile-ir`](#p366) | 普通 · 构造 Tile 模块 | 编译器持有结构化模块和可选字节码版本。可以先检查程序，再选择编码方式。 | [声明 L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml#L28) · [工作区 L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L93) · [compile_api.rs L59–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compile_api.rs#L59-L60) |

<a id="p365"></a>

### cutile-examples

用可执行的小程序展示 API 组合、异步与互操作，阅读时先看输入和独立验收条件，再回溯生成器。

[工作区](#ws-tile) · [清单逐段笔记](../walk/packages/cutile-examples/Cargo.md) · [入口逐段笔记](../walk/packages/cutile-examples/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 5 / 8 · 关闭默认 5 / 8 · 全特性 5 / 8 · 含开发 7 / 11 · 开发与全特性 7 / 11。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cutile-compiler`](#p364) | 普通 · 查询工具链能力 | 示例在分配与启动前取得当前工具包能力，区分前提不满足和实际执行失败。 | [声明 L27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L27) · [工作区 L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90) · [requirements.rs L10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/requirements.rs#L10) |
| [`cutile-ir`](#p366) | 普通 · 表达示例前提 | 复用 IR 的 Feature、目标能力和位置类型，示例与编译器按同一套规则解释硬件需求。 | [声明 L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L28) · [工作区 L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L93) · [requirements.rs L11–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/requirements.rs#L11-L13) |
| [`cuda-bindings`](#p2) | 普通 · 声明底层绑定 | 清单直接列出 cuda-bindings。包内 Rust 文件未找到直接命名引用，经 cuda-core 和 cuda-async 也能到达它。 | [声明 L29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L29) · [工作区 L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L81) |
| [`cuda-core`](#p4) | 普通 · 读取设备时钟 | 示例工具从上下文取得设备时钟，换算性能数据前先确认使用哪块设备。 | [声明 L30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L30) · [工作区 L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L82) · [lib.rs L18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L18) |
| [`cuda-async`](#p1) | 普通 · 传播执行错误 | 异步示例入口直接以 DeviceError 为错误类型，提交及等待失败可以沿同一条路径返回。 | [声明 L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L31) · [工作区 L83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L83) · [async_add.rs L9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/async_add.rs#L9) |
| [`cutile`](#p369) | 开发 · 组织调参示例 | 从 cutile 使用搜索、确认和工作控制接口，具体调参示例还要求 experimental-tune。 | [声明 L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L40) · [工作区 L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L92) · [autotune.rs L21–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/autotune.rs#L21-L25) |
| [`cutile-kernels`](#p367) | 开发 · 复用向量算子 | 示例调用内核集合里的逐点加法，验证真实用户如何通过公开包边界取得实现。 | [声明 L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L41) · [工作区 L94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L94) · [async_add.rs L6](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/async_add.rs#L6) |

<a id="p366"></a>

### cutile-ir

用纯 Rust 表达 Tile IR 与序列化字节码，使 IR 结构测试可与 GPU 执行分开。最终可执行性仍要由工具链验证。

[工作区](#ws-tile) · [清单逐段笔记](../walk/packages/cutile-ir/Cargo.md) · [入口逐段笔记](../walk/packages/cutile-ir/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 0 / 0 · 关闭默认 0 / 0 · 全特性 0 / 0 · 含开发 0 / 0 · 开发与全特性 0 / 0。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cutile`](#p369) · [`cutile-compiler`](#p364) · [`cutile-examples`](#p365)

<a id="p367"></a>

### cutile-kernels

复用逐元素、矩阵及模型算子。它给分区、布局与精度抽象提供真实调用方，不能用单个算子的性能替代整个模型表现。

[工作区](#ws-tile) · [清单逐段笔记](../walk/packages/cutile-kernels/Cargo.md) · [入口逐段笔记](../walk/packages/cutile-kernels/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 2 / 10 · 关闭默认 2 / 10 · 全特性 2 / 10 · 含开发 3 / 10 · 开发与全特性 3 / 10。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　图内未见

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cutile`](#p369) | 普通 · 声明内核模块 | 内核库借公开的 module 宏把 Rust 代码注册为可供设备 JIT 读取的模块。 | [声明 L15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml#L15) · [工作区 L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L92) · [argmax.rs L9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/cutile/argmax.rs#L9) |
| [`cutile-compiler`](#p364) | 普通 · 保留旧模块路径 | 兼容路径除了 Rust 重导出，还要把替代绝对路径登记到编译器的 AST 注册表，供设备侧查找。 | [声明 L16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml#L16) · [工作区 L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90) · [compat.rs L15–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/src/compat.rs#L15-L24) |
| [`cutile-ir`](#p366) | 开发 · 固定字节码测试 | 冒烟测试显式选择 BytecodeVersion，检查内核集合能否在指定目标与编码版本下编译。 | [声明 L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml#L19) · [工作区 L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L93) · [smoke.rs L8](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tests/smoke.rs#L8) |

<a id="p368"></a>

### cutile-macro

读取模块和入口属性，生成主机启动包装、参数与形状处理逻辑。生成代码负责把编译时决定保留的条件带到每次执行。

[工作区](#ws-tile) · [清单逐段笔记](../walk/packages/cutile-macro/Cargo.md) · [入口逐段笔记](../walk/packages/cutile-macro/README.md) · [回到目录](#ws-host)

**以此包为根**　默认 1 / 8 · 关闭默认 1 / 8 · 全特性 1 / 8 · 含开发 1 / 8 · 开发与全特性 1 / 8。每对数字是直接依赖数和全部可达的其他包数。

**默认直接使用者**　[`cutile`](#p369)

| 清单所指 | 类别与用途 | 为什么 | 源码或声明依据 |
| --- | --- | --- | --- |
| [`cutile-compiler`](#p364) | 普通 · 共用内核命名 | 宏和编译器共用 KernelNaming，使展开侧请求的入口与 JIT 生成的名字一致。 | [声明 L25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml#L25) · [工作区 L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L90) · [kernel_launcher_generator.rs L94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L94) |

<a id="p39000"></a>

### oxide-artifacts · 发布

图中唯一单列的第三方同名来源。只纳入 oxide-artifacts 0.2.1，便于比较补丁前后。同名、同版本的包来自不同来源时，Rust 类型仍可能不相容。

**默认直接使用者**　[`cargo-oxide`](#p6) · [`cuda-core`](#p4) · [`cuda-host`](#p9) · [`mir-importer`](#p34) · [`ptx-schedule`](#p45)

[结合构建根对照实际来源与特性](cargo-lab.md)
