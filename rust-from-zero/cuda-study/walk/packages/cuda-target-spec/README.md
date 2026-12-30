# cuda-target-spec · 同一张 5070 为什么会对应不同的目标判断

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-target-spec/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs) · 1020 行 · 40 段 · 52 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

选择目标要同时满足硬件架构、后缀与 PTX 版本。已知设备型号仍不能跳过工具链支持表。　[L515–528](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L515-L528)

**接着读**　[选择工具包](../cuda-toolkit-discovery/README.md)

<details>
<summary>逐段核对原文（40 段）</summary>

先分开四个问题。字符串能解析吗？它能代表探测到的真实设备吗？指定后端有这条目标记录吗？代码能无条件假设的数值下限是多少？例如 `compute_120f` 只适用于其中一部分问题。见 [Windows 对照实验](../../checks.md)。

## 按源码顺序

**[L1–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L1-L26)**　把多个后端、工具和探针需要的目标语法集中到一处。开头就限定了一张表的适用范围，它记录固定 LLVM 23 后端行为，不能外推到所有 CUDA 编译器。

**[L27–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L27-L60)**　`CudaArch` 只保存数值和可选后缀。输入前缀不属于身份。`new` 要求能力值至少 10，后缀只能为空、a 或 f。通过构造仅证明语法，未证明硬件存在。

**[L61–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L61-L75)**　`capability` 和 `suffix` 让调用者明确自己取的是哪部分。按项目规则，a 表示架构特定目标，f 表示家族；只比较数字会丢失约束。

**[L76–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L76-L94)**　`uses_legacy_llvm` 在 100 以下返回真。`sm`、`compute` 复用 render，分别为 cubin 工具和 libNVVM 生成拼写。选择输入方言依赖数值，拼写保留后缀。

**[L95–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L95-L124)**　`DeviceArch::from_str` 先限制 sm_，再复用 CudaArch 的通用检查并排除 f。一个编译兼容范围不能当作物理设备探测结果。`sm_120a` 和 `compute_120a` 在这层结果不同。

**[L125–143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L125-L143)**　`From<DeviceArch>` 取出内部值，`AsRef` 借用它。窄类型可以无条件转宽类型，反向需要重新满足约束。`render_parts` 不保留输入的数字前导零。

**[L144–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L144-L170)**　`CudaArch::from_str` 先识别 sm_ 或 compute_，按 ASCII 数字前缀切割，匹配剩余完整后缀，解析 u32 后交 new。空数字、超范围、重复后缀会失败。因为前缀限定 ASCII 数字，所以这个字符数也能作字节切点。

**[L171–197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L171-L197)**　Display 规范成 sm_。CudaArchParseError 存目标和静态原因并实现标准错误。走到 new 后目标可能已经规范化，原始字符串并非每次都原样保留。

**[L198–212](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L198-L212)**　`TargetPtxFloor` 包含能力、精确后缀与按十进制编码的 PTX 版本。一个结构复用两张表，调用者要先明确查的是哪个关系。

**[L213–224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L213-L224)**　`ARCH_INTRODUCTION_PTX` 只为指令目录中使用的硬件下限提供最低引入版本。注释将早期记录和 CUDA 13.2 ptxas 逐级探测区分开。它给指令要求提供下界，不能代替逐指令判断。

**[L225–260](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L225-L260)**　早期记录从 11、20、30、53 到 60、61、70，数字与 PTX 版本并不是可直接换算的比例。例如 53 对 42，60 和 61 都对 50。

**[L261–292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L261-L292)**　后续 75、80、86、89、90、100 对应 63、70、71、78、78、86。这里没有 120 条目，拿这张表问本机目标会得到未收录。

**[L293–306](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L293-L306)**　`arch_introduced_ptx` 同时比较 capability 与 suffix。找不到返回 UnsupportedTargetError，不按大小查近邻。

**[L307–357](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L307-L357)**　`RECORDED_PTX_FLOORS` 则是另一张 LLVM 表。前九个普通目标从 70 到 90。sm_88 对应 90，sm_89 又是 78，清楚地说明不能按 SM 数值做版本插值。

**[L358–387](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L358-L387)**　普通 100、101、103、110、120、121 的默认 PTX 依次为 8.6、8.6、8.8、9.0、8.7、8.8。这里默认优先级是表序，不是 PTX 版本排序。

**[L388–422](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L388-L422)**　a 组从 90a 开始。90 的默认值为 7.8，90a 提高到 8.0；120a 与 120 同为 8.7。默认版本相同也不能把架构后缀扔掉。

