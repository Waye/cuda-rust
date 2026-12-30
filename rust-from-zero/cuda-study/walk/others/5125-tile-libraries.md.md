# cuTile 手册 · 对照宿主配置、调用声明与内存义务

[逐段目录](../README.md) · [`cutile-rs/cutile-book/guide/tile-libraries.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md) · 403 行 · 17 段 · 0 个 Rust 函数或声明

对照外部调用时，先核对输入、原地修改与纯输出分别占哪些位置，再检查形状和同步约定。　[L195–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L195-L219)

<details>
<summary>逐段核对原文（17 段）</summary>

## 按源码顺序

**[L1–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L1-L21)**　开头用 FFT、分解等场景说明设备函数的粒度。接口、提供者和工具版本要配套。单独装工具不等于装齐每家库，示例路径仅用于示意。

**[L22–34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L22-L34)**　开篇称没有指针操作数，与本章 [后面的指针规则](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L220-L266) 矛盾。具体处理按当前位置的编译器和测试判断。只支持秩零的原始地址作为输入，不允许返回指针或把指针本身当作 inout。

**[L35–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L35-L67)**　给出 Oxide 与 cuTile 的接法，指出已有 C++ 验证并不能证明两个 Rust 链已跑通。这里的[额外实测](../tilelib-lab.md)正好补上这个问题。设备内调用与主机发起一个可复用内核是两条不同路径。

**[L68–100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L68-L100)**　Cholesky 对照一个复合参数和两个返回值。`A` 既参与计算又有更新结果，`info` 是纯输出。先在 Tile IR 里反推常量的位置，再读 Rust 的 `const Batch` 和 `T`，不要把字符串参数混进数据值。

**[L101–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L101-L124)**　名字只指定库内声明。默认把字符串常量放在泛型前面，若与接口不符要用 const_args 完整列出。操作数顺次传入，可写值先产生更新结果，多出的结果推断为纯输出并要补零槽。

**[L125–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L125-L154)**　Rust 要求声明与调用都表明 unsafe。对端实现、越界、别名、匹配范围等无法仅靠形状保证。只有封装函数对接受的每个值都履行这些义务，才有依据提供安全入口。

**[L155–181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L155-L181)**　字符串由 JIT 在编译时解析。字面量和可追踪到字面量的绑定有效。控制流中重新赋值可能使值失去静态身份。同名类型的关联常量要结合路径和 trait，不能全局按末尾名字找。

**[L182–194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L182-L194)**　三语言对应表把数据槽、编译时参数和配置位置分开。Python 要供给纯输出初值，Rust 凭返回类型构造它。这里的概括与 Oxide 手册的 C++ 小例子应按实际声明核对，后者显式带第二个参数。

**[L195–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L195-L219)**　推断、下划线参数和令牌都出现在最终调用附近。inout 表达的是库内读写能力，调用者还可以继续用原先的值。调用像一条未知的内存操作，需要和前后访存有序，不能推论所有独立读写都被一条链完全串行化。

**[L220–261](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L220-L261)**　地址例子配套展示写入与读回。`dst` 的访问方式仍为 in，因它接收地址的值。通过这个地址修改所指内存是另一层效果。无返回值的 store_to 同样需要保留依赖。

**[L262–276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L262-L276)**　指针的可变性由 Rust 侧约束，降到 Tile 后难靠同一 ptr 类型恢复。`as_ptr` 得整张视图的起始地址，`subtensor_mut_ptr` 由当前块确定局部起点，后者仅适用静态分块和规定的秩。

**[L277–307](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L277-L307)**　获取地址本身不用访问所指内存。round_trip 把连续性、长度整除和输入覆盖责任交给不安全启动者。块号只用于计算输入偏移，子张量输出地址已经含块号。

**[L308–319](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L308-L319)**　33 个元素以 32 个一块划分，第二块只有 1 个有效元素。对起始地址无条件写 32 个会超出 31 个。能算对地址并不等于区间有效。二维局部矩形也未必连续。

**[L320–345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L320-L345)**　封装可以固定元素和块形状，余下的真实尺寸及步长仍要说明。不能证明尾块完整时，可选择让库返回值并使用带掩码的 store。

**[L346–379](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L346-L379)**　宿主决定默认库与附加库。compile_options 直接替换选项，应该在增量添加之前调用。相对路径、规范化、排序、去重都会影响最终交付的文件集合。没有外部调用则不链接。

**[L380–390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L380-L390)**　提供者可能另开文件或依赖配置。依赖和设置要显式进入 `TileLibrarySpec`，只给 DLL 路径并不能代表其全部输入。设置服务于身份区分。

**[L391–403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-book/guide/tile-libraries.md#L391-L403)**　末尾再收窄常量、地址、工具版本和跨模块查名。特别注意形状元组不能当作此处的常量参数传入，元素类型和表达式支持也要与目标库的限制取交集。

</details>
