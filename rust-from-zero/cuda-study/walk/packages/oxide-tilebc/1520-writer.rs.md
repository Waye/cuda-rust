# oxide-tilebc · 两份没有函数体的文件如何带走完整调用关系

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tilebc/src/writer.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs) · 555 行 · 24 段 · 22 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

接口与实现的字节码保存类型、表达式和符号间的关系。需要真正函数体时，工具还要链接对应设备代码。　[L1–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L1-L42)

<details>
<summary>逐段核对原文（24 段）</summary>

先跟踪 `peer4`。声明要两块 256 项的 Tile，结果只有写入的第一块。实现的输入则是两个四项窗口，没有函数返回值。函数表引用类型编号，片段类型再说明每项从哪里来。机器级的四次 shuffle 另在 LTOIR。

## 按源码顺序

**[L1–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L1-L42)**　先阅读格式总表。文件头后按函数、调试、类型、字符串写入，末尾单字节零。表达式按带标签的树保存，动态维度还在定宽数组里有一个占位，便于复用静态形状格式。

**[L43–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L43-L74)**　类型标签与属性标签分属不同语法位置。0xD2 在类型表表示 Fragment，在表达式中表示 Var。`DYNAMIC` 是 i64 最小值，`ACCESS_ATTR` 对应参数访问字典里的键。

**[L75–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L75-L86)**　顶层私有标志与实现的形式位组合。实现内部另有一层位图，描述常量槽、实参、访问属性、架构、前端 ABI 和同步。两个字节层次不能混读。

**[L87–110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L87-L110)**　`Type` 以实际结构做哈希键，函数还含输入与输出序列。`Tables` 同时保留 Vec 和 HashMap。前者决定按首次注册顺序发出的编号，后者用来查重，避免依赖哈希遍历顺序。

**[L111–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L111-L131)**　`new` 为当前版本建空表。`string` 复用已存在的索引，否则用 Vec 的长度分配下一个编号，索引和字符串表分别持有文本。

**[L132–172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L132-L172)**　`ty` 先查是否已存在。Tile 先登记标量与维度依赖，Fragment 先登记标量以及两张布局的形状、步幅引用的类型。函数递归注册输入及结果，最后才登记父类型，确保子项可先被解释。

**[L173–200](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L173-L200)**　`expr_types` 在树中寻找 Builtin 需要的 Index 类型，Var 自身只引用字符串。`const_param_type` 对具名槽注册 Index，对问号注册单独的 Wildcard，写成 none 标签。

**[L201–238](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L201-L238)**　`write_expr` 用前缀顺序。常量是标签和 zigzag 数，变量是标签和字符串编号，内建量再加 index 类型，负号后跟一个子树，五种二元运算依次递归写左右子树。这个表示保留结合顺序。

**[L239–254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L239-L254)**　`write_tuple` 先写个数，再逐项递归编码。`write_layout` 加布局标签，形状和步幅各自是一份内联元组。零阶标量会有两个空元组。

**[L255–276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L255-L276)**　`write_access_dictionary` 产生仅一项的字典。`write_arg_attrs` 在声明的定长位置加数组标签，在实现自己带标识的可选内容里只写内联长度和各字典。

**[L277–291](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L277-L291)**　`write_const_params` 同样支持带外层标签与内联两种形式。每个常量形参保存专用标签、名字编号和类型编号。不能把参数列表误读成转发实参表达式。

**[L292–320](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L292-L320)**　`write_type` 对标量、Index、Wildcard 只发标签。Tile 先写元素类型，再写定宽数组，遇符号维度填动态标记。只为非字面量按顺序追加一个带标签的表达式元组。

**[L321–331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L321-L331)**　函数类型分别写输入个数及编号、结果个数及编号。输出数为零是有意义的编码，与参数本身有没有可写槽相互独立。

**[L332–361](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L332-L361)**　Fragment 的符号形状字段按字节码版本分叉。13.5 对静态窗口也写一份逐维表达式，13.6 起此处写空元组。两条路随后都写具体形状、标量、内存空间、两张布局与固定对齐 1。本机验证消费端为 13.5。

**[L362–381](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L362-L381)**　`declaration_signature` 用 Tile 构造输入与筛出的结果，`implementation_signature` 使用 Fragment 输入和空结果。把两个转换单列成函数，避免函数表和实现载荷生成两份不一致的签名。

**[L382–394](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L382-L394)**　`write_declaration` 写名字、类型、私有标志和调试编号，随后是参数属性、零体长、常量形参数组。静态声明也保留最后的空数组字段。

**[L395–420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L395-L420)**　`write_implementation` 的开头把私有与外部实现位合并。内部位图以必要的参数属性起步，按实际存在的条款增加位。不能把某条款存在与其数值非零混为一谈。

**[L421–432](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L421-L432)**　位图后先写实现名及目标名，再根据位图写常量槽和转发值。之后重复引用之前的实现签名编号，跟上内联权限数组，接收者可以读出每个指针的读写关系。

**[L433–456](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L433-L456)**　架构列表按带标签字符串发出。frontend ABI 每项有键编号和带标签值。同步使用枚举数字，结尾的 1、0、0 依次表示一个区域、零块、零体长。

**[L457–477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L457-L477)**　`debug_section` 给每个函数分配一个未知位置。先列起始下标，再对齐到 8 为每项发出零 ID，最后写一份公共未知属性。调试信息未知仍需满足结构和引用数量。

**[L478–493](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L478-L493)**　`type_section` 先为类型数留偏移表，克隆有序类型列表以便写入时仍能访问索引。偏移以数据段开头为零。末尾 debug_assert 检查登记依赖是否完整，发布构建不依赖此断言替代正确性。

**[L494–505](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L494-L505)**　`string_section` 同样回填相对偏移，正文直接拼 UTF-8。running 的单位是字节，使用 u32，没有为超大表提供额外宽度。这一节放到最后，前面序列化类型时仍能登记新字符串。

**[L506–531](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L506-L531)**　`write_module` 拒绝低于 13.5 的版本，调用闭包输出全部函数并在节内补到 8。写头后按 8、8、4、4 的全局边界写四节，直接推入零。这里不检查上限，消费端能否接受具体预览版本另由工具链决定。

**[L532–555](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L532-L555)**　`interface_bytecode` 与 `implementation_bytecode` 分别遍历两个集合，以 index+1 给调试引用编号，每次生成独立表。入口没有隐含调用 verify。经 `describe::library` 的普通路径已经验证，自建或改写 Library 的调用者仍需自行检查。

</details>

<details>
<summary>按函数名查定义（22 项）</summary>

## 直接查定义

[`Tables::new` L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L112-L120) · [`Tables::string` L122](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L122-L130) · [`Tables::ty` L133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L133-L171) · [`Tables::expr_types` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L174-L190) · [`Tables::const_param_type` L193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L193-L198) · [`write_expr` L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L202-L237) · [`write_tuple` L241](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L241-L246) · [`write_layout` L249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L249-L253) · [`write_access_dictionary` L256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L256-L262) · [`write_arg_attrs` L267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L267-L275) · [`write_const_params` L280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L280-L290) · [`write_type` L293](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L293-L360) · [`declaration_signature` L362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L362-L370) · [`implementation_signature` L372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L372-L380) · [`write_declaration` L384](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L384-L393) · [`write_implementation` L399](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L399-L455) · [`debug_section` L459](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L459-L476) · [`type_section` L478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L478-L492) · [`string_section` L494](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L494-L504) · [`write_module` L506](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L506-L530) · [`Library::interface_bytecode` L538](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L538-L544) · [`Library::implementation_bytecode` L548](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L548-L554)

</details>
