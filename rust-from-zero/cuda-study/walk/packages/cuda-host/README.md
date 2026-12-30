# cuda-host · 带类型的调用还缺什么证明

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-host/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs) · 187 行 · 13 段 · 0 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

主机先用具体类型选中内核实例，再打包实参。签名匹配后，调用者仍要保证启动几何、内存有效期和访问约束。　[L20–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L20-L36)

**接着读**　[选择实例](362-type_id.rs.md) → [选择载荷](359-ltoir.rs.md)

## 编译追踪

[06 · 泛型入口](../../../map/compiler.md#step-06)　[诊断入口缺失](355-entry_registry.rs.md)

[07 · 主机传参](../../../map/compiler.md#step-07)　[定位所属映像](354-mapped_image.rs.md) → [组织参数](357-launch.rs.md)

<details>
<summary>文件与研读范围（3 份）</summary>

| 源文件与笔记 | 阅读范围 | 段数 | 全文件函数或声明 |
| --- | ---: | ---: | ---: |
| [entry_registry.rs](355-entry_registry.rs.md) | 选读 206 / 413 行 | 4 | 22 |
| [embedded/mapped_image.rs](354-mapped_image.rs.md) | 选读 113 / 345 行 | 3 | 10 |
| [launch.rs](357-launch.rs.md) | 选读 194 / 1,230 行 | 5 | 75 |

</details>

<details>
<summary>逐段核对原文（13 段）</summary>

## 按源码顺序

**[L1–19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L1-L19)**　后端按具体类型生成符号，主机也必须计算对应的 128 位标识。普通 TypeId::of 要求 'static，会误拒包含短借用的闭包。这里接受工具链内部 intrinsic 的维护成本，详细对照 [类型标识](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/type_id.rs#L41-L71)。

**[L20–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L20-L36)**　文档拆出内嵌产物、发射、候选选择、LTO 和布局转换。分开看两个决策，先选哪个具体实现，再决定怎样把已有表示变成模块。

**[L37–48](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L37-L48)**　`cuda_module` 获取静态签名时能生成有类型的方法。运行时只知道名字的低层 `cuda_launch!` 无法核实参数数量和类型。异步版本还要求打开特性。

**[L49–88](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L49-L88)**　向量加例子先拿上下文、流和模块，再建只读输入与可变输出，即使已经有参数类型，手工 grid 仍可能和索引不符。示例明确使用 unsafe。若有发射契约可改走准备好的配置。最后读回是另一个时间点。

**[L89–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L89-L97)**　暴露 entry_registry 和 type_id 方便跨包查询。ltoir_cache 私有，缓存布局可以跟着加载策略变化。

**[L98–103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L98-L103)**　私有 Sealed 阻止用户自行给未知类型伪造发射契约。设计动机还包括错误提示质量，避免把用户引向“手动实现一个 trait”。

**[L104–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L104-L123)**　隐藏见证类型有私有字段，内部提供一份实现，关联 Config 取 unit。缺少 launch_contract 的 prepare 方法可以给出有意义的 trait bound 错误，同时抑制无实现的误导建议。

**[L124–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L124-L139)**　候选菜单、选择器、来源与选择缓存和参数种类、长度、标量、只读写包装分别导出。泛型符号驻留函数隐藏，数值类型标识公开。

**[L140–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L140-L150)**　异步模式并列提供借用与拥有两组发射构建器，并传递 cluster、cooperative 属性。只把同步返回值套一层 future 无法表达等待期间谁负责保留输入。

**[L151–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L151-L157)**　直接导出共享 cuda_async 和其发射类型。这是 SIMT 与 Tile 作业可以在同一个主机运行时组合的边界之一。

**[L158–164](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L158-L164)**　内嵌加载包括指定锚点、首个、按名以及合并 PTX。entry_registry 负责把泛型名称不一致变成可以定位的诊断。

**[L165–173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L165-L173)**　按名加载的文档优先 PTX，再 NVVM IR 或 LTOIR，最后独立 cubin。标准的旧目标可能先转 PTX 再交驱动 JIT。不能把这条兼容分支理解成任意 cubin 都能跨架构运行。

**[L174–187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/lib.rs#L174-L187)**　低层异步宏会延后流分配，可选择阻塞或挂起。发射几何仍由调用方保证。末尾导出 K-major 与 MN-major 排列工具，布局准备是独立的主机步骤。

</details>

<details>
<summary>同包文件与测试（4 份笔记）</summary>

## 同包的实现与测试

| 文件与逐段笔记 | 行数 | 段数 | 函数或声明 |
| --- | ---: | ---: | ---: |
| [cuda-oxide/crates/cuda-host/src/embedded.rs](353-embedded.rs.md)<br>cuda-host · 从打包文件、加载位置到泛型 PTX 合并 | 1102 | 34 | 32 |
| [cuda-oxide/crates/cuda-host/src/ltoir.rs](359-ltoir.rs.md)<br>cuda-host · 从同名文件中选对程序，再决定在哪里完成编译 | 2072 | 51 | 70 |
| [cuda-oxide/crates/cuda-host/src/ltoir_cache.rs](360-ltoir_cache.rs.md)<br>cuda-host · 让八个并发请求复用一次设备编译 | 1048 | 32 | 48 |
| [cuda-oxide/crates/cuda-host/src/type_id.rs](362-type_id.rs.md)<br>同签名同参数类型的两个泛型内核如何区分 | 190 | 13 | 16 |

</details>
