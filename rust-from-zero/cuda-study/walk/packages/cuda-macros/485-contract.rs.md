# cuda-macros · 把启动契约编译为可拒绝的主机检查

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs) · 915 行 · 22 段 · 21 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

宏先把启动约束限制为能识别的表达式，随后才能生成主机判断。涉及本次实参的条件要留到启动前检查。　[L440–490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L440-L490)

<details>
<summary>逐段核对原文（22 段）</summary>

一份声明在这里有三个不同的时间点。宏展开时解析并核对可用参数，准备时把几何与设备资源比对，实际启动时才把本次缓冲区长度和标量代入。把后两步合并会丢掉复用价值或遗漏变化的参数。

## 按源码顺序

**[L1–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L1-L60)**　DynamicSharedContract 表达固定值和闭区间。解析层 LaunchContractArgs 保存直接写在属性中的字段，CudaModuleLaunchContract 还接纳来自 launch_bounds 的线程上限。

**[L61–132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L61-L132)**　`parse` 对每一项先按键识别并查重。域和尺寸按字面量读，窄坐标只接受 u32，动态内存、最低能力和 requires 各自解析。未知字段立即报错，避免拼错后静默使用默认值。

**[L133–167](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L133-L167)**　domain 必填而且只能是 1 至 3。固定共享量与区间互斥，检查上下界顺序，未声明时用精确零字节。

**[L168–199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L168-L199)**　最大字节为零时默认对齐 1，其余默认 16。对齐必须是非零二次幂。固定块未给时的分支只有注释，真正的验证要等读完其他属性。最低架构初值为 (0,0)。

**[L200–234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L200-L234)**　`parse_requires_relations` 要一组非空的表达式，实际语法检查推迟到能看见形参的阶段。dynamic_shared_max 统一取上限，reject_duplicate 将错误指回第二次出现的键。

**[L235–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L235-L269)**　`parse_u32_triplet` 与 `parse_u32_pair` 都先核对数量再逐项解析。前者用于三轴块，后者服务区间与架构，元组长度不足不会走到 unwrap。

**[L270–313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L270-L313)**　`cuda_module_cluster_dim` 从对应属性取三维信息。协作和程序化依赖属性只检查是否为裸路径，任何附加参数都会触发诊断。这里每种查找遇到第一个匹配即返回。

**[L314–356](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L314-L356)**　`cuda_module_launch_contract` 首先排除多份契约，无契约直接返回 None。存在时检查 verify 数量和可变切片的验证覆盖，再核对固定块与簇是否超出声明域。

**[L357–386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L357-L386)**　如果没有固定块则要求有最高线程数。上限是字面值时就地用受检乘法比对固定形状。依赖泛型特化的表达式需留给 [生成的常量断言](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/launchers.rs#L220-L239)。

**[L387–405](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L387-L405)**　使用簇时最低能力至少提升到 (9,0)，再核对参数关系，收拢为生成器可消费的契约。保留的 requires 仍是表达式树。

**[L406–439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L406-L439)**　`requires_grammar_help` 给出当前内核真正可用的名字。接受的无符号标量直接列名，各种缓冲区只列 name.len()。帮助信息与检查使用同一份分类。

**[L440–490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L440-L490)**　`validate_requires_relations` 每条顶层必须恰为一次比较，左右分别递归。requires_comparison_op 枚举六种比较，requires_arithmetic_op 只列加减乘。多个关系通过列表组合。

**[L491–565](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L491-L565)**　`validate_requires_operand` 要求字面量能化成 u64。路径必须是单个已知参数，普通切片不能直接比较，带符号整数与其他非无符号标量各有明确错误消息。

**[L566–618](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L566-L618)**　方法调用仅允许在已知切片参数上直接调用无泛型、无参数的 len。链式访问、未知接收者、标量上碰巧存在的同名方法都不能进入这套关系语言。

**[L619–661](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L619-L661)**　括号、分组、加减乘递归检查。嵌套比较要求拆开，除法与取模被明确排除，避免截断、除零和证明端不一致。其余语法走统一拒绝路径。

**[L662–705](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L662-L705)**　`RequiresLenAccess` 记录三类主机形参的读长度方式。`render_requires_expr` 把已经核实的表达式重新渲染成可读的条件，故障时用户能从数值找到原参数。

**[L706–751](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L706-L751)**　`generate_requires_checks` 没有契约时不生成检查。普通 requires 为空仍可能需要一维 writes_all_elems 的容量检查。为每条比较生成独立作用域，两侧各求值一次，比较失败带回内核名、条件文本和双方 u64 数值。

**[L752–793](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L752-L793)**　覆盖条件只在 domain=1 且有指定目标时附加。按主机形参形式取得长度，和准备对象里 grid.x×block.x 作比较。这里的两项为 u32，拓宽后相乘不会超出 u64。这个条件检查线程容量，内核真的逐项写入仍须看程序与验证义务。

**[L794–828](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L794-L828)**　`requires_operand_tokens` 把已验字面量变成 u64 值，标量做无损拓宽。同步、借用异步和拥有异步分别从对象、trait 引用、对拥有值重新借用取得长度。

**[L829–856](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L829-L856)**　递归生成子树，用 checked_add、checked_sub、checked_mul 代替普通运算。越界通过问号返回 SizeRequirementOverflow，比较为假才用 SizeRequirementViolated。生成器中的 unreachable 依赖前面的语法检查完整。

**[L857–878](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L857-L878)**　`cuda_module_launch_bounds` 只保留唯一 launch_bounds 的最大表达式，最低驻留提示不参与本处线程数检查。

**[L879–915](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L879-L915)**　`validate_dimensions_for_domain` 排除空轴，一维要求 Y 和 Z 为 1，二维要求 Z 为 1。`cluster_tokens` 把可选簇配置转成 builder 调用，有值才追加。

</details>

<details>
<summary>按函数名查定义（21 项）</summary>

## 直接查定义

[`Parse for LaunchContractArgs::parse` L62](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L62-L197) · [`parse_requires_relations` L204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L204-L215) · [`dynamic_shared_max` L217](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L217-L222) · [`reject_duplicate` L224](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L224-L233) · [`parse_u32_triplet` L235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L235-L251) · [`parse_u32_pair` L253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L253-L268) · [`cuda_module_cluster_dim` L270](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L270-L280) · [`cuda_module_cooperative` L282](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L282-L295) · [`cuda_module_programmatic_dependent_launch` L297](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L297-L312) · [`cuda_module_launch_contract` L314](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L314-L404) · [`requires_grammar_help` L408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L408-L438) · [`validate_requires_relations` L443](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L443-L470) · [`requires_comparison_op` L472](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L472-L482) · [`requires_arithmetic_op` L484](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L484-L489) · [`validate_requires_operand` L494](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L494-L660) · [`render_requires_expr` L680](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L680-L704) · [`generate_requires_checks` L714](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L714-L792) · [`requires_operand_tokens` L796](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L796-L855) · [`cuda_module_launch_bounds` L867](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L867-L877) · [`validate_dimensions_for_domain` L879](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L879-L906) · [`CudaModuleLaunchContract::cluster_tokens` L909](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L909-L914)

</details>
