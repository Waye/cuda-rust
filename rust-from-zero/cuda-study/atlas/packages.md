# 51 个主要 Cargo 包的分工

这里保留上一轮根据调用端和实现总结的职责。普通本地依赖只列 Cargo 清单明确声明的 path 边，`?` 表示可选。dev、build、注册表、动态加载和补丁解析需另查对应清单。计数按最近清单归属，含测试、生成项和未启用分支。

[返回研究目录](README.md)

## CuTe 预览

### [cute-layout](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml)

用形状和步长表达坐标到存储位置的映射，组合、切分、求逆都复用同一套代数。布局能脱离实际 GPU 测试，减少手算地址散落到内核中的机会。

30 个条目，216 个 Rust 函数或签名。普通本地依赖　无直接声明

### [cute-rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-rs/Cargo.toml)

让用户用张量视图、拷贝和 MMA 原语、操作数角色与流水线类型表达硬件计算。布局错误可以提前暴露，线程集体是否全部到达仍要单独保证。

163 个条目，885 个 Rust 函数或签名。普通本地依赖　[cuda-core?](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml) · [cuda-device](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml) · [cute-layout](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml)

### [cutlass-primitives](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cutlass-primitives/Cargo.toml)

提供入口属性和接近指令的类型化原语，供显式控制硬件的代码使用。它与完整的 CuTe 张量抽象有不同的职责范围。

93 个条目，273 个 Rust 函数或签名。普通本地依赖　[cuda-core?](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml) · [cuda-device](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml)

### [dialect-cute](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml)

将布局和操作数角色保留到 IR，在交付 CUTLASS 前检查整个模块，避免局部类型正确的片段拼接出不兼容的计算。

73 个条目，760 个 Rust 函数或签名。普通本地依赖　[cute-layout](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml) · [dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml)

## cuTile

### [cuda-tile-rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cuda-tile-rs/Cargo.toml)

构建上游 C++ 转换器并提供字节码解码入口。昂贵的 LLVM 构建被隔离在默认工作区成员之外。

9 个条目，35 个 Rust 函数或签名。普通本地依赖　无直接声明

### [cutile](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml)

面向用户的张量、分区及启动 API，把可写输出区域转为工作网格，组织编译缓存和执行。存储是否有其他别名仍需运行时核实。

190 个条目，3032 个 Rust 函数或签名。普通本地依赖　[cuda-async](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml) · [cuda-core](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml) · [cutile-compiler](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml) · [cutile-ir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml) · [cutile-macro](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml)

### [cutile-benchmarks](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-benchmarks/Cargo.toml)

把数据准备、算子调用、同步与计时条件放进基准。需要区分首次编译与稳态、算子与端到端时间。

79 个条目，35 个 Rust 函数或签名。普通本地依赖　[cuda-async](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml) · [cuda-core](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml) · [cutile-compiler](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml)

### [cutile-compiler](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml)

把内核语法、实参特化和目标能力转为 Tile IR，决定哪些边界检查可以消除或移到主机。编译条件和实际启动必须对应。

63 个条目，1495 个 Rust 函数或签名。普通本地依赖　[cuda-async](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml) · [cuda-core](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml) · [cutile-ir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml)

### [cutile-examples](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml)

用可执行的小程序展示 API 组合、异步与互操作，阅读时先看输入和独立验收条件，再回溯生成器。

32 个条目，170 个 Rust 函数或签名。普通本地依赖　[cuda-async](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml) · [cuda-bindings](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml) · [cuda-core](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml) · [cutile-compiler](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml) · [cutile-ir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml)

### [cutile-ir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-ir/Cargo.toml)

用纯 Rust 表达 Tile IR 与序列化字节码，使 IR 结构测试可与 GPU 执行分开。最终可执行性仍要由工具链验证。

45 个条目，742 个 Rust 函数或签名。普通本地依赖　无直接声明

### [cutile-kernels](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/Cargo.toml)

复用逐元素、矩阵及模型算子。它给分区、布局与精度抽象提供真实调用方，不能用单个算子的性能替代整个模型表现。

37 个条目，175 个 Rust 函数或签名。普通本地依赖　[cutile](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/Cargo.toml) · [cutile-compiler](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml)

### [cutile-macro](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/Cargo.toml)

读取模块和入口属性，生成主机启动包装、参数与形状处理逻辑。生成代码负责把编译时决定保留的条件带到每次执行。

9 个条目，145 个 Rust 函数或签名。普通本地依赖　[cutile-compiler](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/Cargo.toml)

## 主机运行时

### [cuda-async](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml)

把惰性描述、调度、事件唤醒和完成后资源回收分离。提前丢弃 Future 时，已入队工作必须保留分配和访问记录。用额外状态换取 CPU 不必同步等待。

