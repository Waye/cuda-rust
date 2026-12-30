# cutile-kernels · cuTile 的预填充如何减少分片中间值的宽度？

[逐段目录](../../README.md) · [`cutile-rs/cutile-kernels/tileir/attention_scheduled.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/attention_scheduled.rs) · 选读 143 / 1,654 行 · 6 段 · 全文件 8 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

分片先把归一化结果写成 f16，只把以 2 为底的对数权重保存为 f32。合并可沿输出宽度再切块，代价是局部结果已经经历一次舍入。

[地图 12 · 注意力合并](../../../map/decisions.md#step-12)　·　[L1239–1251](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/attention_scheduled.rs#L1239-L1251)　·　[下一处 · 识别步长误读](../../others/5302-gpu.rs.md)

<details>
<summary>展开关键代码与边界（6 段）</summary>

## 选读依据

**[L1239–1251](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/attention_scheduled.rs#L1239-L1251)**　K、V 共用可见长度和头维，却分别接收头步长。把缓存里预留的空位计入头步长，不能让它们参加注意力。

**[L1314–1329](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/attention_scheduled.rs#L1314-L1329)**　从调度编号恢复逻辑查询块，按逻辑坐标存分片。点积的缩放系数除以 ln 2，让后面的二进制指数与自然指数采用相同尺度。

**[L1361–1385](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/attention_scheduled.rs#L1361-L1385)**　按本块能见到的键块数划分任务，后面的片可没有循环迭代。最大值初始为很大的负有限数，分母与加权和为零。

**[L1415–1439](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/attention_scheduled.rs#L1415-L1439)**　更新最大值后，旧分母和旧累积都须乘以同一个重标度系数。局部权重转成 f16 后参与矩阵乘，浮点误差模型与完整 f64 参考不同。

**[L1442–1456](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/attention_scheduled.rs#L1442-L1456)**　先用下界保护除法，写 f16 局部输出和 `m + log₂(l_safe)`。对空片，极负初值使其相对正常非空片的权重趋零。

**[L1601–1649](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-kernels/tileir/attention_scheduled.rs#L1601-L1649)**　把片维换到待归约的位置。对数减掉同行最大值后取幂再归一化，以 f32 合并局部答案，最后转换到输出格式。不能只存结果而扔掉配套权重。

</details>
