# cuda-oxide-mlir-export · 生成的地址怎样与静态证明一致

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs) · 254 行 · 8 段 · 17 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

生成地址时要同时保留元素偏移和目标地址空间。指针数值相同也不代表能直接用于同一种访存指令。　[L139–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L139-L169)

<details>
<summary>逐段核对原文（8 段）</summary>

## 按源码顺序

**[L1–37](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L1-L37)**　require_input 对预期操作数、空结果、属性、区域和后继做完整核验，避免导出时悄悄吞掉尚未翻译的信息。integer 生成指定宽度的无符号语义未定的整数属性。

**[L38–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L38-L63)**　Emitter 借用会话，带源位置并积累有序操作。new 清空列表，fresh 从共享会话分配唯一编号，同时交还同一结果的定义与使用句柄。

**[L64–87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L64-L87)**　operation 组装还未提交的操作，调用者可以继续填属性。value 进一步产生一个结果并按序追加。区分这两种接口方便处理无结果的内存写入。

**[L88–138](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L88-L138)**　c64 包装 constant，后者同时设置常量属性与结果的类型。binary 保持左值宽度，compare 产生 i1 并设置谓词编号，select 采用真分支的类型。

**[L139–169](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L139-L169)**　pointer 在目标地址空间已经一致时直接复用，否则显式生成 addrspacecast。gep 记录元素类型和动态索引标记，不额外承诺不会发生整数回绕。

**[L170–197](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L170-L197)**　index 将形状、步长拉平，在编译期遍历每一位，生成设备的余数、商、乘法与加法。最后一位直接消耗剩余坐标。此处依赖上游已经证明的输入范围。

**[L198–227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L198-L227)**　linear_pair 要求外层恰有行列两个模式，分别调用 index 再相加。composed 先算外层，再加固定偏移，最后调用 swizzle，与主机的组合顺序相同。

**[L228–254](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L228-L254)**　swizzle 以输入宽度产生掩码和移位量。零位直接返回。正位移右移，负位移左移，再和原值异或。这里使用相对偏移，绝对地址到 GEP 时才出现。

</details>

<details>
<summary>按函数名查定义（17 项）</summary>

## 直接查定义

[`require_input` L15](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L15-L28) · [`integer` L31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L31-L36) · [`Emitter<'a, 'ctx>::new` L49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L49-L58) · [`Emitter<'a, 'ctx>::fresh` L60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L60-L63) · [`Emitter<'a, 'ctx>::operation` L65](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L65-L74) · [`Emitter<'a, 'ctx>::value` L76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L76-L87) · [`Emitter<'a, 'ctx>::c64` L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L89-L91) · [`Emitter<'a, 'ctx>::constant` L93](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L93-L105) · [`Emitter<'a, 'ctx>::binary` L107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L107-L114) · [`Emitter<'a, 'ctx>::compare` L116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L116-L129) · [`Emitter<'a, 'ctx>::select` L131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L131-L138) · [`Emitter<'a, 'ctx>::pointer` L140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L140-L151) · [`Emitter<'a, 'ctx>::gep` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L153-L169) · [`Emitter<'a, 'ctx>::index` L171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L171-L197) · [`Emitter<'a, 'ctx>::linear_pair` L199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L199-L212) · [`Emitter<'a, 'ctx>::composed` L214](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L214-L227) · [`Emitter<'a, 'ctx>::swizzle` L229](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/copy/emit.rs#L229-L253)

</details>
