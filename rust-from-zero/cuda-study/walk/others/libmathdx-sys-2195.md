# libmathdx-sys · 如何在运行期得到另一份可链接 IR

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/mathdx_ffi_test/libmathdx-sys/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/mathdx_ffi_test/libmathdx-sys/src/lib.rs) · 73 行 · 6 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–11](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/mathdx_ffi_test/libmathdx-sys/src/lib.rs#L1-L11)**　文件头说明这是 MathDx 的原始 C 接口。此层把运行期代码生成的结果作为可链接输入，最终设备代码的链接和加载仍有其他步骤。

**[L12–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/mathdx_ffi_test/libmathdx-sys/src/lib.rs#L12-L22)**　构建前要能从 LIBMATHDX_PATH 找到 include 与 lib。原始示例里的配置占位符要按本机安装替换。

**[L23–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/mathdx_ffi_test/libmathdx-sys/src/lib.rs#L23-L38)**　忽略执行的文档样例先建 FFT 描述，选尺寸 32 与正向。配置描述的是要生成哪种算法，尚未提交一个 GPU 任务。

**[L39–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/mathdx_ffi_test/libmathdx-sys/src/lib.rs#L39-L48)**　再建 code 句柄，设置目标和 LTOIR 容器，finalize 把算子描述转成交付物。示例中 900 是原调用的编码值，不据此推断当前机器的目标。

**[L49–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/mathdx_ffi_test/libmathdx-sys/src/lib.rs#L49-L60)**　先询问产物长度，再申请 Vec 交给 C API 写入，最后分别销毁描述和代码句柄。示范省略返回码检查，不能直接移作完整的错误路径。

**[L61–73](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/mathdx_ffi_test/libmathdx-sys/src/lib.rs#L61-L73)**　放宽生成代码的命名、未使用和 clippy 诊断。`include!` 从 OUT_DIR 展开绑定，源码文件看不到外部函数体也没有替调用者管理指针和清理。
