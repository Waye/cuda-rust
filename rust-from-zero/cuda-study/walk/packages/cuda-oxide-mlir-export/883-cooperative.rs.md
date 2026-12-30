# cuda-oxide-mlir-export · 如何在 CPU 检验导出的指令地址

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs) · 1111 行 · 30 段 · 23 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

在 CPU 上逐个枚举线程、布局和宽度，能先查出生成地址与计划不符的第一个字节。它无法测量真实设备吞吐。　[L531–559](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L531-L559)

<details>
<summary>逐段核对原文（30 段）</summary>

这个测试文件有两种证据。检查文本能知道某个操作出现了几次。解释器把实际生成的整数和指针运算执行到访存之前，能核对具体地址和有效字节数。这两类结果都没有测 GPU 延迟，也没有实际访问示例中的指针。

## 按源码顺序

**[L1–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L1-L58)**　shared_layout 用 64×64 行主序和元素单位 S〈3,3,3〉作默认共享布局。append 将操作追加到给定块，辅助函数按要覆盖的差异组织。

**[L59–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L59-L99)**　module、copy_module、module_with_layout、module_with_copy_plan 逐层放开行数、共享布局和完整复制计划。CopyPlanFixture 是包含 atom、三张基本图和共享组合图的元组。

**[L100–122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L100-L122)**　module_with_copy_storage 注册两种方言。可选整数或 f16 为元素，两端指针的 pointee 同步改变，避免预期的宽度错误被类型不一致掩盖。

**[L123–142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L123-L142)**　复制和矩阵读取分别使用九参数与五参数的无返回函数。构造函数、块和参数，保持整条翻译入口与实际 IR 一致。

**[L143–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L143-L186)**　默认计划 16×8 个线程，每线程复制 rows/16 行，每行 8 个半精度数。把行距约数 8 和元素类型传进 CuteCopyG2SOp。另一条分支从角色建 CuteLdmatrixOp。末尾统一添加返回。

**[L187–209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L187-L209)**　64×64 的块每线程得 32 个值，16 B 一组共四组。数 NVVM 复制操作，要求 cg、select 和 XOR 存在。commit、wait 仍由外层负责，源操作名应当消失。

**[L210–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L210-L235)**　四种角色检查寄存器数量、row 或 col 布局以及结果 store 数量。B 取两个，其余三种取四个，BPairKMajor 和 BPair 选择的布局不同。

**[L236–260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L236-L260)**　function_block 递归进入 GPU 封装，has_function 先判断子树中是否含目标函数。取首个目标块，适用于这些单函数的测试输入。

**[L261–283](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L261-L283)**　memory_arguments 给每个 SSA 参数绑定本次 u64 数值。顺序读操作，按 id 取输入，查询整数属性。解释器只支持当前要测试的地址运算子集。

**[L284–309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L284-L309)**　加减乘按回绕语义处理，另支持除余、位运算、最小值、比较谓词 6 与 7 及选择。遇到未知谓词立即失败，避免悄悄使用错误的语义。

**[L310–341](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L310-L341)**　GEP 依据元素类型缩放，i8、i16、i32、f16 分开。遇复制就记录参数继续，遇矩阵读取就记录后终止。普通整数结果按实际位宽截断，指针保留 64 位。

**[L342–380](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L342-L380)**　对有符号和无符号 16 位存储各跑三种 atom，8×128 的块有 128 个线程，每人八个元素。检查 GEP 使用整数载体，避免意外的浮点转换。

**[L381–435](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L381-L435)**　五种运行形状覆盖完整、部分、右下角、空矩阵和极大编号。按宽度核对每线程生成的指令数，独立计算局部重排地址，用 u128 计算全局逻辑范围，再逐组比较目标、源与有效字节。

