# oxide-tilebc · 同一段计算为何有两份函数签名

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tilebc/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs) · 487 行 · 18 段 · 17 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

接口描述调用者看到的逻辑 Tile，实现描述每个线程处理的片段和外部符号。两者由打包工具与实际设备代码连接起来。　[L1–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L1-L26)

**接着读**　[描述](1514-describe.rs.md) → [校验](1519-verify.rs.md) → [编码](1520-writer.rs.md)

<details>
<summary>逐段核对原文（18 段）</summary>

沿 `scale_library` 的一个 inout 参数读下来，先记下调用者期待的值，再记下实现者拿到的存储。第三种东西是实际执行的 LTOIR，入口模块负责的两份描述都没有数值计算的指令体。

## 按源码顺序

**[L1–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L1-L26)**　模块文档画出组装顺序。Tile 调用者用接口字节码，原生符号和片段分工写进实现字节码，外部工具才把二者与机器相关的实现打包。公开预览要求从汇编器支持列表寻找当前编号，单凭最低版本不能断言本机可装载。

**[L27–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L27-L48)**　文档例子为 relu 写两组参数。长 128 的逻辑值在每个参与者那里只需长度 1 的局部片段，输入用标量布局，输出保留按指针写回的布局。最后只核对预览头的四个字节。

**[L49–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L49-L75)**　公开 describe 和 model 的领域类型，保留验证、文本、字节编码及写入的私有分层。`Error` 按导出描述转换、库结构不合法、字节码版本过旧分开，让上层知道应修描述、参数关系还是工具选择。

**[L76–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L76-L104)**　`sections` 是测试里的独立解包器。先比文件魔数，跨过版本字，逐节剥去高位对齐标志和长度。遇零节必须到达尾部，遇对齐间隙要求每个字节为 0xCB。用切片索引和断言，适合内部样本。

**[L105–126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L105-L126)**　`read_varint` 每次吃七位，最高位控制延续。`section` 找第一份给定低七位编号的载荷，找不到就 panic。这些辅助函数没有为损坏输入提供容错。

**[L127–152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L127-L152)**　`strings` 取第一号节。数量之后先对齐到 4，再按小端 u32 偏移切字符串，最后一项由数据区末尾封口。`index` 以这个表反查符号，测试不再绑定固定的字符串编号，小样本还要求编号能装入 u8。

**[L153–176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L153-L176)**　`tile` 与 `scale_library` 固定单一 f32 类型、128 个元素、一个 inout 和每份一个局部元素。这让后面声明与实现之间的差别只来自表达层次。

**[L177–189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L177-L189)**　版本测试把 13.6 的主次号、预览位和保留位一起比较，13.4 必须报 Version。节次序为 2、3、5、1，即函数、调试、类型和字符串。编号不要求按大小排序。

**[L190–229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L190-L229)**　`declaration_entry_layout` 逐字节断言普通私有声明、参数属性、零体长和空常量列表，并沿类型表看见 `(tile) -> (tile)`。一个 inout 同时占输入与逻辑结果。

**[L230–256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L230-L256)**　`implementation_entry_layout` 用外部实现形式位标识另一套格式，先写原生名字及其实现的声明，携带参数属性、空区域与零体长。结果类型变成 `(fragment) -> ()`，写回由参数承担。

**[L257–277](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L257-L277)**　13.5 的片段类型同时记录符号形状、静态形状、元素索引、地址空间、片段内布局与参与者映射。把形状 1 和参与数 128 颠倒，即使总量仍是 128，接收方也会按错误的粒度解释地址。

**[L278–313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L278-L313)**　可选条款测试将同步设为 warp，选择 warp_lanes，并携带 sm_120 与 bf16→i16 映射。标志位 2、6、7、8 产生 0x1C4，变长编码 C4 03。断言还检查属性后的字段顺序，避免只置位而未写值。

**[L314–332](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L314-L332)**　每函数占用调试位置列表中的一项。即使位置未知，列表头、八字节 ID 和属性表仍存在，借此维持索引结构。