30 个条目，488 个 Rust 函数或签名。普通本地依赖　[cuda-bindings](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml) · [cuda-core](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml)

### [cuda-bindings](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml)

读 cuda.h 和 curand.h 生成 Rust 声明及动态符号表，把编译时看得见的函数与驱动运行时实际提供的函数区分开。加载库失败和库中缺少个别符号走不同错误码，调用者仍要维护裸指针契约。

10 个条目，65 个 Rust 函数或签名。普通本地依赖　无直接声明

### [cuda-core](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml)

把上下文、流、显存与模块组织成带所有权的对象。用同一分配身份追踪不同视图，在主机提交点核对跨流冲突。分配级保护会保守拒绝部分不相交的操作。

71 个条目，649 个 Rust 函数或签名。普通本地依赖　[cuda-bindings](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/Cargo.toml) · [cuda-core-derive](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/Cargo.toml) · [cuda-repr](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/Cargo.toml)

### [cuda-core-derive](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/Cargo.toml)

让编译器逐字段检查 DeviceCopy 的要求，减少用户重复写不安全标记的机会。它解决跨设备复制资格，不能替代启动时的指针、长度或流检查。

3 个条目，6 个 Rust 函数或签名。普通本地依赖　无直接声明

### [cuda-repr](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/Cargo.toml)

把元素表示能否互换独立为 no_std 契约，避免设备代码为了理解表示就引入完整驱动依赖。等宽仍不足以推出有效位模式与析构规则兼容。

2 个条目，0 个 Rust 函数或签名。普通本地依赖　无直接声明

## 目标、链接与工具

### [cuda-artifact-finalizer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml)

在无需创建驱动上下文的阶段处理 NVVM IR 与 LTOIR 的收尾工作。分离链接和模块执行，便于离线构建和复用。

11 个条目，179 个 Rust 函数或签名。普通本地依赖　[libnvvm-sys](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml) · [nvjitlink-sys](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml) · [ptx-parse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml)

### [cuda-target-spec](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/Cargo.toml)

统一解析 GPU 目标和 PTX 版本下限。把硬件代号、可用指令与工具版本的约束集中起来，避免构建与加载各自猜测。

3 个条目，52 个 Rust 函数或签名。普通本地依赖　无直接声明

### [cuda-toolkit-discovery](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml)

统一查找 CUDA Toolkit 路径。让多个动态加载库共享查找政策，避免分别命中不同安装位置。

2 个条目，42 个 Rust 函数或签名。普通本地依赖　无直接声明

### [dialect-ptx](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml)

把 PTX 文本投影成结构化操作，在保留源码关系的同时支持指令级分析。与直接面向 Rust 的 MIR 方言处在不同阶段。

18 个条目，308 个 Rust 函数或签名。普通本地依赖　[ptx-parse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml)

### [fuzzer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/Cargo.toml)

通过适配器和轨迹接口比较编译结果。内部 rustlantis 是独立生成工具，不作为业务运行时的 Cargo 依赖。

10 个条目，39 个 Rust 函数或签名。普通本地依赖　无直接声明

### [libnvvm-sys](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml)

运行时装载 NVVM 编译接口，将 NVIDIA 编译库的存在性与主程序编译分离。此层仍需维护 C ABI 和资源释放顺序。

3 个条目，55 个 Rust 函数或签名。普通本地依赖　[cuda-target-spec](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/Cargo.toml) · [cuda-toolkit-discovery](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml)

### [nvjitlink-sys](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml)

动态发现并封装 nvJitLink 符号，承接设备代码链接。构建成功并不等于运行环境有正确版本的动态库。

3 个条目，62 个 Rust 函数或签名。普通本地依赖　[cuda-toolkit-discovery](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/Cargo.toml)

### [oxide-artifacts](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/Cargo.toml)

用架构无关的数据结构描述设备产物、目标和打包格式。默认只带元数据。本次实测中只请求 object-read 或 object-write 都会经 object 同时启用两端。 [查看解析与编译对照](../map/cargo-lab.md)

3 个条目，76 个 Rust 函数或签名。普通本地依赖　无直接声明

### [ptx-parse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml)

保留原始文本位置并解析 PTX 结构。没有变动的内容可原样回写，降低分析工具破坏汇编细节的风险。

7 个条目，219 个 Rust 函数或签名。普通本地依赖　无直接声明

### [ptx-schedule](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml)

从 PTX 构建调度分析并实施可复现的指令顺序扰动。得到候选顺序后还需用真实硬件验证性能和行为。

6 个条目，97 个 Rust 函数或签名。普通本地依赖　[dialect-ptx](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/Cargo.toml) · [ptx-parse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml)

