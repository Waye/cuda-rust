# cuda-macros · 让真实的 device 属性检查所有常见包装

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs) · 82 行 · 6 段 · 11 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

直接调用原函数只能验证它仍可用。设备包装是否产生、不同标量如何转换，还要检查宏展开和设备侧构建。　[L67–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L67-L82)

<details>
<summary>逐段核对原文（6 段）</summary>

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L1-L12)**　开启 f16，使用 cuda_device 重新导出的属性。与内部的 token 片段断言相比，这里还能让 Rust 验证真实路径和生成的强转。

**[L13–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L13-L27)**　relu 是按值输入追加结果。scale 原地写回，声明和符号都重命名。warp_sum 则只返回原值，覆盖指定架构列表和 warp 语法，函数名不代表这里真做了求和。

**[L28–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L28-L44)**　window 让可变和只读引用都是四元素，取对应位置相加。warp_scale4 对同样宽的两块逐项乘，256 个元素正好给两组 32 条 lane 每条四项。

**[L45–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L45-L54)**　half_add 测半精度返回，widen 让 u8、i64 输入和 u64 输出混合。wrapping_add 明确了溢出时的行为，统一窗口不要求元素位宽相同。

**[L55–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L55-L66)**　两例都省略长度，后一例额外启用 warp 并改声明名。这只表明形状可延后绑定，能否组装和执行还要经 provider。

**[L67–82](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L67-L82)**　嵌套模块另行引入宏并导出 f64 取负。main 直接调用原有 relu 和 scale，断言普通主机语义仍在。它没有装载库或执行 GPU 包装。

</details>

<details>
<summary>按函数名查定义（11 项）</summary>

## 直接查定义

[`relu` L14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L14-L16) · [`scale` L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L19-L21) · [`warp_sum` L24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L24-L26) · [`window` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L31-L35) · [`warp_scale4` L39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L39-L43) · [`half_add` L46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L46-L48) · [`widen` L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L51-L53) · [`relu_any` L58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L58-L60) · [`warp_sum_parametric` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L63-L65) · [`nested::negate` L71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L71-L73) · [`main` L76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/tests/pass/tile_export_forms.rs#L76-L82)

</details>
