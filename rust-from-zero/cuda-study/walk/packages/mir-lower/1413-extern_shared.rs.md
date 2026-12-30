# mir-lower · 为什么动态共享内存是零长外部数组

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs) · 213 行 · 9 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

动态共享内存大小由启动时决定。IR 用共享地址空间中的外部零长数组表示基址，实际访问再加字节偏移。　[L28–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L28-L51)

<details>
<summary>逐段核对原文（9 段）</summary>

## 按源码顺序

**[L1–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L1-L27)**　引入动态对齐表和共享声明表。前者回答最终要求多强，后者回答符号是否已创建。转换接口还需要重写器与模块级插入能力。

**[L28–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L28-L51)**　LLVM 的共享地址空间是 3。动态池的实际字节数由本次启动决定，所以声明使用外部零长字节数组。每个拥有访问的函数有自己的符号名。多个符号不能直接当作运行时多个独立池。

**[L52–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L52-L77)**　`convert_extern_shared_dc` 首先提取字节偏移与对齐请求。从父块追到已经转换的 llvm.func，用函数符号查表，遇到孤立操作或错误父节点就返回诊断。

**[L78–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L78-L91)**　取得或新建全局符号，再用地址空间 3 的 AddressOfOp 取得基址。此处仍在构造 IR，没有执行一次设备分配。

**[L92–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L92-L124)**　非零偏移转成 64 位常量，按 i8 单位创建 GEP。刻意不对这里生成的偏移承诺 inbounds，零长声明本身不足以证明动态对象内的偏移。其他地方产生的 GEP 仍需分别判断。零偏移直接以取址替换。

**[L125–152](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L125-L152)**　`get_or_create_extern_shared_global` 虽然接收本地请求，但形参带下划线且实际依赖预分析表。漏掉表项就报内部错误，防止按第一个遇见的访问偷定对齐。

**[L153–174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L153-L174)**　构造 DynamicExtern、i8、零长度、最大对齐的完整声明。动态池没有对应的源静态对象。用内部函数键查同一符号，声明或名字不一致都拒绝。

**[L175–189](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L175-L189)**　第一次访问时才创建 LLVM 全局，填充共享地址空间和 ExternalLinkage。注意这里读取的符号已经可以包含 [跨包区分字段](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L52-L75)。

**[L190–213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/extern_shared.rs#L190-L213)**　从当前操作重新找到模块的首块，在最前面插入声明并更新映射。后续同键复用，返回同一个标识符给局部改写。

</details>
