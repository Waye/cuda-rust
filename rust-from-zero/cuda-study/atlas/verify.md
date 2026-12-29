# 验证与反例｜一个安全的内核，能把答案全算错吗？

把 [safe_vecadd 的加法](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/examples/safe_vecadd/src/main.rs#L43-L56) 改成减法，启动尺寸、数组长度和下标全部保持原样。逐项核对它声明的三条性质，你会发现每条仍可成立。又或者，把 1,025 个输出交给 4 个各含 256 个线程的块。所有实际发生的访存都可以合法，最后一个元素却永远没人写。

这些思想实验解释了仓库为什么保留三条独立路线。Lean 把程序和一组前提变成可检查的命题，CPU 与 GPU 差分测试比较具体执行，PTX 调度测试在同一个示例上改变线程相对进度。以下按提交 `b6464743` 的源码精读，测试用例均用于说明预期行为，本文未运行这些测试。

## 01 / 把“安全”拆成三个量词

同一文件给出 [类型包裹的索引](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/examples/safe_vecadd/src/main.rs#L24-L37)、普通可变切片和 [反向写入](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/examples/safe_vecadd/src/main.rs#L61-L73)。三者共享一组验证属性。读 Lean 定义时，先圈出量词，再看它们各自约束谁。

| 请求的性质 | 在模型中要说明什么 | 破坏它的最小改动 |
| --- | --- | --- |
| [no_oob_idx](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/CudaOxide/Contracts/Program.lean#L25-L32) | 对任意有效输入、线程、到达的目标切片访问，索引严格小于长度 | 把边界判断写成 `i <= len` |
| [disjoint_writes](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/CudaOxide/Contracts/Program.lean#L48-L59) | 取同一参数上的两次同址访问，至少一次写入时，二者必须来自同一线程 | 索引只取块内 lane，忽略块号 |
| [writes_all_elems](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/CudaOxide/Contracts/Program.lean#L173-L191) | 给定合规且覆盖够大的网格，每个输出下标都能找到一个实际启动并无陷阱到达写入的线程 | 只让偶数下标的线程写入 |

第二条连跨线程的读写冲突也约束。第三条需要构造见证。以反向写入为例，给定目标位置 `j`，选线程 `i = n - 1 - j`，再代回写址就得到 `j`。这说明证明可以覆盖地址重排，也说明它没有检查写入的浮点值是否等于预期的数学函数。

接下来问谁负责保证线程数足够。Lean 的覆盖命题把 `len ≤ grid.x × block.x` 放在箭头左边。[宿主宏生成的检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L752-L791) 从准备好的配置取实际尺寸，以 `u64` 计算容量，失败时带着两侧数值返回 `SizeRequirementViolated`。对于开头的漏算例，左边为 1,025，右边为 1,024。跳过这条受检启动路径，调用者就要自己满足该前提。当前宏还 [限制全覆盖请求在一维域](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L674-L696)，不能据此推广到任意二维网格。

### 同时阅读正例、拒绝样例和反例

[正例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/tests/vecadd/Accepted.lean#L15-L45) 证明长度 1,000 可以借助 4 × 256 个线程覆盖，额外的 24 个线程需要保护条件。[拒绝样例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/tests/vecadd/RejectedCoverage.lean#L8-L12) 故意要求证明 `5 ≤ 2 × 2`。[构造出的反例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/tests/vecadd/Counterexamples.lean#L39-L52) 更进一步，明确给出下标 4，并证明不存在合法块号与 lane 的组合能写到它。一般情况下，自动化工具没有找到证明，仍可能是模型或证明策略能力不足。一个能推出矛盾的具体见证更有诊断价值。

[测试驱动](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/check.py#L103-L132) 要求正确用例通过，还检查故意失败的用例是否出现指定证明错误。屏障组甚至要求只有一个错误且点名对应检查器。这样，导入失败或拼写错误就不会替一条错误性质“通过测试”。代价是工具改变诊断文字时这些测试也要维护。

## 02 / 从一条 Rust 属性到可删除的断言

沿着一个 `a[i]` 读，可以看清 Rust 与 Lean 怎样分工。

1. [编译器准备阶段](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L204-L227) 在变量提升和聚合值转发后调用验证器，之后才进入需要原始循环结构的可选变换。开启保留完整变量信息的调试模式时，[代码显式拒绝验证内核](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-codegen/src/prep.rs#L92-L109)。**设计推断**是此处已经能沿 SSA 定义追踪值，同时循环还没有被展开复制。
2. [runner 的筛选](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L541-L565) 只收带验证属性的 `mir.func`。[翻译入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate.rs#L70-L81) 检查 IR，解析 [块形状与集群约束](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/spec.rs#L613-L671)，再由 [程序转录器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L482-L539) 按反后序重编号，登记共享内存、屏障和张量内存加载点。合流处若两条路径带来不同指针来源，[显式记录冲突](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L433-L444)。
3. [Rust 生成的 Lean 模块](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L480-L499) 给出 `MirFunc`、符号状态表以及关于事件收集的等式。[validSymFunc](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/CudaOxide/Proofs/Program/Invariant.lean#L727-L765) 核对入口寄存器、路径条件和同步阶段，对可达块做符号执行并检查后继。全局内存越界证明再调用 [vcNoOobGlobal_of_table](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/CudaOxide/Proofs/Program/Vc.lean#L519-L537)，把任一具体访问对应到带路径条件的符号事件，从逐事件证明中取出该访问的界限。
4. 精读 [MirAssertRedundant](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/CudaOxide/Contracts/Program.lean#L148-L158)。命题要求在所有可达块入口执行完断言之前的语句后，条件必定为真。[PendingAssert](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/translate/program.rs#L446-L459) 同时记录模型编号和真实 IR 操作句柄。[runner](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L591-L645) 等所有必要检查成功后才按句柄擦除断言。只导出供检查的文本会提前返回，不能据此声称证明通过。

这里有两个容易忽略的工程细节。其一，[超过 64 块且涉及屏障或 TMEM 的内核](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/codegen.rs#L61-L76) 才分拆证明，内核之间串行，同一个内核的两个部分可以并行，避免峰值内存随内核总数成倍增加。其二，[证明缓存](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L108-L138) 纳入工具链声明、库文件和整段生成文本。命中时 [信任本地成功标记](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L313-L336)，重新检查时还会 [拒绝占位证明和意外公理](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L381-L417)。

[成功日志](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/lean-exporter/src/runner.rs#L655-L668) 也列出了仍需信任的组件。从 rustc 取到的程序是否被忠实翻译，后续 LLVM、汇编器和驱动能否维持语义，都超出这份内存与同步证明的范围。

### 验证器自己也会犯什么错

[一个真实回归样例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/tests/program/RejectedUniformKeyCollision.lean#L19-L48) 只有 64 个线程。warp 0 的一个线程在 `p0 + 1 == 0` 时发出到达信号，warp 1 在 `p1 + 2 == 0` 时等待。两个条件各自在自己的 warp 内一致，但彼此没有逻辑联系。取 32 位数 `p0 = 0` 和 `p1 = 0xfffffffe`，后者加二回绕到零，等待端进入而发送端缺席。

为什么检查器曾可能认错？两个分支复用了暂存编号 50、51。若把编号相等当作表达式相等，就会凭空补出一次信号。提交 `32ad24eed` 修复了这类条件身份混淆。当前 [Lean 从 MirFunc 推导控制流](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/CudaOxide/Mir/DeriveCfg.lean#L723-L745) 时区分多次赋值、本地参数和稳定的全局值。[负例的最后几行](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/tests/program/RejectedUniformKeyCollision.lean#L50-L62) 特意让两份一致性证书先成立，再要求更强的屏障命题失败。这个区别同样出现在 [共享内存竞争定义](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/oxide-proofs-preview/CudaOxide/Contracts/Program.lean#L104-L131) 中，只有屏障一致，两个线程的阶段编号才有共同含义。

## 03 / 把编译器当作实验对象

如果问题出在整数转换或浮点运算，改变一下输入程序比继续加强地址证明更直接。[Rustlantis 适配器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/tools/mir_generator.py#L329-L357) 将生成的 MIR 观测点改写成元组，筛掉单元类型，拒绝无法编码的值。没有观测点时，[适配器可退回观察非空返回值](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/tools/mir_generator.py#L406-L428)。若返回值也是单元类型，这条轨迹可能没有任何数据贡献，两个摘要相同的信息量很低。

[同一个示例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/rustlantis-smoke/src/main.rs#L81-L113) 内含手写样例和生成样例。[宿主先求两个参考值](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/rustlantis-smoke/src/main.rs#L120-L156)，再用一个块、一个线程运行设备版本，分别读回两个 `u64`。选择单线程还有明确的实现原因，[轨迹状态](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L22-L46) 是共享的 `static mut`，没有给并发写入提供同步。数组按下标、元组按字段递归折叠，绕开了填充字节和设备格式化输出。这项实验能观察选中值的差异，无法由相同摘要推出整个执行等价。

浮点数最能体现如何设计参照系。[编码器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/src/trace.rs#L124-L153) 统一 NaN 载荷，其余值逐位保留，因此正负零仍可区分。[运行脚本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/tools/run_seed.py#L204-L214) 又单独关闭乘加融合，避免 CPU 两次舍入与设备一次舍入的合法差异淹没异常。若要测试融合本身，就需要另一个使用相同舍入语义的参照实现。

还要检查输入是否有定义。[独立的 Miri 扫描](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/tools/miri_sweep.py#L82-L131) 用一份已知会违反指针来源规则的程序校准检测器，再 [对生成程序执行检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/tools/miri_sweep.py#L236-L270)。常规 [逐种子脚本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/tools/run_seed.py#L156-L183) 没有自动调用这一步。它把运行中既无匹配也无差异标记的情况统归 `COMPILE_FAIL`，因此看到这个标签还要翻日志排除设备初始化、装载等失败。

## 04 / 固定程序，改变谁先走到屏障

单线程比较无法暴露生产者与消费者的时序问题。`ptx-schedule` 选择在 PTX 上加入延迟。**设计推断**是这个阶段既能看到设备实际发出的同步指令，又能用同一个宿主示例和输入做对照。

### 先恢复结构，再选择插入点

[Document::parse](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L220-L263) 保留原文和词元跨度，在同一份语句索引上建立指令、标签、声明等视图。[注释与字符串](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1345-L1362) 被等长空格遮蔽，原始字节编号不变。[控制流恢复](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/cfg.rs#L188-L221) 再校验版本、函数体和分支关系。词法花括号与基本块不是一一对应的，因而 [Pliron 投影](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/projection.rs#L227-L261) 使用源节点标识把两种结构关联起来。

调度分析直接消费文档和 CFG。[analyze_ptx](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L118-L169) 除了挑选原子、栅栏和集体操作，还把跳往同序或更早块的分支作为潜在回边，借此碰到轮询循环。这是按源码顺序作的近似，不能证明该边一定导致循环。[指令分类器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L358-L405) 特别区分张量描述符修改与发布它的栅栏，才能单独拉长两者之间的窗口。若遗漏一种新指令拼写，该位置连静态清单都不会出现。

[扰动器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L185-L222) 在强度 1、无焦点时以 75% 的概率选点。有焦点时匹配项提高到 95%，其余降至 15%。[普通延迟抽样](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L465-L484) 仍可能取零，所以要区分候选、选中与实际插入。回边只在分支前延迟，否则跳走的线程可能根本遇不到休眠指令。遇到 [内联汇编](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L279-L294) 还要把编辑点移到标记之外。相同种子能 [重建改写文本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L564-L585)，无法指定 GPU 下一次的真实交错次序。

### 最容易误判的是测试框架自身

[基线检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L254-L308) 先要求构建结果有 PTX 文件，写出静态位置清单，原程序通过后才试变体。[每个种子](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L362-L403) 既保存新 PTX，也更新示例副本中的 [内嵌产物](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L819-L872)。只改磁盘旁边的文件，加载器可能根本看不到。只有 NVVM、缺少独立 PTX 的构建也不能直接走这条流程。

[监控器并发读取两路日志](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L748-L768)，防止子进程因管道写满而被误判为挂起。[超时后复跑原程序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L707-L720) 若也失败，先标记设备可能失去响应。再看 [确认逻辑](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L403-L432)，它统计每次是否都出现某种异常，甚至不要求各次异常类别一致。确认标志本身无法证明竞争的根因。

最后做一次跨文件核对。示例打印 `MISMATCH` 后以 1 退出，[差分脚本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/tools/run_seed.py#L156-L163) 按文字认作不一致，[调度脚本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L789-L807) 却优先看非零退出并标成 `Crash`。读报告时务必一起看基线、退出码、日志和实际改写位置。只有弄清观测条件，才能判断下一步该修合约、查编译结果，还是追踪屏障两侧的执行顺序。

---

[对照本章的 79 条源码批注](../annotations/verify.md) · [全部章节](README.md)
