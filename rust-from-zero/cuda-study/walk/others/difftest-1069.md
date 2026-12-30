# 差分运行器 · 什么结果才算相同

[逐段目录](../README.md) · [`cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs) · 345 行 · 14 段 · 20 个 Rust 函数或声明

成功执行按标准输出分组，错误按结构比较。判断两个后端一致之前，先确认比较器保留了哪些差异。　[L32–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L32-L44)

<details>
<summary>逐段核对原文（14 段）</summary>

## 按源码顺序

**[L1–31](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L1-L31)**　启用 iter_intersperse，引入后端接口、计时、颜色、并行集合等。`Source` 可以是文件路径或标准输入字符串，Display 对后者只显示标记，不回显整个源码。

**[L32–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L32-L44)**　`ExecResults` 按等价类收集后端名。`exec_results_eq` 对两个 Ok 只比 stdout，其他情况采用值的结构相等。这里的 Ok 由后端给出，不等同于在此重新核对进程退出码。

**[L45–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L45-L59)**　`insert_exec_result` 逐类使用自定义相等判断，匹配则加名字，否则创建新类。直接用 HashMap 的结构相等查键会与 Ok 的 stdout 规则脱节。

**[L60–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L60-L91)**　`from_exec_results` 先拿第一个结果作参照。空迭代器得到空表，一致时只积累名字。第一次分歧才转到逐类搜索，把此前同类的名字整体保留。

**[L92–107](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L92-L107)**　全部相同时最后构造一个等价类。`all_same` 要求恰好一类，`all_success` 对所有键应用 is_ok。空表时前者为假、后者为真，因此检查成功还要先问有没有执行样本。

**[L108–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L108-L127)**　`has_ub` 在名为 miri 的类中找错误输出里的固定短语。Option 区分没有这个后端和没有命中。它是对结果的识别规则，不能当作对所有未定义行为的证明。

**[L128–151](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L128-L151)**　`miri_result` 给出所在等价类的代表结果。按字符串 Index 查后端也如此，不存在则 panic。多个成功结果有相同 stdout 但不同 stderr 时，类代表未必保留每个后端原始诊断。

**[L152–185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L152-L185)**　Display 按类列出后端列表，成功显示标准输出，错误另列状态和 stderr。集合顺序没有排序保证，外层比较日志时应当避免把顺序当成语义差异。

**[L186–210](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L186-L210)**　`run_diff_test` 建临时目录，各后端用名称区分目标路径并行执行。仅启用调试日志时计时。收集成 HashMap 后再分组，选择的类代表会受迭代顺序影响。

**[L211–257](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L211-L257)**　测试在 Unix 和 Windows 分别构造进程退出状态。`process_output`、`ok`、`err` 允许人工控制变体与状态码，`class_for` 单独定位类成员。

**[L258–266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L258-L266)**　空输入测试直接固定 all_same 与 all_success 的不同空集语义。

**[L267–288](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L267-L288)**　两个成功变体即使一个人造状态码是 7、stderr 不同，stdout 相同仍归为同类。测试的控制变量是结果变体，不能据此声称实际调用后端忽略了进程异常。

**[L289–316](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L289-L316)**　错误使用完整结构判等，两个相同错误为一类，不同 stderr 另分一类。

**[L317–345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L317-L345)**　失配回退测试先制造两种输出，再让后一个结果重回第一类，最后加两份相同错误。要求三个等价类全部保留，验证慢路径不能只记录第一次分歧。

</details>

<details>
<summary>按函数名查定义（20 项）</summary>

## 直接查定义

[`Display for Source::fmt` L24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L24-L29) · [`ExecResults::exec_results_eq` L38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L38-L43) · [`ExecResults::insert_exec_result` L45](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L45-L58) · [`ExecResults::from_exec_results` L60](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L60-L98) · [`ExecResults::all_same` L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L100-L102) · [`ExecResults::all_success` L104](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L104-L106) · [`ExecResults::has_ub` L108](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L108-L126) · [`ExecResults::miri_result` L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L128-L136) · [`Index<&str> for ExecResults::index` L142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L142-L149) · [`fmt::Display for ExecResults::fmt` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L153-L183) · [`run_diff_test` L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L186-L209) · [`tests::exit_status` L216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L216-L232) · [`tests::process_output` L234](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L234-L240) · [`tests::ok` L242](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L242-L244) · [`tests::err` L246](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L246-L248) · [`tests::class_for` L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L250-L256) · [`tests::empty_input_stays_empty` L259](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L259-L265) · [`tests::successful_results_are_equivalent_by_stdout_only` L268](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L268-L287) · [`tests::errors_use_structural_equivalence` L290](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L290-L315) · [`tests::mismatch_falls_back_and_builds_all_equivalence_classes` L318](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/fuzzer/rustlantis/difftest/src/lib.rs#L318-L344)

</details>
