# cuda_module_contract · 将说明中的承诺与产物对照

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/README.md`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/README.md) · 93 行 · 6 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/README.md#L1-L15)**　自述聚焦标量、读切片、设备指针和受限写视图的混合传参。普通 Rust 结构布局另设实验，不能从一个 repr(C) 描述符推断所有共享类型都要用相同布局。

**[L16–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/README.md#L16-L37)**　1D 配置把 Y、Z 固定为 1。PreparedLaunch 绑定具体的 mixed_abi。装载路径还需确认嵌入包与生成接口同源，携带 grid_constant 等参数的其他入口依旧有自己的 unsafe 责任。

**[L38–45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/README.md#L38-L45)**　主体要求 16 字节，契约提高到 128。图中的短符号名对应无额外命名空间的形式。本机 PTX 在中间多出 crate 标识，[精确字符串检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L534-L546) 因而失败。

**[L46–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/README.md#L46-L58)**　两个入口通过普通函数间接到达同一个实际访问者，该处只有一份外部声明，所以要满足两个入口中更强的 256 字节对齐。

**[L59–86](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/README.md#L59-L86)**　泛型闭包和显式实例化分别要求 64 和 32 对齐。这两段仍写 maxntid，当前 [检查器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L570-L602) 与本机产物都使用 reqntid。上限和精确三轴几何差别很大。

**[L87–93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/README.md#L87-L93)**　最后分别给出真实运行和只验证 PTX 的入口。两条路径可独立成败，本轮实测就是例子。
