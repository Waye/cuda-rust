# cute-layout · 校验切块前后的地址守恒

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs) · 116 行 · 6 段 · 4 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs#L1-L40)**　zipped_divide_is_definitional 用 8×6 的行主序矩阵切成 4×3 的块。四重循环把块内位置与块号重组成旧坐标，逐一比较 48 个偏移。

**[L41–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs#L41-L51)**　logical_product_repeats_the_block 让四格小块重复六次，排序比较 24 个位置。这里只要求恰好覆盖，允许遍历次序不同。

**[L52–67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs#L52-L67)**　sm100_smem_layout_and_crd2idx_match_tile_to_shape 先锁定 128×128 的 K 与 MN 两种主序的层级表示，预防把硬件描述符需要的内外两层合并掉。

**[L68–89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs#L68-L89)**　再逐点核对 64×64 和 128×32 两种模式下静态函数与动态组合布局。此处是主机地址语义测试，没有运行 SM100 设备指令。

**[L90–103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs#L90-L103)**　单轴的 3:2 需要带两个分量的补集来重复。blocked 和 raked 要保留同一个完整的重复轴，同时改变先走哪个分量。

**[L104–116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/tests/tiling.rs#L104-L116)**　分别按先走 3 个块内点和先走 4 个重复点解码 k，逐个核对原图加补图。最后检查 blocked 的全区间覆盖。
