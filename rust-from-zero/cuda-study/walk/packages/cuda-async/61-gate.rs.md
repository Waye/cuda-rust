# cuda-async · 把主机可控的等待条件插入设备流

[逐段目录](../../README.md) · [`cuda-async/tests/support/gate.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/support/gate.rs) · 128 行 · 6 段 · 6 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/support/gate.rs#L1-L30)**　Gate 保存同一映射字的主机地址和设备视图。测试将完成通知的方向倒过来，CPU 改字，设备流等待。Send 和 Sync 的手工保证依赖页锁定内存的存活时间及主机侧原子访问。

**[L31–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/support/gate.rs#L31-L53)**　`closed` 要求当前 CUDA 上下文已绑定。分配 portable、可映射的一个 u32，先通过原子写入 0，再取设备映射地址。FFI 输出在检查状态后才读取，Arc 让提交方与放行线程共享这两个视图。

**[L54–74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/support/gate.rs#L54-L74)**　`arm` 在指定流排入 wait-value，GEQ、阈值 1。后继工作停在这里，CPU 仍可继续执行断言。驱动枚举底层类型随平台不同，交给调用点推断整数类型。

**[L75–96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/support/gate.rs#L75-L96)**　`open` 以 SeqCst 向主机映射字存 1。`hold` 启动接收线程，收到消息或等待 60 秒超时都开门，并回传是否有主动消息。超时负责避免设备永远挂起。

**[L97–109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/support/gate.rs#L97-L109)**　最后的 Gate 析构可能发生在放行线程，故先尝试绑定设备再释放页锁定内存。已有 panic 时避免再用断言造成第二次 panic。测试协议仍须保证所有等待都过门后再释放。

**[L110–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/support/gate.rs#L110-L128)**　`Hold::drop` 发信号、取出线程句柄，join 确认由正常途径放行。超时自行打开或工作线程失败，正常用例必须失败。这样验证了取消能在门仍关闭时返回，避免看门狗把死锁伪装成通过。
