# Rustlantis 配置 · 限制生成规模并保护既有种子

[逐段目录](../README.md) · [`cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs) · 196 行 · 9 段 · 18 个 Rust 函数或声明

生成器的默认值影响程序规模和随机选择。新增配置项要考虑旧种子是否仍生成相同程序。　[L92–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L92-L123)

<details>
<summary>逐段核对原文（9 段）</summary>

## 按源码顺序

**[L1–9](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L1-L9)**　`load` 读取 UTF-8 TOML 并反序列化，两个错误点都用 unwrap，适合受控测试入口。文件读取失败与格式错误均不会以可恢复的 Result 返回。

**[L10–18](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L10-L18)**　`Config` 将生成和类型配置分别 flatten 到顶层，后端按名称收在 HashMap。添加同名扁平字段时应检查冲突。

**[L19–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L19-L54)**　`BackendConfig` 用 type 标签和短横线命名区分 Miri、LLVM、Cranelift、GCC 等工具链、仓库和二进制路径形态。每种都要携带自己的 flags，llvm 和 gcc 显式修正大小写。

**[L55–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L55-L91)**　`GenerationConfig` 把单块长度、分支目标数、函数块数软硬界、函数和参数数、观测概率及静态分配分别配置。软界要求在返回值已初始化的条件下收束，硬界用于放弃生成。

**[L92–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L92-L123)**　八个默认值依次为 32、8、50、100、20、12、0.5、0。新增 static_count 的默认值为零，使旧种子不会仅因加入这一类生成动作而改变行为。

**[L124–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L124-L150)**　`TyConfig` 把元组元数、数组长度、结构体字段、变体数和结构类型、ADT 的数量独立限制。它们共同影响后续生成器搜索规模。

**[L151–173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L151-L173)**　反序列化的六个缺省函数依次给出 4、8、8、4、64、8。

**[L174–186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L174-L186)**　`Default::default` 手写了相同六个常量。若后来只更新一处，空配置解析与代码内构造可能产生不同结果。

**[L187–196](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L187-L196)**　`example_parses` 以示例 TOML 作为兼容性样本。`static_count_defaults_to_zero` 用最小 backends 表检查新字段没有改变缺省行为。

</details>

<details>
<summary>按函数名查定义（18 项）</summary>

## 直接查定义

[`load` L5](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L5-L8) · [`bb_max_len` L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L92-L94) · [`max_switch_targets` L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L96-L98) · [`max_bb_count` L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L100-L102) · [`max_bb_count_hard` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L104-L106) · [`max_fn_count` L108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L108-L110) · [`max_args_count` L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L112-L114) · [`var_dump_chance` L116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L116-L118) · [`static_count` L120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L120-L122) · [`tuple_max_len` L151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L151-L153) · [`array_max_len` L154](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L154-L156) · [`struct_max_fields` L158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L158-L160) · [`adt_max_variants` L162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L162-L164) · [`composite_count` L166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L166-L168) · [`adt_count` L170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L170-L172) · [`Default for TyConfig::default` L175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L175-L184) · [`example_parses` L188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L188-L190) · [`static_count_defaults_to_zero` L193](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/config/src/lib.rs#L193-L196)

</details>
