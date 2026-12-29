# 四位布局测试 · 为什么只测往返不够

[逐段目录](../README.md) · [`rust-from-zero/module/tests/layout.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/tests/layout.rs) · 43 行 · 5 段 · 5 个 Rust 函数或声明

## 按源码顺序

**[L1–10](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/tests/layout.rs#L1-L10)**　`all_pairs_have_the_expected_order` 枚举所有 256 个字节，分别固定低高位含义再验证打包及解码。若两端恰好同时颠倒位序，单纯往返依旧能通过，外部固定字节能查出这种错误。

**[L11–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/tests/layout.rs#L11-L18)**　`cross_row_padding_must_be_zero` 让第二行的高半字节非法并要求错误精确指向行 1，再核对规范打包的两个独立字节。

**[L19–26](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/tests/layout.rs#L19-L26)**　`invalid_inputs` 分别检查值 16、长短不符、逻辑大小乘法溢出时打包和解包返回的错误种类。

**[L27–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/tests/layout.rs#L27-L32)**　`extremes` 让最大列数向上取整，物理大小溢出返回 None，最大行数零列仍得到空结果。能处理空形状要在真正分块前早退。

**[L33–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/tests/layout.rs#L33-L43)**　`roundtrip_many_shapes` 遍历 9 × 66 组形状，检查逐行向上取整后的长度以及输入还原，包含零维、奇数和偶数列。
