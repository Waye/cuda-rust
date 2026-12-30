# oxide-tile-provider · 将调用点专用的名字接到共享实现上

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider/src/codegen.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs) · 188 行 · 9 段 · 7 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

同一实现可以满足多个按常量特化的调用名，前提是窗口函数体与整块长度独立。布局承担了分配窗口的工作。　[L1–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L1-L26)

<details>
<summary>逐段核对原文（9 段）</summary>

## 按源码顺序

**[L1–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L1-L26)**　汇编器按实际常量请求符号，编译器可能还按执行环境消歧。此处依赖一个重要假设，同一导出的每个窗口函数体与整块的长度无关。窗口职责由布局决定，机器端只需转发到同一主体。

**[L27–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L27-L41)**　`Wrapper` 自己持有请求名，仅借用原导出说明。生成字符串的过程不需要保留对方传入的 C 指针。

**[L42–55](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L42-L55)**　`with_wrappers` 开头复制原 IR，补足末尾换行。遇原主体同名或本次已添加的名字就跳过。已定义列表只指向本次请求名，线性查重，没有把任意原 IR 解析成符号表。

**[L56–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L56-L77)**　用 [abi_params](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L619-L642) 生成带编号的 LLVM 参数。生成的函数返回 void，标为 convergent，原顺序 tail call 到原主体。这里用同一串文本生成形参和转发操作数，所以尾槽也得到转发。tail 标记不承诺最终机器码一定含独立跳转。

**[L78–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L78-L94)**　`ToolkitSource` 记录主机工具目录或环境查找两条分支，Display 使日志能解释版本选择，后者不直接携带真实路径。

**[L95–104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L95-L104)**　`host_toolkit_root` 从当前进程的可执行文件向上取两层，检查 `nvvm/lib64/libnvvm.so`。该检查使用 Linux 文件名，本机 Windows 的 DLL 路径不会满足。要避免据此认定一定在使用宿主同版本的库。

**[L105–133](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L105-L133)**　`compiler` 得到显式主机根时只尝试该根，失败直接返回带路径的消息。没有根才走通用 discover。`compile` 把目标字符串解析为 CudaArch，连同 FMA 开关交给 finalizer，得到可供链接的 LTOIR。

**[L134–182](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L134-L182)**　包装测试重复请求 N256，又请求主体和带额外上下文后缀的 warp 函数。只生成一份 N256，不为主体再定义同名函数，检查真实 float 与 ptr 尾参数以及 convergent、tail 字样。

**[L183–188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/codegen.rs#L183-L188)**　第二个测试期望测试二进制不在带 libNVVM 的工具包 bin 下。它针对运行目录假设，未验证真实安装中的优先级。

</details>
