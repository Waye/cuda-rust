# 为什么链接成功了，内核仍可能消失

先看一条看似矛盾的[回归测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L228-L247)。它造出一份符号表里没有内核的 cubin，第一条断言要求 `is_valid_cubin` 返回真，下一条断言却要求链接检查报错。再给它加一个名叫 `first` 的内核，若调用者需要 `first` 和 `second`，错误应精确地只列出 `second`。

这对应提交 `8d8254869` 记录的真实故障。设备链接器可以成功输出结构完整的镜像，直到主机尝试找到某个函数才暴露入口丢失。[接入真实工具的测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs#L483-L510) 只从 NVVM IR 删去 `@llvm.used` 那一行，目标仍是 `sm_86`，再分别要求 cubin 和 PTX。两次都期望得到 `MissingKernels`，现存入口数为零。它带有 `#[ignore]`，需要本机有合适的 Toolkit。本章按源码和提交说明还原这条路径，未执行该测试。

先记住下面三个观察位置。它们能把一句“找不到 kernel”拆成三种可验证的故障。

| 观察位置 | 这里能证明什么 | 仍可能失败的事 |
| --- | --- | --- |
| libNVVM 返回 LTOIR | 此次编译接受了输入 | 链接优化移除本应保留的入口 |
| nvJitLink 返回 cubin，且入口检查通过 | 所列启动符号存在于设备镜像 | 宿主链接器没有把装着它的对象抽出来 |
| 在宿主对象的 `.oxart` 节读到包 | 载荷和目录确实装进了这个对象 | 若载荷仍是 IR，部署端还得完成设备编译 |

## 先决定哪台机器做最后一次编译

沿 [rustc 后端的打包代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1043-L1108) 从上往下读。它先从收集结果中过滤 `is_kernel`，保留导出名作为预期清单，再看是否要求提前生成机器码。稍后写入的入口目录则包括 Kernel 和 DeviceFunction 两类。这个差别很重要，普通设备函数可能被内联，也不能当 kernel 启动。若把整个目录当作必需入口，连正确的优化也会被报成缺失。

[代码注释给出的取舍](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1198-L1264) 很明确。保留 IR 让加载端根据实机继续选择路线，包括经 PTX 适配更新的 GPU。请求 `cargo oxide build --materialize-cubin` 时，构建端把 NVVM IR 或 LTOIR 做成指定架构的 cubin，部署端可以省掉这一轮编译及其工具依赖。这个开关还[拒绝设备外部引用与待合并的 PTX 包](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L176-L191)。从约束可以推断，交付更早确定的镜像，前提是构建时已经掌握足够完整的设备程序。

## Windows 上同一个 Toolkit 名字可能指向几份文件

提交 `acce47377` 记录过一次假阳性。Windows 明明安装了 `nvcc.exe`，示例却找 `nvcc`，随后以“找不到工具，跳过”正常退出。旧脚本接受跳过，整条冒烟测试就通过了。新版 [find_nvcc](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/src/main.rs#L321-L330) 传入目标平台，由 [候选生成器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L389-L427) 给无扩展名的 Windows 工具补 `.exe`。程序从候选里取第一个实际存在的文件。

修复还改了[测试裁决](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/smoketest.sh#L996-L1016)。把完全相同的跳过日志交给[两组测试数据](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/scripts/check-example-smoketest-contract.sh#L289-L300)，脚本独立发现 nvcc 时应失败，确实未发现时允许跳过。第三组让 GPU 与目标架构不符，即使有编译器也可跳过主机验证。阅读一次 PASS 时应先确认它代表描述已生成，还是连 GPU 上的 ABI 检查也完成了。

再构造一个可手算的环境。绝对 PATH 指向 A 的 bin，`CUDA_TOOLKIT_PATH` 指向 B，两个目录树中都安装了工具。没有单独的库路径覆盖。沿各个循环看它们先尝试谁。

| 资源 | 选择顺序 | 此例先找 |
| --- | --- | --- |
| 示例的 nvcc | PATH 绝对目录，再查各根下的 bin、bin/x64 | A |
| [libNVVM 与 nvJitLink 的 DLL](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L339-L375) | [先遍历 Toolkit 根，再查 PATH](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L202-L237) | B |
| [libdevice.10.bc](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L380-L385) | 按根目录拼出 nvvm/libdevice 下的文件 | B |

[环境变量的优先级](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L17-L35) 与 [Windows 版本目录排序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L124-L145) 决定根顺序。DLL 在单个目录内按数值版本排序。由此推断，单看 `nvcc --version` 无法解释所有编译行为，还要核对实际加载的库。

## sm_86 在两次调用中变成什么

[CudaArch](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L62-L92) 从同一个值渲染出两种工具拼写。跟踪上例，[选项生成器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L91-L151) 先给 libNVVM 传 `-arch=compute_86 -gen-lto`，再给 nvJitLink 传 `-arch=sm_86 -lto`。第二步若要 PTX，再加 `-ptx`。两段都显式给出乘加融合策略，完整调试还让第一段以 `-opt=0` 编译。

再看两个容易混淆的版本问题。

- [前端检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L171-L201) 要求 NVVM IR 2.0。若装载的库提供 [nvvmLLVMVersion](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L354-L364)，还会按计算能力 100 分界，核对目标应使用旧 LLVM 7 还是现代方言。缺少该可选符号时跳过后一个判断。
- [PTX 版本表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L398-L417) 记录后端的目标下限。[LLVM 23 条件测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L1000-L1018) 要求 `sm_103a` 拒绝 `+ptx86`，接受 `+ptx88`。这里的 86 表示 PTX 8.6，与前文 `sm_86` 的设备能力是两个维度。

进入 [compile_nvvm_ir_to_ltoir](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L113-L145)，先放入 libdevice 位码，再放用户 IR。作者解释，固定顺序让实际编译、诊断和来源记录一致。另一个刻意选择是直接编译。底层 [Program 同时提供 verify 和 compile](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L423-L473)，但同一安装中的验证器会拒绝编译器能接受的原子读写。强行串上验证步骤反而会挡住可用输入。这里还有[正确原子读取与损坏 IR 的对照测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L433-L456)。

## 链接器怎么知道自己丢了东西

[run_link](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L208-L258) 按顺序送入命名模块，选择 cubin 或 PTX 读出接口。cubin 要通过 [ELF 结构检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/validation.rs#L17-L86)，PTX 至少要非空。然后才拿出开篇那份来自收集器的预期清单。

[入口清点器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L92-L140) 对 cubin 顺着符号表找到字符串表，要求类型为函数并带 `STO_CUDA_ENTRY`。对 PTX 则解析语法，只取 `.entry`。可拿 [helper 与 kernel 的对照](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L249-L259) 验证，名称即使出现在 `.func helper` 中，也不能满足启动 `helper` 的要求。关键在于预期清单独立产生。若从链接结果反推“本该有哪些符号”，被删掉的名字就再也无法发现。

[空清单会直接返回成功](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/entries.rs#L29-L55)。因此排查缺失报告时，应沿调用点查谁传入了清单。另一个边界是 [独立 ptxas 路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/ptx.rs#L358-L413)，它检查退出状态和镜像结构，本函数没有形参接收这些预期名称。

链接报告也有能力边界。[收集资源信息时](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/options.rs#L163-L174)，cubin 路径会追加详细日志、汇编统计和关闭缓存的标志。若旧版工具不认识选项，[调用层只针对这个错误码撤去诊断参数重试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L184-L205)，仍然核对预期入口。因此即使链接成功，报告中的资源列表为空也不能推断寄存器溢出为零。应先确认工具是否真的返回了相关统计。

还有一个更小的边界故障。[nvJitLink 的测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L1447-L1467) 在合法 PTX 后放字符 X，只把不含 X 的切片交给链接器。[适配层](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/nvjitlink-sys/src/lib.rs#L614-L644) 给未终止的 PTX 补零，已有一个终止符则借用原缓冲区，内部零字节会报错。二进制 LTOIR 原样借用。[计算缓存标识时](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/link.rs#L275-L290) 又去掉这个可选终止符。两步合起来，C 接口拿到明确边界，等价文本也不会占用两份缓存。

## 工具文件在构建途中换了怎么办

[提前编译的请求](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L123-L171) 同时携带来源摘要、工具文件记录与代码生成指纹。[checked_finalizer](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/materialize.rs#L250-L262) 再将实际工具组合与请求方的期望比较。仅设置启用变量无法替代这组检查。

Windows [加载库时](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L845-L869) 从模块句柄反查路径，与预先打开的文件核对。即使库可以调用，身份不明时也不提供该文件用于复用。另有一个容易漏读的细节，[直接沿用上游摘要的快速路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L257-L267) 要求 Unix 文件身份匹配，否则重新计算。获得可用身份后，[调用前后各检查一次](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L187-L205)，中途发现变化会拒绝本轮结果。无预期身份的普通调用可以继续，提前生成 cubin 的上层则要求来源可验证。

## Windows 的 COFF 对象里为什么会装着 ELF

打包后的层次可以从外往里读。

```text
Windows MSVC 宿主 .obj（COFF）
├─ .oxart   OXIDEART 包头、设备目标、载荷目录、入口目录、实际字节
│           └─ 若已提前生成 cubin，这里放的是 CUDA ELF
└─ .drectve 有待处理的外部符号时，写入给宿主链接器的指令
```

[包头与记录](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L14-L36) 用固定长度及偏移描述数据。[写入器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L445-L489) 将载荷按八字节对齐。[宿主目标解析](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L892-L932) 决定外层采用 ELF 还是 COFF。提交 `4b9133c14` 添加 Windows MSVC 支持，COFF 的节属性为已初始化、可读的数据。把输出扩展名改成 `.obj` 只完成了命名这一小步。

宿主侧还有两种互不相同的符号问题。

1. **静态库成员没有被抽出。** [后端注释记录了 issue 72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1108-L1148)。生成的 `load_named()` 引用一个锚符号，使链接器提取装有设备包的归档成员。若所有者筛选明确排除了这个包，[兼容对象](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L787-L813) 只在 `.oxlink` 定义弱锚，不会伪造一个可发现的 `.oxart` 包。
2. **将被删除的主机代码仍引用设备专用 extern。** 按 [COFF 写入器注释](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L750-L785)，宿主链接器先解析未定义符号，之后才用 `/OPT:REF` 移除无用代码。[后端收集链接名](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/src/lib.rs#L1151-L1172)，[写入器生成](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L844-L875) `/alternatename:外部名=锚名`。强定义仍可胜出。锚指向数据，不能把这条替代规则当成可在 CPU 上调用的函数实现。

最后可以用同一问题反查整条路径。若 `kernel` 已从设备镜像消失，修宿主锚救不回来。若库成员压根没进入宿主程序，重新编译一份完全相同的 cubin 也无济于事。[四种宿主对象的往返测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L1293-L1328) 能验证载荷和策略读写一致，实际链接、装载和运行仍需分别验证。

---

[对照本章的 83 条源码批注](../annotations/link.md) · [全部章节](README.md)
