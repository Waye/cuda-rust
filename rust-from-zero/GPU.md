# 从 CPU 练习到第一次真实启动

[第 5 周 · 跟一次向量加法](roadmap/README.md#week-05) · [第 10 周 · 对比分块](roadmap/README.md#week-10) · [实验讲义](cuda-study/lab/README.md)

## 从一个下标开始看框架

先读 [cuda-oxide 的 vecadd](upstream/cuda-oxide/crates/rustc-codegen-cuda/examples/vecadd/src/main.rs)。CPU 上负责准备、发出工作和读回结果的代码叫 host。GPU 上执行的代码叫 device。交给 GPU 并行执行的函数叫 kernel。一次调用可以让很多线程执行同一段代码，每个线程得到自己的下标。

| 在示例里搜索 | 要看懂的动作 | 对应练习 |
| --- | --- | --- |
| `CudaContext::new(0)` | 选择设备 0，取得默认 stream，一条按顺序提交工作的队列 | 08 |
| `DeviceBuffer::from_host` | 从 CPU 准备两个设备输入，另外为输出分配空间 | 02、03 |
| `#[cuda_module]` 和 `#[kernel]` | 标记模块和入口。编译工具处理 GPU 代码并生成 PTX 中间表示 | 06 |
| `thread::index_1d()` | 取得当前线程负责的全局下标 | 06 |
| `c.get_mut(idx)` | 只有取到输出位置才写入，`DisjointSlice` 将写入与线程索引关联 | 03、06 |
| `LaunchConfig::for_num_elems` | 主机为 1024 个元素配置启动。调用处用 `unsafe`，调用者仍要保证形状、资源和缓冲区有效 | 04、06 |
| `to_host_vec` | 把输出读回 CPU，逐元素检查误差 | 02、08 |

练习追踪第 4 个元素。它的下标是 3，两个输入是 3 和 6，写入 9。再问自己，如果把输入 `b` 缩短，检查输出 `c` 的长度能保证 `b` 也足够长吗？这正是第 4 天长度检查的用途。

## 用 Tile 再读一次

打开 [saxpy 主机代码](upstream/cutile-rs/cutile-examples/examples/saxpy.rs) 和 [pointwise.rs](upstream/cutile-rs/cutile-kernels/cutile/pointwise.rs)，在后者搜索 `pub fn saxpy`。SAXPY 计算 `y = a × x + y`。

1. 输入是 0 到 31。`x` 和 `y` 最初相同，都变成 4 行 8 列。`partition([1, 8])` 把输出按一行一块划分。
2. `a.broadcast(y.shape())` 让标量 2 参与整块计算。`x.load_like(y)` 与 `y.load()` 取出相应数据块，最后写回。
3. 第 2 行第 3 列按零起始计算，下标为 19。预测这一格输出是 57。`sync_on` 体现了结果与指定 stream 的同步关系。

SIMT 例子让你指定一个线程怎样算一个位置。Tile 例子让你描述一块数据怎样变换。两例输入和公式不同，恰好都得到 `3 × i`。试把纸面上的 `a` 改成 3，看哪一个例子的输出会变。CPU 练习可验证下标、形状和数值，无法测出实际并发、设备访存或吞吐量。

## Windows 笔记本实机实验

准备好 NVIDIA 笔记本后再做。先在 PowerShell 只检查版本。`nvidia-smi` 显示的驱动能力和 `nvcc` 报告的实际 Toolkit 版本是两个指标。

```powershell
nvidia-smi
nvcc --version
rustup show
```

按[官方 Windows 指南](https://nvidia.github.io/cuda-rust/cuda-oxide/getting-started/windows.html)核对环境。这个快照的 cuda-oxide 使用 Rust 1.99.1，要求 CUDA Toolkit 13.0+、匹配的驱动（CUDA 13.x 为 R580+）、Visual Studio 2022 或更新版本的 x64 MSVC、Windows SDK、Clang 工具和 vcpkg 的 libffi。若还在用 CUDA 12.x，先保留现有项目环境，为这个实验另配相容版本。下面的命令仅用于真实 GPU 实验，不会随课程自动运行。

在完整仓库根目录打开 x64 Developer PowerShell。确认 `CUDA_PATH`、`CUDA_TOOLKIT_PATH`、`LIBCLANG_PATH`、`VCPKG_ROOT` 和 PATH 指向实际安装位置。离线学习包只有选读文件，需先按首页方法克隆完整仓库。

```powershell
rustup toolchain install 1.99.1
rustup component add rust-src rustc-dev rust-analyzer rustfmt clippy llvm-tools --toolchain 1.99.1
& "$env:VCPKG_ROOT\vcpkg.exe" install libffi:x64-windows
cd cuda-oxide
cargo install --locked --path crates/cargo-oxide
cargo oxide setup
cargo oxide doctor
cargo oxide run vecadd
```

如果 `doctor` 报缺失项，先处理第一条错误。验收时记录提交号、GPU、驱动、Toolkit 和实际输出。预期前五项是 `0, 3, 6, 9, 12`，程序应验证全部 1024 项。随后在自己的副本把 `N` 改为 1025 再跑，确认尾部结果。只完成构建时应记作“构建通过”，还需记录实机输出才能确认计算正确。

三个工作区分开看。仓库根目录是主机侧库，`cuda-oxide` 是 SIMT，`cutile-rs` 是 Tile。各自的工具链和测试入口独立。上面只验证 SIMT。Tile 环境请另按 [官方文档入口](https://nvidia.github.io/cuda-rust/) 对应的安装条件准备。
