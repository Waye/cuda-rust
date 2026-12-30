# examples · 怎样先分配空间，又不把预留行数当成实际工作？

[逐段目录](../README.md) · [`cutile-rs/cutile-examples/examples/nvfp4_moe.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs) · 选读 177 / 998 行 · 7 段 · 全文件 29 个 Rust 函数或声明

[对应源码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs) · [决策实验](../../map/decisions.md)

令 R 为路由数，E 为专家数，T 为组宽。先让 F 个专家各拿一行，F 取 E 和 R 的较小者。再多开一组至少多花 T 行，所以上限是 `F + floor((R − F) / T)`。

[地图 18 · 专家分组](../../map/decisions.md#step-18)　·　[L55–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L55-L84)　·　[下一处 · 跟踪路由去向](../packages/cutile-kernels/5321-nvfp4_moe.rs.md)

<details>
<summary>展开关键代码与边界（7 段）</summary>

## 选读依据

**[L55–84](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L55-L84)**　大配置有 192 个专家，最多 256 个词元，每个选 4 个专家。给定活跃数 f 时，额外组数至多是 `floor((R − f) / T)`。把 f 增加一不会降低总上界，故可用 F 预留。

**[L151–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L151-L171)**　专家编号与权重都按 4 轮换。分析式依次算升维、ReLU 平方、降维与加权和。可用来核对两层的数值路径，却没有覆盖长尾路由。

**[L219–235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L219-L235)**　选择特定调优配置时，再用硬件 SM 数和输出方向的分块数限制工作组数。两个矩阵输出宽度不同，工作组上限可以不同。

**[L438–450](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L438-L450)**　组表按最大组数分配，反向查询表按词元与槽位分配。直方图额外需要 E 个计数和 E+1 个偏移，最后一项保存补齐后的总行数。

**[L526–569](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L526-L569)**　路由数至多 16 时做两两比较，更多时用直方图。传入组宽和它的尾零数，移位除法依赖二次幂组宽。直方图的编译期维度还要覆盖最大路由数和专家数。

**[L769–797](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L769-L797)**　在同一条流预热后，用开始和结束事件包住连续重放，除以重放次数。得到整段图的平均设备时间，不能单独归因给路由或矩阵乘。

**[L831–853](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/examples/nvfp4_moe.rs#L831-L853)**　直接启动和图重放之后各校验一次。仅检查模式会越过计时阶段，适合在调整分组前先排除输出错误。

</details>
