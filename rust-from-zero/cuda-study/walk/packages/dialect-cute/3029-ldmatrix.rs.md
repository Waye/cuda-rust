# dialect-cute · 验证通过后，哪些条件还需要调用者保证？

[逐段目录](../../README.md) · [`cuda-oxide/cute-rs-preview/dialect-cute/src/ops/mma/ldmatrix.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/mma/ldmatrix.rs) · 选读 105 / 172 行 · 4 段 · 全文件 3 个 Rust 函数或声明

[同包入口](README.md) · [决策实验](../../../map/decisions.md)

验证器检查布局、类型和槽位。具体是哪一个窗口、当前线程的物理编号和同伴是否都执行仍取决于调用点。

[地图 20 · 片段顺序](../../../map/decisions.md#step-20)　·　[L58–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/mma/ldmatrix.rs#L58-L78)　·　[下一处 · 检查错误输入](3050-tests.rs.md)

<details>
<summary>展开关键代码与边界（4 段）</summary>

## 选读依据

**[L58–78](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/mma/ldmatrix.rs#L58-L78)**　五个操作数附带角色、共享布局、元素类型。构造器把片段交给输出槽，操作本身没有直接的 SSA 结果。

**[L87–130](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/mma/ldmatrix.rs#L87-L130)**　要求二字节元素、二维外布局和合法的字节换算，再调用布局检查。内部允许的二字节载体范围比 Rust 高层接口更宽。

**[L132–160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/mma/ldmatrix.rs#L132-L160)**　来源只能是匹配元素的通用或共享指针。行列坐标要求无符号 64 位，线程编号要求无符号 32 位。宽度不能证明坐标在界内。

**[L161–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/dialect-cute/src/ops/mma/ldmatrix.rs#L161-L171)**　输出必须是可写指针。此处没有根据角色推断调用者实际分配的长度，核对字数还得回到片段类型与导出逻辑。

</details>
