# cuda-device · 怎样分别证明向量宽度与 warp 访问集中程度？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-device/src/access.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/access.rs) · 选读 129 / 609 行 · 5 段 · 全文件 28 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

先估算每线程能搬几个元素，再用一组明确的偏移算行。前者看元素和宽度，后者还需要知道线程排布。

[地图 09 · 访存顺序](../../../map/decisions.md#step-09)　·　[L184–213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/access.rs#L184-L213)　·　[下一处 · 验证向量视图](281-vector.rs.md)

<details>
<summary>展开关键代码与边界（5 段）</summary>

## 选读依据

**[L184–213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/access.rs#L184-L213)**　只考虑 32、64、128 位传输，元素大小必须整除传输字节数，线程数与元素数的乘积也要可表示。计划里的对齐值是待满足的要求。

**[L221–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/access.rs#L221-L235)**　依宽到窄选择能整块覆盖的方案。这里没有基地址参数，用它选出 16 字节方案后仍要验证运行时视图。

**[L290–336](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/access.rs#L290-L336)**　对每个线程求首尾字节对应的闭区间，再逐行与先前线程去重。跨行的单个元素会贡献两行或更多。输入用元素偏移计数，若真实基址有行内偏移，模型也得反映它。

**[L344–359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/access.rs#L344-L359)**　用总请求字节除以 128 向上取整，再做饱和减法。多个线程读同一值时行数甚至可低于这个参照，零浪费不证明每个元素都由不同的线程访问。

**[L523–543](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/access.rs#L523-L543)**　连续的 16 字节向量和步长为 4 的 4 字节标量都触及四行。向量已用满这四行，标量只用掉四分之一。读到行数后还得问搬了多少有效数据。

</details>
