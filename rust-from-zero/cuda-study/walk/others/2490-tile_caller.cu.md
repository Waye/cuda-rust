# Tile C++ · 同一 CTA 分别验证三个固定导出

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu) · 123 行 · 7 段 · 0 个 Rust 函数或声明

## 按源码顺序

**[L1–29](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L1-L29)**　以 128 为 tile 长度，启用 Tile 和 SIMT 预览，使用 -l 传入库。调用代码只认识声明，不手写 Rust 的底层函数原型。

**[L30–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L30-L42)**　relu、warp_sum 的纯输出要带占位参数，scale_in_place 的第一个输入同时可写。写参数用 inout 标记，按返回值拿走更新后的 tile。

**[L43–56](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L43-L56)**　call_exports 对六个数组构造长度正好一块的视图。ReLU 和缩放都直接读同一 ramp，warp 求和读独立的 0 至 127。三次调用在这里相互独立。

**[L57–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L57-L82)**　CHECK_CUDA 先处理 API 失败。main 形成跨零斜坡、固定 0.5 和 lane 序列。六块缓冲区三入三出，输出预先归零。

**[L83–93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L83-L93)**　启动一个 Tile 块，检查启动错误再同步检查执行错误，然后逐缓冲读回。提示的四个 worker warp 与 128 个输入的对应关系要结合 [映射的含义](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/tilelib/implementation.mlir#L8-L13) 看。

**[L94–112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L94-L112)**　第 w 组和为 32×32w+496，即 496、1520、2544、3568。按每一个位置比较，能发现只在 lane 0 保留组和的实现。比较用 !=，并未把 f32 当 u32。

**[L113–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/tilelib_relu/cpp/tile_caller.cu#L113-L123)**　释放所有指针，只有 mismatches 为零才打印三个 PASS。相同 C++ 调用体还可对 provider 版再跑一次，控制上层算子不变。
