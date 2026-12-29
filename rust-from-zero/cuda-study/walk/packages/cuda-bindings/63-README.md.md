# cuda-bindings 的使用说明怎样映射到实现

[逐段目录](../../README.md) · [`cuda-bindings/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/README.md) · 21 行 · 3 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–6](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/README.md#L1-L6)**　先分流读者。想使用安全包装可从 cuda-core 走读。想追踪 unsafe extern "C" 入口的生成和加载，才需要看这个包。

**[L7–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/README.md#L7-L14)**　先取显式指定的位置，缺省再发现安装。这里列出 Windows 13.3、13.2 默认候选，在安装 13.0 的实验机上要明确提供路径。Linux 枚举还可到 [实际候选表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/build.rs#L223-L242) 查 `/opt/cuda`。

**[L15–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-bindings/README.md#L15-L21)**　顶层 include 与按目标区分的子树是两个搜索空间。手选目标树会关闭其他候选。排查一次编译究竟读到哪份头文件，可开启 CUTILE_SETUP_DIAGNOSTICS。
