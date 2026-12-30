# cuda-device · 为什么把行号混入列号后还能读回原数据？

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-device/src/swizzle.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/swizzle.rs) · 选读 81 / 316 行 · 4 段 · 全文件 15 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

保留作为来源的那组位，两次异或就会抵消。在 32 列的单字矩阵里，低五位是列号，接下来五位是行号。

[地图 10 · 共享内存](../../../map/decisions.md#step-10)　·　[L90–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/swizzle.rs#L90-L114)　·　[下一处 · 对齐读写布局](../../others/2471-main.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L90–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/swizzle.rs#L90-L114)**　使用参数时检查目标位段的末端不能越过源位段的起点。右移 S 后保留 B 位，左移 M 后混入目标。若改变了来源，第二次就可能取到不同的掩码。

**[L119–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/swizzle.rs#L119-L130)**　逆映射复用同一个函数。bank 编号按元素偏移乘元素字节数，除以 bank 宽度再取模。把字偏移误当字节偏移会改变推导。

**[L140–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/swizzle.rs#L140-L157)**　对每个线程的起始 bank 计数并取最大值。这里没有按地址去重，也没有拆分跨多个 bank 的宽操作，预测范围应限定在本例这样的不同地址单字读取。

**[L228–253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/swizzle.rs#L228-L253)**　测试分别覆盖步长 32、16、33 和混入五、三、二位的情况。既检查用到几个 bank，也检查同一处要服务多少个线程。

</details>
