# dialect-ptx · 重新打印和原文保真有什么分别

[逐段目录](../../README.md) · [`cuda-oxide/crates/dialect-ptx/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs) · 43 行 · 4 段 · 1 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

需要原注释、空白与字节位置时保留解析文档。方言对象适合分析和规范化输出，重新打印可能改变原文。　[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs#L1-L12)

**接着读**　[原文与位置](../ptx-parse/README.md) → [控制流](1037-cfg.rs.md)

<details>
<summary>逐段核对原文（4 段）</summary>

## 按源码顺序

**[L1–12](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs#L1-L12)**　需要原始空白、注释和编辑位置时，以 `ptx_parse::Document` 为准。独立构造的规范操作树未必有原文，Projection 只在有来源时提供关联。

**[L13–23](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs#L13-L23)**　builder、CFG、emitter、ops、raising、寄存器、作用域、版本各自独立。做指令级分析时除了操作本身还要考虑控制流和名字解析。

**[L24–30](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs#L24-L30)**　根公开构造器、规范输出和投影数据。projection 模块私有，挑选外部真正要用的类型。规范输出相等不能替代原始文件逐字相等。

**[L31–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs#L31-L43)**　`register` 以 ptx 名注册方言、属性和操作。这个步骤既不会解析文本，也没有调度指令。

</details>

<details>
<summary>按函数名查定义（1 项）</summary>

## 直接查定义

[`register` L36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/dialect-ptx/src/lib.rs#L36-L43)

</details>

<details>
<summary>同包文件与测试（2 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/dialect-ptx/src/cfg.rs](1037-cfg.rs.md)<br>dialect-ptx · 从原文的语句恢复基本块 | 966 | 25 | 32 |
| [cuda-oxide/crates/dialect-ptx/src/version.rs](1048-version.rs.md)<br>dialect-ptx · 何时拒绝新版本的 PTX | 63 | 3 | 2 |

</details>
