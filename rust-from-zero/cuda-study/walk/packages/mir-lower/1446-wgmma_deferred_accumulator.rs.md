# mir-lower · 哪些等待位置能证明 A 槽可再次使用？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs) · 选读 193 / 2,570 行 · 4 段 · 全文件 57 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

先按提交分组核对等待位置，再验证每组实际用了哪个存储槽。这两步都通过，才用一条融合操作替换原序列。

[地图 07 · 异步累加器](../../../map/optimization.md#step-07)　·　[L1849–1904](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L1849-L1904)　·　[下一处 · 验值接口](../dialect-nvvm/1022-wgmma.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L1849–1904](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L1849-L1904)**　每组必须是一次 MMA 紧接一次提交。所有部分等待要有同一个静态深度。零深度等待终结这段异步工作。

**[L1905–1947](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L1905-L1947)**　允许最后的部分等待后立即排空，缺少排空就拒绝。检查部分等待的位置列表是否恰为从 N+1 到最后一次提交的所有序号。

**[L1949–1980](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L1949-L1980)**　前 N+1 份累加器各自必须有规范形状和不同的存储身份。后续按组号取模验证轮转，保留最早的有类型操作数以供重写使用。

**[L2170–2231](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/wgmma_deferred_accumulator.rs#L2170-L2231)**　在原最终等待处插入整段所需的初值读取、融合操作和分槽写回，再抹去旧操作。写回排在融合操作之后，真正的等待已移入融合操作内部。

</details>
