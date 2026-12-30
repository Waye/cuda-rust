# mir-importer · 为什么不用错误消息里显示的函数名？

[逐段目录](../../README.md) · [`cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs) · 选读 68 / 589 行 · 3 段 · 全文件 19 个 Rust 函数或声明

[同包入口](README.md) · [优化专题](../../../map/optimization.md)

rustc 生成诊断时会选用公开别名。把它和真实父模块拼起来，可能得到一个源码里根本不存在的路径。

[地图 04 · 识别真实定义](../../../map/optimization.md#step-04)　·　[L89–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L89-L121)　·　[下一处 · 改别名](1184-definition_tests.rs.md)

## 选读依据

**[L89–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L89-L121)**　允许按普通 Rust 源码翻译的模块中，只有更小的一组可以用作回调。命中编译器注册表的函数优先保留直接调用要求。

**[L123–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L123-L144)**　函数和数据类型共用 `canonical_def_path`。由 DefId 取回底层定义路径，保留 impl 所有者及与包同名的嵌套模块。

**[L149–161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-importer/src/translator/cute/identity.rs#L149-L161)**　按包名、完整注册路径、允许的源码模块依次分类。未知的 CuTe 项和无关包的普通项交给调用方分别处理。
