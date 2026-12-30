# cuda-macros · 从一个签名同时推出 C 包装与 Tile 描述

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/src/tile_export.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs) · 688 行 · 27 段 · 16 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同一个导出签名生成设备包装和序列化的 Tile 描述。实现与描述若不一致，找到同名符号也无法保证调用正确。　[L662–688](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L662-L688)

<details>
<summary>逐段核对原文（27 段）</summary>

从 [窗口正例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L30-L43) 倒着看。一个 Rust 引用包含了访问方式、元素类型、每次处理几项这三件事。对外的 C 指针丢掉了其中大部分信息，所以还要生成一份可以被编译后端读出的描述。[共享验证](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L472-L607) 拒绝参数组合错误，[映射生成](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L175-L216) 还会检查普通窗口能否完整切分。

## 按源码顺序

**[L1–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L1-L30)**　模块用 syn 处理语法，quote 发射 Rust，描述结构与符号前缀分别取自独立 crate。这允许命令行和设备编译后端消费同一套规则，无需依赖过程宏接口。

**[L31–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L31-L45)**　`ELEMENT_TYPES` 的报错文字列出 11 个名字，`TileExportArgs` 用五个 Option 留住缺省状态。第 36 行注释称会报缺少形状，实际 [省略会开启参数化](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L433-L451)。

**[L46–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L46-L68)**　`set_once` 对每个键保证只赋值一次，在第二个键处报错。`string_argument` 只接受字符串字面量，拒绝名字或计算表达式。这一步没有进行常量求值。

**[L69–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L69-L104)**　`parse` 逐项读键、等号和值。tile_shape 取整数字面量，name、symbol、sync 复用字符串提取。`tile_shape = N` 与完全不写 shape 走不同分支，前者不能借此声明类型参数。

**[L105–148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L105-L148)**　arch 还要先解析成数组再逐项取字面量，保留每项的 span。未知键分支列出五个合法词。末尾逗号能被消耗，随后 while 看到空输入退出。

**[L149–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L149-L158)**　`tile_export_entry` 先登记构建环境依赖，分别解析属性与完整函数，把错误转成编译器可展示的标记。私有展开函数因此也可在单测里直接接收语法树。

**[L159–172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L159-L172)**　`ParamShape` 保存标量、只读引用、只读窗口、可变引用和可变窗口五种情况。数组长度保留 u32 与 LitInt 两份，前者参与计算，后者要再写回生成代码。

**[L173–204](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L173-L204)**　`elem` 统一取元素，`access` 把两种可变引用映成 InOut，`footprint` 只对窗口取原长度，`by_value` 只有 Scalar 返回真。`&T` 与 T 都只占一项，但传参形式不同。

**[L205–232](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L205-L232)**　`type_text` 清理 token 打印时多出的空格，让诊断贴近用户原写法。`unwrap_type` 循环去掉圆括号和宏分组，既供分类也供之后的裸指针恢复使用。

**[L233–262](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L233-L262)**　`scalar_elem` 拒绝限定自类型、泛型实参与大部分路径，接受裸名或 core/std 的 primitive 路径。末段实际查 [含 12 个名字的表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L104-L147)。本机把 `cuda_device::bf16::Bf16` 起别名 `bf16` 后宏确实接受，描述保留 BF16。语法匹配不等价于解析出某个类型的真实定义。

**[L263–290](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L263-L290)**　`classify_param_type` 先试标量，再拆引用，观察可变性与所指类型。按值数组、切片、嵌套引用与指针都不属于此处有限的 ABI 词表。

**[L291–321](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L291-L321)**　引用数组需元素匹配，长度必须是可解析成 u32 的正整数字面量。`&[T; 1]` 与 `&T` 元数据相近，重建 Rust 调用时仍需区分两种类型。

**[L322–344](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L322-L344)**　`classify_return_type` 把缺省与空元组都记为无显式输出。只允许再返回一个标量。返回两个值要另选原地参数或拆分接口。

**[L345–369](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L345-L369)**　`check_symbol_literal` 查 ASCII 标识符和保留前缀，适用显式声明名与实现名。这些规则覆盖目标语言和内部命名，未在这里穷举 Rust 关键字或检测跨函数重名。

