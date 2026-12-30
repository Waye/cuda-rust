# cuda-core-derive · 把字段安全性检查移交给 Rust 类型检查器

[逐段目录](../../README.md) · [`cuda-core-derive/src/device_copy.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs) · 115 行 · 10 段 · 5 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

派生宏把每个字段类型交给带 trait 约束的检查函数。编译器能据此拒绝不合格字段，无须构造或读取值。　[L107–115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L107-L115)

<details>
<summary>逐段核对原文（10 段）</summary>

`#[derive(DeviceCopy)]` 看到的是源码结构，还不知道某个别名最终指向的类型是否满足 trait。代码的解法是生成一段不必被执行、却必须通过类型检查的函数。

## 按源码顺序

**[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L1-L14)**　模块说明输出的两部分。`unsafe impl` 承载结论，隐藏函数承载编译期的字段要求。proc_macro2 的跨度和 syn 的字段结构允许生成器把错误放回使用者所在的代码区域。

**[L15–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L15-L22)**　`impl_device_copy` 先取得类型名。宏展开阶段不能完成 trait 求解，因此预备为每个字段产生一个带界限的泛型实例化。

**[L23–27](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L23-L27)**　字段逐个成立也无法证明枚举的全零判别值与对应载荷有效。`DeviceCopy` 要求零值可用，仍可接受 bool 这样的有限值域。由此可知，字段可复制、全零有效和任何位模式都有效是三件事。

**[L28–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L28-L43)**　struct 与 union 分别生成字段检查。遇到 enum 直接返回带类型名跨度的编译错误，没有继续发出不安全实现。确实满足条件的枚举仍能由人工说明安全条件。

**[L44–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L44-L50)**　辅助函数名原样拼入类型名，避免大小写归一后 `Foo` 与 `foo` 相撞。使用 call_site 跨度。名称够特殊只能降低碰撞机会，不能数学上保证用户没声明同名项。

**[L51–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L51-L70)**　克隆带约束的泛型并拆成 impl、类型与 where 三段。`quote!` 同时产生空实现和隐藏函数。函数内部的 `assert_impl<T: …>` 即使没有运行时调用者，也会检查每个具体字段实例。

**[L71–81](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L71-L81)**　`add_bound_to_generics` 只遍历类型形参，不往 lifetime 或 const 参数上塞 trait。它给每个类型形参追加要求，比只针对真实存储字段推导最弱必要界限更保守。

**[L82–98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L82-L98)**　`type_check_struct` 使具名、元组结构体走同一检查流程。单元结构体没有字段，因此产生空列表。

**[L99–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L99-L106)**　`type_check_union` 枚举所有候选字段，不去猜运行时活跃的是哪一个。

**[L107–115](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core-derive/src/device_copy.rs#L107-L115)**　`check_fields` 直接拿字段类型实例化检查函数，不构造字段值，也不读取联合体数据。可以在 [编译测试入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/device_copy_derive.rs#L1-L11) 对照正反例。

</details>
