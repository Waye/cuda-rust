# cutile-kernels · 同一个专家里的词元必须按原顺序排列吗？

[逐段目录](../../README.md) · [`cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs) · 选读 258 / 1,332 行 · 9 段 · 全文件 6 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

两两比较按输入次序定名次，原子计数只要求名次互异。两者都要把每条路由指向自己的有效行，合并阶段才能按原槽位找回输出。

[地图 18 · 专家分组](../../../map/decisions.md#step-18)　·　[L120–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L120-L153)　·　[下一处 · 拆开编号和地址](../../others/4729-moe_192e.rs.md)

<details>
<summary>展开关键代码与边界（9 段）</summary>

## 选读依据

**[L120–153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L120-L153)**　一次比较统计同专家总数，再增加前序条件求当前名次。只有每个专家的首条路由参与补齐总数，防止同一个专家被多次计入。

**[L182–194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L182-L194)**　累加编号更小的专家各自补齐后的长度，再加当前名次。只用真实条数作前缀会让下一专家落到上一组尾部。

**[L234–242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L234-L242)**　名次的低位全为零时负责写组头，尾组有效行数取组宽和剩余数量的最小值。组号来自补齐后的全局位置。

**[L353–395](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L353-L395)**　直方图先清零，再用块内原子加返回的旧值作为名次。显式令牌串起清零、累加和读回，不能把原子完成的先后假定成词元顺序。

**[L399–425](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L399-L425)**　先向上取整再做前缀和，减掉本专家补齐后的长度得到起点。结果受专家编号约束，和各条路由抢到名次的顺序无关。

**[L474–512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L474-L512)**　路由从起点与名次重建行号，再由各组首行计算有效数。只要每个有效槽恰好被一条合法路由占用，组内名次可以变化。

**[L694–739](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L694-L739)**　第一层按网格第二维跨组轮转，每次检查实际组数。用组内有效行掩码筛选词元索引，避免把没写入的填充位置当作真实输入。

**[L1156–1180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L1156-L1180)**　第二层同样遍历实际组，按专家选权重，矩阵累加器仍有完整组宽。空行不能自动转成其他专家的有效计算。

**[L1304–1325](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/nvfp4_moe.rs#L1304-L1325)**　合并时用词元和原始槽位查位置，按组宽拆出组号、行号。读回该行后乘原来的路由权重，以单精度累加再写回 BF16。

</details>
