# cuTile 工作区 · 宏生成代码也有版本契约

[逐段目录](../README.md) · [`cutile-rs/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml) · 111 行 · 6 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L1-L31)**　resolver 2 管理八个成员，从宏、编译器、纯 Rust IR 到库、示例、基准、内核和 C++ 包装。开头把主机包叫作 Oxide 成员的注释和当前清单有偏差。按 [根成员表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/Cargo.toml#L1-L20) 和下面的 path 边定位这三个包。

**[L32–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L32-L41)**　默认七个成员跳过需要下载并构建 LLVM 的 `cuda-tile-rs`。因此默认构建成功，不能推出 C++ 桥也已验证。显式选择整个工作区又会把它包括进来。

**[L42–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L42-L49)**　包共享 0.6.0、2021 edition 和最低 Rust 1.89。工具链要求要按当前包读取，外层另一个工作区的 edition 不能直接套用。

**[L50–79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L50-L79)**　语法这侧有 syn 的 visit、visit-mut 和 fold、带位置的 token 和打印器。运行侧有异步、动态加载、缓存，另有 Candle、Criterion、trybuild 分别承担参考值、计时和编译诊断。

**[L80–95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L80-L95)**　三个主机包指向仓库兄弟目录且精确要求 0.5.0。内部五个包精确要求 0.6.0。宏生成的符号、注册表和 AST 是隐藏接口。注释给了具体先例，旧 0.3.0 运行时解析到 0.3.1 宏后缺失生成代码引用的新符号。只测同一份源码的最新组合很难发现这种问题。

**[L96–111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml#L96-L111)**　lint 声明了 loom 条件并默认拒绝 Clippy all，再为并排数组循环、大枚举、长参数等设例外。`[0..n]` 对 Tensor 是一维切片的合法坐标，不能套用普通容器误写的判断。
