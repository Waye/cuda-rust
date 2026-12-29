# cute-layout · 让编译器从类型参数读到布局

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs) · 175 行 · 7 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs#L1-L37)**　C 把整数带进类型。标记版 Layout 只放 PhantomData，Rust 嵌套元组表达分组。在 [同名运行时结构](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/layout.rs#L614-L626) 里则真有两棵树。编译器可由类型路径区分它们。

**[L38–68](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs#L38-L68)**　RowMajor 和 ColMajor 用行数列数表达常见的二维布局。Swizzle 的参数在这一层按元素单位给出，知道元素类型之后才能转为字节位域。

**[L69–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs#L69-L87)**　ComposedLayout 用 Inner、常量 OFFSET 与 Outer 表示先应用外层，再加偏移，最后应用内层。类型参数顺序和实际求值顺序需要分开记。

**[L88–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs#L88-L112)**　`ReifySmem2D` 把二维形状、步长、偏移、重排的 B、M、S 都暴露成关联常量，宿主描述符和常量求值器也可复用，无需执行设备代码。

**[L113–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs#L113-L141)**　两根形状轴与两个步长的 Layout 原样暴露值。行主序用 (列数,1)，列主序用 (1,行数)。三个简单实现的偏移和重排位宽均为零。

**[L142–154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs#L142-L154)**　组合实现只沿用 Outer 的形状与步长，偏移和三项重排只用当层。注释明确不支持嵌套，不能因为泛型约束能满足就认为嵌套内层一定保留。

**[L155–175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/markers.rs#L155-L175)**　测试用 32×8 布局和一层重排，检查组合标记与 RowMajor 的 size_of 都为零。这验证运行时存储大小，不代表编译验证过程没有成本。