**[L370–403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L370-L403)**　`validation_error` 收到混合窗口时按参数名重新找出错的类型，warp 的两类整除错误尽量标形状，余下多标函数名。共享数据层可以不认识 syn 的 span。

**[L404–432](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L404-L432)**　`expand_tile_export` 首先检查保留名、泛型或 where、async 与可变长参数。宿主编译阶段要挑出一个确定的设备符号。把 N 留给链接提供者，与生成多份 Rust 单态化函数是两条独立机制。

**[L433–466](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L433-L466)**　形状存在时解析成正 i64，否则留下 None。同步只接收 none 和 warp，默认 none。这样后面能区分固定声明与待调用者填入形状的声明。

**[L467–480](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L467-L480)**　先做一轮 N 是 32 倍数的必要检查。若是四元素窗口，N=64 能过这一层，到所有参数已知才会被要求 128 的倍数。[负例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_warp_footprint.rs#L6-L11) 固定了两次检查的分界。

**[L481–505](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L481-L505)**　默认声明用原函数名，默认链接符号基于最终声明名再加 `_impl`。架构列表拒绝纯空白，但非空内容未经设备探测，字符串仍按原样保存。

**[L506–546](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L506-L546)**　逐参数只接收带类型的简单标识符。self、参数属性、解构、ref、子模式和非 ASCII 名字都会影响“一参数一名字”。mut 绑定本身未被排除，它与形参类型中的 `&mut` 含义不同。

**[L547–558](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L547-L558)**　分类结果同时推入 params、types 和 shapes，三张表位置一致，从同一次决策派生出元数据与实际包装的签名。

**[L559–583](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L559-L583)**　若无返回也没有任何可写参数就报错。标量返回追加一个只写指针，名字基于原函数而非声明别名，遇重名逐个补下划线。尾槽的 footprint 固定为 1，会参加统一窗口及可写区间检查。

**[L584–595](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L584-L595)**　先组装带版本的描述，交给共享验证再定位错误。这个顺序解释了 [原地更新再返回](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/compile_fail/tile_export_outputs_split.rs#L6-L11) 为什么可能仅因中间隔着只读参数就失败。

**[L596–623](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L596-L623)**　每个 ABI 参数获得独立的内部名字。标量原样传递，引用降成 const 或 mut 裸指针，再在调用原函数时恢复引用。有效性、对齐和可变引用的独占性必须由 ABI 调用方满足。

**[L624–647](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L624-L647)**　两类窗口都只传指向第一个元素的指针。包装内强转为定长数组指针再重新借用，长度来自之前保留的 LitInt，没有动态长度字段。错误的片段分配会直接破坏这里的前提。

**[L648–661](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L648-L661)**　返回标量时生成尾指针，先调用再写回。无独立返回就直接调用，让 InOut 通过已有指针产生结果。这使设备实现统一返回 void。

**[L662–688](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L662-L688)**　用实现符号生成设备包装名与 [专用元数据名](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/reserved-oxide-symbols/src/lib.rs#L181-L195)，把 JSON 预先序列化为字面量。宏展开结果同时保留原函数、带 device 属性的 unsafe extern C 函数和返回静态字符串的无改名函数。最后一项供 MIR 读取，无需在 GPU 上跑 JSON 编码。

</details>

<details>
<summary>按函数名查定义（16 项）</summary>

## 直接查定义

[`set_once` L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L46-L55) · [`string_argument` L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L57-L67) · [`Parse for TileExportArgs::parse` L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L70-L146) · [`tile_export_entry` L149](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L149-L157) · [`ParamShape::elem` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L174-L182) · [`ParamShape::access` L184](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L184-L189) · [`ParamShape::footprint` L191](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L191-L198) · [`ParamShape::by_value` L200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L200-L202) · [`type_text` L207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L207-L219) · [`unwrap_type` L223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L223-L231) · [`scalar_elem` L238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L238-L261) · [`classify_param_type` L263](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L263-L320) · [`classify_return_type` L322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L322-L343) · [`check_symbol_literal` L347](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L347-L368) · [`validation_error` L373](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L373-L402) · [`expand_tile_export` L406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L406-L688)

</details>