**[L436–469](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L436-L469)**　8、32、64 位整数各构造一份合法的相关布局，要求在导出时得到包含 16-bit 的错误。这给出了 [两字节限制](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/cooperative.rs#L40-L51) 的反例。

**[L470–530](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L470-L530)**　16×64 的默认 f16 块每线程只有一条指令。遍历六种形状和全部 128 个线程。越界时必须同时看到安全基址与零字节数，局部目标仍然是该线程自己的位置。

**[L531–559](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L531-L559)**　扩展到六种线程排布和三种指令宽度，包含 6 线程、1024 线程与列先变的情况。按位掩码代替取余、只保留 warp 内编号两类错误都会被暴露。

**[L560–593](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L560-L593)**　共享区加 8 元素固定偏移后再重排。强制每线程三个 atom，既查数量也查各自生成的 size 属性。

**[L594–634](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L594-L634)**　运行输入包括 2³² 以上的行列数和很高的地址。按被测的两种线程顺序分别反解行与列组，保证没有把只有低 32 位正确的计算算作通过。

**[L635–675](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L635-L675)**　目标使用共享布局的受检字节求值，源坐标再次使用加宽的独立计算。逐组比较目标指针、源指针和有效字节数，失败消息包含输入形状与所属线程。

**[L676–708](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L676-L708)**　对 A、B、BPair 按 32 个 lane 核对共享地址与 16 B 对齐。B 的窗口只有八列，另外两种按半 warp 选择列块。

**[L709–749](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L709-L749)**　检查在已证明范围内的标量索引走 i32。GEP 入口仍核对 64 位索引。中间值变窄与最终指针宽度是两个决策。

**[L750–788](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L750-L788)**　确认四种角色都能把统一窗口与 lane 相关增量分为两条相连 GEP。先把 lane 形参标记为依赖源，顺序传播到使用者，要求首段独立，第二段确实依赖 lane。

**[L789–821](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L789-L821)**　成对给出 i32 上界内外、负步长、空轴、超大轴、错秩和嵌套布局。即便最后求和看似可表示，仍要检查单个中间项、乘积和固定位移。

**[L822–844](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L822-L844)**　正反方向重排都试最高相关位。零位恒等重排单独处理。最后用元素单位的布局确认窄地址证明以字节图为前提。

**[L845–949](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L845-L949)**　组合 15 份布局，包括负固定偏移、负步长、逆向重排、超过 32 位和嵌套的例子，依次转为字节单位。

**[L950–1010](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L950-L1010)**　对四种角色分别翻译。先核对生成一段还是两段 GEP，再单独核对算术宽度。可以安全缩小整数宽度也不一定能拆开窗口与 lane。

**[L1011–1045](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L1011-L1045)**　按角色手列四个子矩阵的位置，穷举完整窗口和所有 lane。将行列编码为逻辑格号交给布局求值，检查解释目标 IR 得到的地址与它一致。

**[L1046–1064](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L1046-L1064)**　大范围超出证明预算或窗口不完整时，即便 i32 证明成功，也应放弃拆分优化。

**[L1065–1076](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L1065-L1076)**　K 连续的成对 B 片段需要同一 N 的两个 K 半段落在相邻寄存器。先建它与 A 的两份实际导出结果。

**[L1077–1111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L1077-L1111)**　遍历 4×4 个窗口、四象限与每象限八行，核对物理字节地址和对齐。再把旧 A 的子矩阵号按 0、2、1、3 置换作第二次对照，验证寄存器次序兼容。

</details>

<details>
<summary>按函数名查定义（23 项）</summary>

## 直接查定义

[`tests::shared_layout` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L44-L52) · [`tests::append` L55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L55-L57) · [`tests::module` L60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L60-L62) · [`tests::copy_module` L65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L65-L72) · [`tests::module_with_layout` L75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L75-L83) · [`tests::module_with_copy_plan` L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L89-L98) · [`tests::module_with_copy_storage` L101](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L101-L185) · [`tests::attention_copy_repeats_four_atoms_with_dynamic_zero_fill` L189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L189-L208) · [`tests::attention_matrix_roles_select_normal_and_transposed_loads` L212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L212-L234) · [`tests::function_block` L237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L237-L259) · [`tests::function_block::has_function` L247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L247-L255) · [`tests::memory_arguments` L265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L265-L340) · [`tests::attention_copy_integer16_preserves_storage_and_zero_fills_d128_edges` L344](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L344-L434) · [`tests::attention_copy_rejects_other_integer_storage_widths` L438](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L438-L468) · [`tests::attention_copy_matches_thread_layout_and_zero_fills_edge_bytes` L472](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L472-L529) · [`tests::attention_copy_bounded_threads_preserve_all_atoms_and_u64_bounds` L533](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L533-L674) · [`tests::attention_matrix_lane_addresses_follow_byte_swizzle` L678](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L678-L707) · [`tests::attention_matrix_uses_i32_for_proven_shared_addresses` L711](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L711-L748) · [`tests::attention_matrix_factors_window_and_lane_pointer_offsets` L752](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L752-L787) · [`tests::attention_matrix_i32_proof_checks_each_bound_before_narrowing` L791](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L791-L843) · [`tests::attention_matrix_addresses_match_checked_layout_for_every_window_and_lane` L847](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L847-L1044) · [`tests::attention_matrix_factoring_caps_proof_and_requires_a_complete_window` L1048](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L1048-L1063) · [`tests::attention_k_major_b_pair_loads_contiguous_mma_register_pairs` L1067](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L1067-L1110)

</details>