**[L333–349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L333-L349)**　文本测试对声明做整串比较，对实现只查关键子串。它给人核对参数语义的入口，不能替代上面逐节的二进制断言。

**[L350–385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L350-L385)**　`parametric_library` 把 N 同时放进 Tile 的长度与 elementwise 映射，片段仍各有一个元素。常量形参和传给接口的实参分开，允许两个符号分别命名和核对。

**[L386–427](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L386-L427)**　参数化声明在零体长后写 `N: index`。类型表中动态哨兵占据静态尺寸位置，另有带标签的表达式元组指向 N。只看那个哨兵会漏掉形状间的联系。

**[L428–471](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L428-L471)**　参数化实现把形参、实参与实参属性三个位都打开。先写两种名字，再写常量及函数类型。比对符号引用和片段映射，检验 N 同时出现在调用关系和数据分配上。

**[L472–487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L472-L487)**　版本解析测试接受空白和补丁号，只取主次号，拒绝 internal 与仅主号，比较大小并以 13.6 显示。它验证解析一个候选的能力，选择哪个组装器版本仍由调用方决定。

</details>

<details>
<summary>按函数名查定义（17 项）</summary>

## 直接查定义

[`tests::sections` L81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L81-L103) · [`tests::read_varint` L105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L105-L117) · [`tests::section` L119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L119-L125) · [`tests::strings` L127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L127-L147) · [`tests::index` L149](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L149-L151) · [`tests::tile` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L153-L155) · [`tests::scale_library` L157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L157-L175) · [`tests::header_carries_the_version_and_the_preview_tag` L178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L178-L188) · [`tests::declaration_entry_layout` L193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L193-L228) · [`tests::implementation_entry_layout` L233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L233-L276) · [`tests::optional_clauses_set_their_flag_bits` L281](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L281-L312) · [`tests::debug_section_holds_one_unknown_location_per_function` L315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L315-L331) · [`tests::text_matches_the_reference_form` L334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L334-L348) · [`tests::parametric_library` L352](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L352-L384) · [`tests::parametric_declaration_entry_and_tile_type` L390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L390-L426) · [`tests::parametric_implementation_entry` L431](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L431-L470) · [`tests::versions_parse_from_the_assembler_listing` L473](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/lib.rs#L473-L486)

</details>

<details>
<summary>同包文件与测试（8 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/oxide-tilebc/README.md](1513-README.md.md)<br>oxide-tilebc · 为什么同一函数要描述两次 | 56 | 6 | 0 |
| [cuda-oxide/crates/oxide-tilebc/src/describe.rs](1514-describe.rs.md)<br>oxide-tilebc · 从同一份 JSON 建两张表 | 350 | 15 | 15 |
| [cuda-oxide/crates/oxide-tilebc/src/encoding.rs](1515-encoding.rs.md)<br>oxide-tilebc · 变长数、定宽表和两套对齐坐标 | 201 | 9 | 17 |
| [cuda-oxide/crates/oxide-tilebc/src/model.rs](1517-model.rs.md)<br>oxide-tilebc · 在同一个对象模型里表示固定与符号形状 | 842 | 25 | 57 |
| [cuda-oxide/crates/oxide-tilebc/src/text.rs](1518-text.rs.md)<br>oxide-tilebc · 把声明与实现打印给人看 | 172 | 8 | 12 |
| [cuda-oxide/crates/oxide-tilebc/src/verify.rs](1519-verify.rs.md)<br>oxide-tilebc · 验证了哪些性质，漏掉哪些性质 | 615 | 21 | 18 |
| [cuda-oxide/crates/oxide-tilebc/src/writer.rs](1520-writer.rs.md)<br>oxide-tilebc · 两份没有函数体的文件如何带走完整调用关系 | 555 | 24 | 22 |
| [cuda-oxide/crates/oxide-tilebc/tests/disasm.rs](1521-disasm.rs.md)<br>oxide-tilebc · 用另一份实现读取生产者输出 | 166 | 5 | 7 |

</details>
