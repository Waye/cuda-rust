# oxide-tile-provider · 用一块所有权对象承接跨语言错误

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider/src/error.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/error.rs) · 162 行 · 7 段 · 6 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–28](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/error.rs#L1-L28)**　错误信息必须比回调栈帧活得更久。`ErrorStorage` 固定为 repr(C)，首字段是交给对端的错误记录。其余字段拥有消息、详情、每个原因和带调用序号的数组。回收时不需要全局指针注册表。

**[L29–39](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/error.rs#L29-L39)**　`view` 将 Rust 字符串借为指针与字节数，空串配空指针。无需 C 结尾零。返回值本身没携带 Rust 生命周期，调用者必须确保底层文本仍在。

**[L40–65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/error.rs#L40-L65)**　`generic` 用通用类别和调用方给出的状态，`unresolved` 固定为请求未完全解决的状态与类别。两个入口都只把数据交给公共构造器，减少 code、kind 与 union 分支不一致的机会。

**[L66–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/error.rs#L66-L83)**　`build` 先让各原因拥有独立的 Box，再把对应序号与借用视图放进数组。对外返回的是原输入批次里的序号，失败列表第二条可以是调用号 3。

**[L84–109](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/error.rs#L84-L109)**　构造堆上容器后填消息、详情与类别。只有 unresolved 时写 union 的调用数组及数量，空数组用 null。`Box::into_raw` 移交释放责任，指针仍指向同一块内存的开头。

**[L110–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/error.rs#L110-L123)**　`free` 忽略 null，用首字段地址恢复完整 Box 再 drop。非空输入必须由本模块生成且尚未释放。对端不能直接把记录当成自身分配的普通 C 结构去释放。

**[L124–162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/error.rs#L124-L162)**　往返测试从 C 记录查看消息、状态、两条失败中的第二项，再通过专用释放函数回收。随后检查通用错误的类别并用空指针验证可空回收。
