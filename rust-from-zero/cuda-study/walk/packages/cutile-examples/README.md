# cuTile 示例 · 看懂参考实现，也要复核参考值的量纲

[逐段目录](../../README.md) · [`cutile-rs/cutile-examples/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs) · 160 行 · 10 段 · 8 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

先核对参考值的单位。测试直接换算后绕过了包装函数，即使打印值合理，也无法排除包装函数自身的换算错误。　[L143–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L143-L160)

<details>
<summary>逐段核对原文（10 段）</summary>

用这页检查一个常见推断。示例能正确打印一个数，等于公开包装函数算得正确吗？对照末尾的两个调用点，再看[本机实测](../../checks.md)。

## 按源码顺序

**[L1–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L1-L19)**　profiles 和 requirements 无条件导出。Candle 的类型约束、softmax 与 DType 按 reference-cpu 开关引入。设备频率查询和字符串格式化独立于这个开关。

**[L20–25](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L20-L25)**　`to_candle_tensor` 要求类型同时能被 CUDA 主机库和 Candle 理解。按给定形状从切片建 CPU 张量，失败就 unwrap。调试基线把易读性放在复杂错误恢复前面。

**[L26–49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L26-L49)**　`pretty_print_matrix` 从轴 0 取行并转换成一维向量，固定宽度打印。表头也按轴 0 编号。用 2×3 举例会有两个列标签，每行却有三个值。方阵会把表头问题藏住。

**[L50–66](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L50-L66)**　`size_label` 按 10³、10⁶、10⁹ 分段，从千字节起显示一位小数。1024 字节会写成 1.0kb。比较带宽数字时不要把这里的十进制标签当成二进制 KiB。

**[L67–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L67-L90)**　`fmha_ref_exec` 把 Q、K、V 各自的数据和 shape 在 CPU 还原。转置 K 的第 2、3 轴，对应习惯上的 `[B,H,S,D]`。第一个广播矩阵乘得到 query 对 key 的分数。

**[L91–100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L91-L100)**　生成和分数等形的缩放张量，逐元素乘，再沿第 3 轴 softmax，最后乘 V。这个基线容易逐步核对，也会显式产生注意力分数和额外中间量。对不同的 query/key 长度，分数最后两维是 Q 长度与 K 长度。这里没有额外 causal mask。

**[L101–118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L101-L118)**　`blackwell_tensorcore_sol_tflops` 将 MHz 乘 10⁶ 得到每秒周期，再乘并行单元、每周期发射率、单操作 FLOP，最后乘 10⁻¹²。这是一套上限模型，没有访存、占用率、尾块或实际耗时输入。

**[L119–135](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L119-L135)**　`rtx_5090_tensorcore_f16_sol_tflops_at` 固定模型的 170 个 SM、每 SM 四个单元、1/16 发射率和 `2×16×8×16`。用合成的 2000 MHz 可手算得 348.16。这里只复核代码里的公式，不验证这些参数是否符合另一款显卡。

**[L136–142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L136-L142)**　`rtx_5090_tensorcore_f16_sol_tflops` 只读指定设备的频率，没读 SM 数量或机型。[时钟查询](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/api.rs#L500-L509) 返回 kHz，直接传入 MHz 入口会让这条路径的结果放大千倍。快照中按函数名查找，未看到其他 cuTile Rust 源码调用这个包装函数。影响范围应限定在这里。

**[L143–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L143-L160)**　`test_5090` 自己乘了 `1e-3`，绕过上一段的包装函数，只打印 `_at` 返回值。它通过不能排除包装函数回归。更有效的测试是对同一输入断言两条路径近似相等，再用构造的整 GHz 输入单独测公式。

</details>

<details>
<summary>按函数名查定义（8 项）</summary>

## 直接查定义

[`to_candle_tensor` L22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L22-L24) · [`pretty_print_matrix` L28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L28-L48) · [`size_label` L51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L51-L65) · [`fmha_ref_exec` L71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L71-L99) · [`blackwell_tensorcore_sol_tflops` L102](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L102-L117) · [`rtx_5090_tensorcore_f16_sol_tflops_at` L120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L120-L134) · [`rtx_5090_tensorcore_f16_sol_tflops` L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L137-L141) · [`test_peak::test_5090` L149](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/src/lib.rs#L149-L159)

</details>