**[L423–454](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L423-L454)**　f 组中 100f、101f、103f、120f、121f 为 8.8，110f 为 9.0。明确指定 `sm_120f +ptx87` 在本机 llc 被拒绝，8.8 成功。

**[L455–484](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L455-L484)**　`UnsupportedTargetError` 表示缺少记录，与字符串非法分开。`recorded_ptx_floor` 也要求完全匹配，因此普通、a、f 三类不会互相填补缺项。

**[L485–494](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L485-L494)**　`is_known_nvvm_target` 在记录表之外单列 107、107a、107f。这是项目给 NVVM 路线开的入口，不能据此认为本机 llc 或当前 Toolkit 一定接受。

**[L495–514](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L495-L514)**　`PtxSpelling` 的私有字段把受支持的显式特性限制在 12 个离散数值内。`from_spelling` 用常量可求值的循环精确检查。某个默认 PTX 版本可以存在，同时并不在这个显式选项表内。

**[L515–528](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L515-L528)**　`round_up` 在有序表中取第一个不低于门槛的写法。74 向上变 78，92 返回 None。`get` 取回编码值。

**[L529–547](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L529-L547)**　`feature` 将合法成员映成固定的 +ptx 字符串。unreachable 依赖私有构造器和 match 两处同步维护，下面的穷举测试用来防止新增表项后漏了名字。

**[L548–570](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L548-L570)**　`feature_beyond_floor` 只在显式版本更高时提供覆盖。`spelling_feature` 要求精确成员，`spelling_at_least` 可以向上选，两者不能互换。

**[L571–579](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L571-L579)**　Rust cfg 比较字符串。把“至少多少”转成一组累积开关，能力 86 就能同时回答 70、75、80、86。阶梯中没有 89，仍可以使用 86 这一级。

**[L580–607](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L580-L607)**　`DEFAULT_SM_FLOOR` 是 80。`resolve_sm_floor` 对非空显式目标先 trim 后解析，错误立刻返回。有设备提示而没有显式目标时用 min(80, 设备能力)。探测到 120a 也只得到保守的 80。这是设备代码能假定的下界，不能直接当成最终选中的 PTX 目标。

**[L608–615](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L608-L615)**　`sm_floors_at_most` 按表序惰性过滤。低于首级就没有开关。数值阶梯单独不代表 a 和 f 专属能力。

**[L616–654](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L616-L654)**　测试构造器 device 按窄类型解析。首组用例覆盖无目标、老卡提示降低、较新设备提示不提高，以及显式目标在两个方向上都优先。

**[L655–682](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L655-L682)**　空字符串与纯空白被视为未配置。首尾空白可去掉。a/f 不额外提高数值门槛，错误名称和单数字值则必须报错。

**[L683–710](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L683-L710)**　两个阶梯测试固定严格递增、包含默认值，再用 86、120、75、89、50 检查累积、夹在两级之间以及低于最小值的情形。

**[L711–742](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L711-L742)**　遍历记录表检验 DeviceArch 的前缀和 f 限制，另测错误后缀、超出 u32 等输入。107 组只属于 NVVM 规则，102a 虽能通过语法却不被这张策略表认可。

**[L743–768](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L743-L768)**　用 75、90a、100f、120 对照两种前缀与旧方言选择，再测无前缀、大写、后缀多字符和其他设备体系拼写的拒绝。

**[L769–803](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L769-L803)**　`recorded_floors_keep_selection_preference_order` 把分组编码成 0、1、2，滑窗比较分组和能力。任何提前插入的家族目标都可能改变第一个满足条件的结果，因此表序本身就是行为。

**[L804–816](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L804-L816)**　`construction_from_parts_and_text_agree` 从字段建值再格式化、重解析，对过小数字和未知后缀也验证两条路径同样拒绝。

**[L817–846](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L817-L846)**　逐项比对 get、feature 与字符串写法，再测未登记的 74、上界 91 和超界 92。`feature_beyond_floor` 分别测高、相等、低三种输入。

**[L847–871](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L847-L871)**　以下受 cfg(unix) 限制。TestDir::new 按进程与线程隔离文件，Drop 尝试移除临时目录。Windows 普通测试统计不包含这一组。

**[L872–919](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L872-L919)**　`rust_toolchain_llc` 从 rustc sysroot 和主机三元组定位工具，`llvm_23` 再检查版本，不符则跳过。版本约束决定这份测量能拿来验证哪张表。

**[L920–958](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L920-L958)**　`module` 写出只有一个空函数的小型 NVPTX IR。`lower` 传目标和可选 PTX 特性；`emitted_ptx_isa` 从 .version 还原数值。最小输入隔离了算法和指令需求对默认选择的影响。

