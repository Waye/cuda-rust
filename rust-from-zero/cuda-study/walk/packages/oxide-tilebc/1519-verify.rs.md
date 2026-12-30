# oxide-tilebc · 验证了哪些性质，漏掉哪些性质

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tilebc/src/verify.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs) · 615 行 · 21 段 · 18 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

符号与转发关系可以做结构检查。用一个代表长度验证覆盖数，只能说明该样本成立。　[L1–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L1-L30)

<details>
<summary>逐段核对原文（21 段）</summary>

先画清“有多少个位置”和“这些位置落在哪里”的差别。本机对 N=256、F=4 的合法布局只把 lane 步幅从 4 换成 0，验证和写字节码都能成功。枚举后 256 个坐标只落在 8 个不同位置。这个对照只在 CPU 模型中做，没有向 GPU 提交错误布局。

## 按源码顺序

**[L1–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L1-L30)**　文件给自己定了两类任务。检查符号、转发、通配槽等结构，同时拿一个代表性的长度检查覆盖数量。`is_identifier` 限制首字符与后续的 ASCII 范围。

**[L31–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L31-L91)**　`Library::verify` 先检查模块，再检查每个声明并用 HashSet 去重。实现另起一个去重集合，按 implements 名字线性查找声明。所有实现都要有声明，反向未要求每份声明都有实现，所以只给接口也能验证。

**[L92–118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L92-L118)**　`verify_declaration` 在消息中保留声明名。逐个检查常量槽，问号只能在实现中使用，声明的 Index 必须有合法且唯一的名字。至少需要一个运行时实参。

**[L119–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L119-L160)**　实参另用一张名字集合，必须一维。字面量要求正数，表达式不得含除法。收集变量查是否都属于声明参数，无法在这里保证任意实参取值后维度都为正。

**[L161–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L161-L186)**　筛出所有写入位置。为空就没有结果，首尾之差加一大于写入数说明夹了只读项，此时切片查第一个间隔。判断不要求整个可写区间都在尾部。

**[L187–218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L187-L218)**　`verify_implementation` 先查实现符号和个数，再用常量绑定求值。按位置 zip 对应项，把求出的长度、元素、参与者数交给片段验证，之后才比较 access。查的是位置关系，没有在这里要求两侧显示名字逐字相等。

**[L219–226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L219-L226)**　架构名这里只查 is_empty，无空白裁剪。上游导出描述校验更严格，因此直接构造 Library 与经过程宏的输入范围仍有差别。

**[L227–254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L227-L254)**　`verify_parameters` 要求声明的参数数与实现形参数、转发实参数相同。用实现所有片段中最大的 footprint 乘以 64 作为探测值，最小按 F=1 处理。

**[L255–278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L255-L278)**　具名槽要求无重复、同名、作为同一个 Var 原样传递。bindings 给它赋探测值。若多个名字都取同一探测数值，不能据此证明各形参独立变化时仍等价。

**[L279–293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L279-L293)**　通配槽的实参不能引用变量。实际通过空绑定求值，所以不含变量也不含内建量的可计算常量表达式也有通过机会。结果放到声明名下，但这个名字没有放入实现的 named 集合。

**[L294–310](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L294-L310)**　两张布局的变量只能来自实现已声明的具名槽。`eval` 把 HashMap 适配成 Expr 求值所需的按名查询闭包。这里的可见性检查不等于每个表达式都被求值。

**[L311–343](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L311-L343)**　`verify_fragment` 比元素，要求非空正局部形状。fragmap 必须同时有三个形状、三个步幅。为了诊断稳定，把探测绑定按字符串排好再显示。

**[L344–366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L344-L366)**　求值的是 shapes。第三轴等于局部元素数，三轴乘积等于 Tile 大小，第二轴等于同步约定人数。若同步给 0 则跳过人数检查。这里只统计了坐标总数，未枚举步幅产生的实际下标。

**[L367–397](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L367-L397)**　mem_layout 首先要形状和步幅等长。零阶只允许 F=1、Local、只读，防止写回落到按值临时量。非零阶也只检查形状乘积，所以若自定义布局还需另行验证地址覆盖。

**[L398–446](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L398-L446)**　`tile`、`scalar_fragment`、`pointer_fragment` 分别造 128 项逻辑值、零阶标量输入和连续单元素指针。`relu` 组合为一个声明和一个设备实现，分离传值与写回路径。

**[L447–483](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L447-L483)**　`parametric_relu` 让两份片段共享外部传入的 fragmap 和同步配置，便于只改一个维度来测试符号与实例规则。声明与实现都持有 N。

**[L484–512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L484-L512)**　先验合法基线，再在原输出后追加 In 与 Out，要求错误指出 y。将实现的目标改成 gelu，验证失配在查声明时就被拒绝。

**[L513–544](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L513-L544)**　只改访问会触发 InOut 与 Out 不同。只把覆盖改成 64 报元素数错误。只加 warp 条款报人数不符，等输入输出都改用 warp_lanes 才恢复通过。

**[L545–572](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L545-L572)**　输出片段偷换成零阶布局会失败。两个参数化正例分别验证单参与者与 warp。随后给定 N/2 覆盖，诊断同时给出 32、64 和探测值 N=64。

**[L573–596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L573-L596)**　未声明的 M、具名 N 却传字面量 128 分别被拒。改成通配且实参为 256，固定 256 映射通过。只把实参改成 128 就会按该实参失败，证实这里不用统一探测值。

**[L597–615](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L597-L615)**　将问号放入声明、将除法放入 Tile 形状都被拒绝。相同运算放在 fragmap 第一轴则是标准的整组计数。

</details>

<details>
<summary>按函数名查定义（18 项）</summary>

## 直接查定义

[`is_identifier` L25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L25-L29) · [`Library::verify` L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L51-L89) · [`verify_declaration` L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L92-L185) · [`verify_implementation` L187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L187-L225) · [`verify_parameters` L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L230-L305) · [`eval` L307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L307-L309) · [`verify_fragment` L311](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L311-L396) · [`tests::tile` L402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L402-L404) · [`tests::scalar_fragment` L406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L406-L414) · [`tests::pointer_fragment` L416](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L416-L424) · [`tests::relu` L426](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L426-L445) · [`tests::parametric_relu` L448](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L448-L482) · [`tests::the_relu_library_verifies` L485](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L485-L487) · [`tests::written_arguments_must_be_contiguous` L490](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L490-L503) · [`tests::an_implementation_needs_its_declaration` L506](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L506-L511) · [`tests::access_and_coverage_are_checked` L514](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L514-L543) · [`tests::by_value_is_only_for_read_only_local_scalars` L546](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L546-L551) · [`tests::parametric_libraries_verify_at_a_probe` L554](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L554-L614)

</details>
