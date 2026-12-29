# 教学模块 pair_layout · 用一行奇数个四位码理解布局

[逐段目录](../README.md) · [`rust-from-zero/module/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/src/lib.rs) · 71 行 · 7 段 · 4 个 Rust 函数或声明

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/src/lib.rs#L1-L12)**　`forbid(unsafe_code)`。这里处理已经给出的 0 到 15 编码，量化算法不在本层。错误枚举把尺寸溢出、长度、非法码和行末填充分开，后两者还标出下标或行。

**[L13–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/src/lib.rs#L13-L21)**　`bytes_per_row` 先对列数做向上整除。`storage_bytes` 再按行乘并检查溢出。两行三列用四个字节，直接把六项合并除二只会分到三个，第二行就无法单独寻址。

**[L22–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/src/lib.rs#L22-L30)**　文档例子以低四位为首元素，逐行形成 c3、05 和 21、07。把这个向量和 CPU 往返对读，可以同时检测行间拼接和高低半字节颠倒。

**[L31–42](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/src/lib.rs#L31-L42)**　`pack_rows` 先检查逻辑尺寸、输入长度和首个超范围值。零元素直接返回，让零列不会到达 `chunks_exact(0)`。按物理尺寸预留容量。

**[L43–51](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/src/lib.rs#L43-L51)**　先分行、后分对。末对缺第二项就零填高四位。值域已检查，按位或不会把首元素的高位带进邻居。

**[L52–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/src/lib.rs#L52-L61)**　`unpack_rows` 验证逻辑和物理长度后对空形状早退，避免构造零宽的块。

**[L62–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/rust-from-zero/module/src/lib.rs#L62-L71)**　奇列时拒绝每行末字节非零高四位，使同一逻辑数据只有规范编码。对每个逻辑列用 i/2 定字节、奇偶定移位、掩码取四位，只解出有效的位置。
