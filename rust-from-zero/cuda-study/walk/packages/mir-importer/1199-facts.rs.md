# mir-importer · 为什么两次编译不能共用一张函数表

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/facts.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs) · 选读 245 / 1,350 行 · 6 段 · 全文件 35 个 Rust 函数或声明

[同包入口](README.md) · [编译追踪](../../../map/compiler.md)

只有本轮确实会生成定义的实例，才可作为某些无返回调用的直接目标。同名泛型函数的其他特化不能替它作证。

**哪些引用属性需要 rustc 分别作证**　类型说明这个参数是引用。对齐看布局，别名和可解引用字节数另查 ABI。把指针一律标成只读会影响易失读取。

[地图 01 · 分支选择](../../../map/compiler.md#step-01)　·　[L63–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L63-L94)　·　[下一处 · 筛选可达块](1175-body.rs.md)

[地图 02 · 切片与别名](../../../map/compiler.md#step-02)　·　[L486–545](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L486-L545)　·　[下一处 · 分开记录](../dialect-mir/945-attributes.rs.md)

<details>
<summary>展开关键代码与边界（6 段）</summary>

## 选读依据

**[L63–94](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L63-L94)**　`KnownDefs` 保存驱动解析出来的语言项身份，缺项保持 `None`。另一张表用 rustc 的链接名记录单态实例。两张表的有效范围都受本次编译约束。

**[L96–128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L96-L128)**　`set_emitted_functions` 直接覆盖旧集合。`is_emitted_function` 查询当前实例的修饰名，避免一个函数因为模块内改名顺序不同而被判成不存在。线程本地存储隔离线程，主动替换隔离同一线程上的多次编译。

**[L486–545](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L486-L545)**　忽略的零大小值也占一个源参数位置。普通引用看所指类型，切片看元素对齐。裸指针和间接传值结构的承载指针均不获得保证。类型或传参模式冲突则报错。

**[L546–591](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L546-L591)**　在单态实例上取内部 ABI 的直接指针或二元组第一项。只有 `NoFree` 才保留可解引用字节数，以兼容假设它在整个调用期间有效的旧消费者。这里特意不复制 `readonly`，避免 NVPTX 把易失读取降成缓存读取。

**[L1151–1202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L1151-L1202)**　一组反例区分类型和编译选项。优化后切片的字节下限仍为零，`&UnsafeCell<f32>` 与 `&mut UnsafeCell<f32>` 的别名属性不同。关闭优化时仍有对齐，额外两项承诺均撤去。

**[L1328–1349](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/facts.rs#L1328-L1349)**　测试先登记 `first_run_die`，再把整张表换成只含 `second_run_spin`。第二次必须拒绝第一个名字，最后清空也不能残留。否则[无返回调用的判断](1320-mod.rs.md)可能保留一个在本模块没有定义的符号。

</details>
