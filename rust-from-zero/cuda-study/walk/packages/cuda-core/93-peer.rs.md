# cuda-core · 一个方向上的 P2P 访问

[逐段目录](../../README.md) · [`cuda-core/src/peer.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs) · 75 行 · 4 段 · 3 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

从设备 A 开启对 B 的访问只改变 A 这一侧。若 B 也要读 A，还需反向检查并启用。　[L40–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs#L40-L60)

<details>
<summary>逐段核对原文（4 段）</summary>

P2P 不是设备属性，而是两个设备（更准确地说，两个上下文）之间、带方向的访问许可。这个文件把「能不能」「打开一个方向」「关掉这个方向」分成三个无状态的驱动调用，并把「已经打开/本来就没开」当作幂等成功。

## 按源码顺序

**[L1–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs#L1-L19)**　模块文档说明：一次启用后，源设备上的 kernel 可以直接读写对端设备分配的内存，设备间的 `cuMemcpy` 也可走 NVLink/PCIe 而不经过主机暂存；但访问能力取决于硬件拓扑，应先 `can_access_peer` 再 `enable_peer_access`。导入 `Context`、错误转换与 `MaybeUninit`、`Arc`。

**[L20–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs#L20-L39)**　`can_access_peer(from, to)` 用 `from.cu_device()` 与 `to.cu_device()` 调 `cuDeviceCanAccessPeer`，把非零结果转成 `bool`。文档强调它只是查询，不启用任何东西，也不要求先绑定上下文；例如不同 PCIe root complex 且没有 switch 时会返回 false。返回 `Result` 是因为驱动自身也可能报错，和 `Ok(false)` 要分开。

**[L40–60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs#L40-L60)**　`enable_peer_access(from, to)` 先在 `from` 上下文上 `bind_to_thread()?`，再调 `cuCtxEnablePeerAccess(to.cu_ctx(), 0)`。匹配 `SUCCESS` 与 `CUDA_ERROR_PEER_ACCESS_ALREADY_ENABLED` 都返回 `Ok(())`，其余交给 `result()`。文档明确这是**单向**的：要让两边互访必须交换参数再调一次；失败通常说明不支持，先用查询确认。这里传的是对端上下文句柄，当前上下文由绑定决定。

**[L61–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/peer.rs#L61-L75)**　`disable_peer_access` 同样先在 `from` 上绑定，然后调 `cuCtxDisablePeerAccess(to.cu_ctx())`；`SUCCESS` 与 `CUDA_ERROR_PEER_ACCESS_NOT_ENABLED` 都算成功。文档要求关闭前所有仍在访问对端内存的在途操作必须已完成——这个函数只撤销之后的直接访问许可，不会替调用者等待旧工作。

</details>