## 编译与中间表示

### [cargo-oxide](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/Cargo.toml)

在 Cargo 外层协调工具链、后端、目标架构与构建指纹。将影响产物的选项传给编译器，避免构建缓存复用错误版本。它是编排入口，不执行用户算法。

32 个条目，851 个 Rust 函数或签名。普通本地依赖　[cuda-artifact-finalizer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml) · [libnvvm-sys](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml) · [nvjitlink-sys](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/Cargo.toml) · [oxide-tile-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml) · [oxide-tilebc](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml) · [ptx-parse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml) · [ptx-schedule](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/Cargo.toml) · [reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

### [cuda-oxide-codegen](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml)

组织从已导入 IR 到设备产物的准备、验证、降低和工具调用。接口与 rustc 分开，为其他前端复用后端留出位置，内部 IR 仍要匹配仓库修订。

129 个条目，1933 个 Rust 函数或签名。普通本地依赖　[cuda-oxide-mlir-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml) · [cuda-target-spec](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/Cargo.toml) · [dialect-cute](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml) · [dialect-iket](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/Cargo.toml) · [dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml) · [dialect-nvvm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml) · [iket-lower](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml) · [lean-exporter](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml) · [libnvvm-sys](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/Cargo.toml) · [llvm-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml) · [mir-lower](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml) · [mir-transforms](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml) · [nvvm-transforms](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/Cargo.toml) · [ptx-parse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml) · [reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

### [cuda-oxide-mlir-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/Cargo.toml)

按输出配置映射并打印 MLIR。不同消费者只接受各自的操作与属性集合，映射失败要在交付下游前暴露。

81 个条目，819 个 Rust 函数或签名。普通本地依赖　[cute-layout](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml) · [dialect-cute](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml) · [dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml) · [dialect-nvvm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml) · [llvm-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml) · [reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

### [dialect-iket](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/Cargo.toml)

记录在内核中希望观察的事件及其语义，暂不绑定采样手段。后端因此可以决定消除观测点或插入具体记录动作。

6 个条目，45 个 Rust 函数或签名。普通本地依赖　无直接声明

### [dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml)

用 Pliron 操作、类型与属性保存 Rust MIR 中的控制流、内存和类型信息。它给多个优化和检查过程提供共同表示，避免每个过程直接依赖 rustc 内部对象。

33 个条目，477 个 Rust 函数或签名。普通本地依赖　无直接声明

### [dialect-nvvm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml)

为 GPU 专属操作提供明确的语义节点，让验证和变换能够识别特殊寄存器、同步及指令约束，避免依赖后期字符串匹配。

55 个条目，1427 个 Rust 函数或签名。普通本地依赖　[dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml)

### [iket-lower](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/iket-lower/Cargo.toml)

把语义事件、目标能力与兼容策略合成插桩计划，编码事件名和元数据。将测量策略与被测内核分离，便于比较不同观测开销。

8 个条目，49 个 Rust 函数或签名。普通本地依赖　[dialect-iket](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/Cargo.toml)

### [lean-exporter](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/Cargo.toml)

将受支持的标量 MIR 子集导出给 Lean 验证模型。证明范围受可翻译操作和显式前提限制，不能从单个证明推出整个程序正确。

23 个条目，154 个 Rust 函数或签名。普通本地依赖　[dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml) · [dialect-nvvm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml)

### [llvm-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml)

把结构化 LLVM 方言输出成工具链消费的文本 IR。打印器负责语法和属性表示，语义变换由更早的阶段承担。

29 个条目，570 个 Rust 函数或签名。普通本地依赖　[reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

### [mir-importer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml)

把 Rust 编译器提供的具体函数和类型翻译成项目可操作的 IR。翻译阶段需要保留布局、类型与设备固有函数语义，过早丢失会使后续验证无据可依。

156 个条目，2164 个 Rust 函数或签名。普通本地依赖　[cuda-artifact-finalizer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml) · [cuda-oxide-codegen](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/Cargo.toml) · [cute-layout](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/Cargo.toml) · [dialect-cute](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/Cargo.toml) · [dialect-iket](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-iket/Cargo.toml) · [dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml) · [dialect-nvvm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml) · [llvm-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml) · [mir-lower](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml) · [reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

### [mir-lower](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml)

把 MIR 操作逐步改写成更接近 LLVM 的操作。此处必须决定地址计算、参数布局及控制流表示，后续文本输出很难再恢复原意。

140 个条目，1896 个 Rust 函数或签名。普通本地依赖　[dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml) · [dialect-nvvm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml) · [llvm-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml) · [mir-transforms](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml) · [reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

### [mir-transforms](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-transforms/Cargo.toml)

在较高层表示仍保留循环和聚合结构时进行分析、展开与标量化。必须先证明变换前提，并限制代码量膨胀。

19 个条目，354 个 Rust 函数或签名。普通本地依赖　[dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml) · [reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

### [nvvm-transforms](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvvm-transforms/Cargo.toml)

根据目标与 NVVM 能接受的规则调整 LLVM 层操作。同一段中间代码在某个后端合法，不保证下一个工具能接收。

5 个条目，129 个 Rust 函数或签名。普通本地依赖　[llvm-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml)

### [rustc_codegen_cuda](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml)

接触 rustc 内部接口，收集单态化后的设备可达实例，再让宿主 LLVM 后端继续编译 CPU 代码并链接设备产物。独立工作区隔离固定 rustc-dev 版本带来的构建约束。

10 个条目，191 个 Rust 函数或签名。普通本地依赖　[cuda-artifact-finalizer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml) · [dialect-mir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-mir/Cargo.toml) · [dialect-nvvm](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-nvvm/Cargo.toml) · [llvm-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/Cargo.toml) · [mir-importer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/Cargo.toml) · [mir-lower](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/Cargo.toml) · [oxide-tile-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml) · [reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

## 设备接口与启动

### [cuda-device](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml)

将线程标识、独占写入、共享内存、线程束操作和设备指令暴露给内核。限制索引构造能把写入纪律放进类型，但仍需可信的启动几何。

143 个条目，2032 个 Rust 函数或签名。普通本地依赖　[cuda-macros](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml) · [cuda-repr](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-repr/Cargo.toml)

### [cuda-host](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml)

将宏推导的参数类型映射到驱动需要的指针、长度和标量，查找二进制内嵌的设备程序。负责衔接两侧表示，不判断算子数学结果。

16 个条目，389 个 Rust 函数或签名。普通本地依赖　[cuda-artifact-finalizer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml) · [cuda-async?](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/Cargo.toml) · [cuda-core](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml) · [cuda-device](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/Cargo.toml) · [cuda-macros](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml) · [ptx-parse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml)

### [cuda-intrinsics](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics/Cargo.toml)

生成底层固有函数及 ABI 目录，向不同编译阶段提供共同的指令身份。实际是否能发出该指令还取决于目标和降低路径。

5 个条目，2132 个 Rust 函数或签名。普通本地依赖　无直接声明

### [cuda-intrinsics-gen](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-intrinsics-gen/Cargo.toml)

从上游定义和项目规则抽取指令信息，确定性地产生声明和分派表。改生成规则后可以重建多处派生文件，代价是多了一致性验收环节。

110 个条目，1400 个 Rust 函数或签名。普通本地依赖　[cuda-target-spec](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/Cargo.toml) · [ptx-parse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/Cargo.toml)

### [cuda-macros](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml)

从一次 kernel 声明同时生成设备标记和主机接口，避免手工维护两份签名。宏只看到语法，还要靠编译期 trait 与运行时检查核实真实类型和值。

238 个条目，804 个 Rust 函数或签名。普通本地依赖　[oxide-tile-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml) · [reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

### [reserved-oxide-symbols](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/Cargo.toml)

集中维护编译器、宏与构建工具约定的保留符号。重命名一端会使入口发现或产物关联失败，因此把这项协议与实际编译逻辑分开。

3 个条目，47 个 Rust 函数或签名。普通本地依赖　无直接声明

## 跨模型互操作

### [oxide-tile-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml)

给暴露到 Tile 库的设备函数定义可序列化描述。宏与打包工具交换这份约定，便于分开构建。

3 个条目，40 个 Rust 函数或签名。普通本地依赖　无直接声明

### [oxide-tile-provider](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/Cargo.toml)

作为动态提供者接收 Tile 汇编器回调，枚举、筛选与实例化可用实现。相较提前打包所有实现，动态选择要求调用双方保持 ABI 一致。

9 个条目，70 个 Rust 函数或签名。普通本地依赖　[cuda-artifact-finalizer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml) · [oxide-tile-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml) · [oxide-tile-provider-sys](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/Cargo.toml) · [oxide-tilebc](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml)

### [oxide-tile-provider-sys](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/Cargo.toml)

按编译器头文件生成 Tile IR 链接提供者的 C ABI，集中处理版本与布局差异。

6 个条目，41 个 Rust 函数或签名。普通本地依赖　无直接声明

### [oxide-tilebc](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/Cargo.toml)

根据导出描述生成 Tile 库需要的字节码。接口针对导出的库，不承担全套 cuTile 用户程序的前端编译。

10 个条目，165 个 Rust 函数或签名。普通本地依赖　[oxide-tile-export](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/Cargo.toml)
