# cute-layout · 能保证多宽的静态访问

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/cute-layout/src/algebra/alignment.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/alignment.rs) · 79 行 · 3 段 · 2 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/alignment.rs#L1-L37)**　一个连续 8 项的段，每次转到下一段只平移 4 项。所有起点都能支持的是 4 这一公因数，真实指针能否达到还要另查。注意段之间仍可能互相覆盖。

**[L38–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/alignment.rs#L38-L59)**　max_alignment 遇非正形状报错，遇负步长保守返回 1。随后 coalesce、right_inverse、logical_divide 把连续访问部分从其余模式里提取出来，结果必须有两层顶级模式。

**[L60–79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/cute-layout/src/algebra/alignment.rs#L60-L79)**　用连续部分的长度与其他所有步长求最大公因数，至少为一。gcd_nonnegative 在绝对值上做辗转相除。若步长以元素记录，结果仍需按元素解释。
