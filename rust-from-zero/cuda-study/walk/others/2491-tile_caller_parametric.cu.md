# Tile C++ · 同一个名字为什么得到两个符号

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu) · 141 行 · 6 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L1-L41)**　一个函数模板的 N 直接约束输入和返回的形状。两个声明只有 relu_any 与 warp_sum_any。后者依赖整组 32 个 lane 共同调用。

**[L42–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L42-L58)**　view 以编译期 N 把每个数组划成一块。call_exports 在同一内核选择 128、256、64 三种长度。provider 为两个 relu_any 产生不同实现名，不能只按函数名缓存。

**[L59–72](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L59-L72)**　CHECK_CUDA 在 API 失败时返回，fill_ramp 以各自数组长度为分母构造范围。两个斜坡覆盖相同值域，采样位置不同。

**[L73–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L73-L94)**　六个分配各自按对应数组的 sizeof 取字节数，输入分别复制，输出单独清零。若用 128 作为公共缓冲长度，256 的那个调用会越界。

**[L95–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L95-L128)**　同步和复制后，两种 ReLU 分开逐项验证。64 项的 warp 结果对应两组 496 和 1520。合起来是 448 个元素。

**[L129–141](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller_parametric.cu#L129-L141)**　释放六个指针。3/3 计的是三处调用，只涉及两种参数化声明。取 OXIDE_TILE_PROVIDER_LOG 还能核查同一批实例的三个名字。