**[L959–979](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L959-L979)**　全表测试逐项用无特性覆盖的 llc 默认结果比对记录。本机额外检查了 .target，防止只看版本而遗漏目标被替代的情况。

**[L980–999](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L980-L999)**　对 90a 用 8.0 作为正例、7.8 作为反例。反例除了退出失败，还需报告最低 PTX 版本，避免把文件不存在误判成正确拒绝。

**[L1000–1020](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L1000-L1020)**　对 103a 反过来先试被拒的 8.6，再确认 8.8 可生成。这组用例说明“同为 10x”不能代替精确目标判断。

</details>

<details>
<summary>按函数名查定义（52 项）</summary>

## 直接查定义

[`CudaArch::new` L44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L44-L59) · [`CudaArch::capability` L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L62-L64) · [`CudaArch::suffix` L72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L72-L74) · [`CudaArch::uses_legacy_llvm` L77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L77-L79) · [`CudaArch::sm` L82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L82-L84) · [`CudaArch::compute` L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L87-L89) · [`CudaArch::render` L90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L90-L92) · [`FromStr for DeviceArch::from_str` L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L107-L122) · [`From<DeviceArch> for CudaArch::from` L126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L126-L128) · [`AsRef<CudaArch> for DeviceArch::as_ref` L132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L132-L134) · [`render_parts` L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L137-L142) · [`FromStr for CudaArch::from_str` L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L146-L168) · [`fmt::Display for CudaArch::fmt` L172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L172-L174) · [`CudaArchParseError::new` L184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L184-L189) · [`fmt::Display for CudaArchParseError::fmt` L192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L192-L194) · [`arch_introduced_ptx` L297](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L297-L305) · [`fmt::Display for UnsupportedTargetError::fmt` L461](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L461-L467) · [`recorded_ptx_floor` L475](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L475-L483) · [`is_known_nvvm_target` L490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L490-L493) · [`PtxSpelling::from_spelling` L504](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L504-L513) · [`PtxSpelling::round_up` L516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L516-L522) · [`PtxSpelling::get` L525](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L525-L527) · [`PtxSpelling::feature` L530](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L530-L546) · [`PtxSpelling::feature_beyond_floor` L549](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L549-L555) · [`spelling_feature` L559](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L559-L561) · [`spelling_at_least` L567](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L567-L569) · [`resolve_sm_floor` L596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L596-L606) · [`sm_floors_at_most` L609](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L609-L614) · [`tests::device` L621](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L621-L623) · [`tests::a_detected_device_lowers_the_floor_and_never_raises_it` L629](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L629-L653) · [`tests::blank_env_values_are_not_targets` L658](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L658-L665) · [`tests::architecture_family_suffixes_do_not_change_the_floor` L669](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L669-L672) · [`tests::a_named_target_that_does_not_parse_is_an_error` L678](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L678-L681) · [`tests::the_floor_ladder_is_ascending_and_carries_the_default` L684](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L684-L687) · [`tests::floors_at_most_is_cumulative_and_excludes_higher_rungs` L692](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L692-L709) · [`tests::device_arch_requires_sm_spelling_and_reuses_cuda_grammar` L712](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L712-L741) · [`tests::cuda_arch_parses_and_renders_api_specific_spellings` L744](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L744-L759) · [`tests::cuda_arch_rejects_ambiguous_or_malformed_targets` L761](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L761-L767) · [`tests::recorded_floors_keep_selection_preference_order` L782](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L782-L802) · [`tests::construction_from_parts_and_text_agree` L805](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L805-L815) · [`tests::every_ptx_spelling_has_one_canonical_feature` L818](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L818-L831) · [`tests::feature_beyond_floor_only_renders_supported_newer_spellings` L834](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L834-L845) · [`tests::backend::TestDir::new` L856](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L856-L864) · [`tests::backend::Drop for TestDir::drop` L867](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L867-L869) · [`tests::backend::rust_toolchain_llc` L872](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L872-L895) · [`tests::backend::llvm_23` L897](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L897-L918) · [`tests::backend::module` L920](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L920-L924) · [`tests::backend::lower` L926](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L926-L947) · [`tests::backend::emitted_ptx_isa` L949](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L949-L957) · [`tests::backend::recorded_floors_match_llvm_23_defaults` L960](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L960-L978) · [`tests::backend::sm_90a_requires_ptx_80` L981](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L981-L998) · [`tests::backend::sm_103a_rejects_ptx_86_near_miss` L1001](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-target-spec/src/lib.rs#L1001-L1018)

</details>
