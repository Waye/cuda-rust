# ptx-schedule · 一个变体失败怎样成为待查线索

[逐段目录](../../README.md) · [`cuda-oxide/crates/ptx-schedule/src/campaign.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs) · 1160 行 · 36 段 · 37 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

先排除打包工具和宿主程序出错，再用种子重放设备侧差异。否则一个未生成成功的变体也可能被当成 GPU 异常。　[L1149–1160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1149-L1160)

<details>
<summary>逐段核对原文（36 段）</summary>

同一个错误会因出现的阶段不同而被不同处理。基线失败使对比失去依据，改写失败说明这轮没跑，变体跑了却出错才值得拿同一份二进制复查。

## 按源码顺序

**[L1–53](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1-L53)**　`CampaignError` 分开参数、构建、定位 PTX/宿主、解析、打包和报告 I/O。`?` 在外层终止整轮，进了单个种子的调用后可能转换为记录继续跑。

**[L54–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L54-L76)**　`CampaignOptions` 将工作区、工具路径、样例、半开种子范围、延迟、目标、超时、输出与复查放在一起。`confirm_runs` 包含第一次，`compare_output` 可选，带时间的输出会制造噪声。

**[L77–106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L77-L106)**　`RunKind` 是过程结果。`finding_label` 只让 mismatch、输出改变、挂起、崩溃、设备可能卡住五类产生线索。`is_finding` 复用同一规则。

**[L107–143](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L107-L143)**　`baseline_verdict` 穷举分类。Pass 能作对照，Skipped 主动谢绝，其他一概 Broken。分开后可以正确回答「这台卡究竟跑过没有」。

**[L144–170](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L144-L170)**　`RunResult` 存进程证据，`SeedResult` 关联人工复盘需要的 PTX 报告、路径、首次执行和可选复查。`ConfirmationSummary` 同时保存命中总数和具体次序。

**[L171–210](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L171-L210)**　`StaticSiteReport` 共享样本位置，`CampaignSettings` 固化干预与观察条件，`CampaignSummary` 放置基线和实际跑过的种子记录。`finding_count` 仅数第一次属于线索的种子，不保证经过复查。

**[L211–237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L211-L237)**　`parse_seed_range` 要求两个 u64 且严格递增。`run_campaign` 也做边界检查并拒绝确认次数 0，避免绕开 CLI 就能构造空实验。

**[L238–279](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L238-L279)**　固定查 examples/<name>/Cargo.toml。只构建一次，连字符转下划线找 PTX，另查可执行文件。先写 sites.json，故没有可用基线仍能看到静态分布。

**[L280–309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L280-L309)**　运行原版当门槛。Declined 和 Broken 都写 summary 后提前返回空种子列表，输出说明不同。判断实验覆盖率必须先读 baseline.kind。

**[L310–335](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L310-L335)**　每个 seed 都从 pristine 开始。种子内错误隔离为 HarnessError。仅第一次运行是 GpuWedged 且没设 keep_going 才中断剩余种子。

**[L336–352](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L336-L352)**　汇总设置、位置、基线和实际种子，落盘后才打印摘要。设置的范围大于实际结果数有可能是提前停止。

**[L353–392](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L353-L392)**　`run_seed` 把注入参数传给 [确定性改写器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L172-L269)，写 module.ptx 和 report.json，再复制可执行文件并改其中的包，留下重放脚本。

**[L393–402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L393-L402)**　先跑再比输出，分别保存标准输出与错误流。`RunKind` 为线索且请求多次时才进入确认环。

**[L403–435](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L403-L435)**　同一变体重跑，记录每次日志。判定 `confirmed` 只要求每次都属于「某种线索」，两次类别不同也可能确认为真。追根因需要检查 outcomes 及变体实际指令。

**[L436–478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L436-L478)**　封装结果。`harness_error_result` 给出零统计、错误文本与预期脚本路径，即使路径尚未生成。它包住 run_seed 的所有 Err，连变体已运行后的日志写失败也能落入此分支。

**[L479–514](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L479-L514)**　`print_seed_result` 单列工具错误和线索，其他打印 PASS。变体的 Skipped 也走最后一支，要看 JSON 才能与 Pass 精确区分。

**[L515–569](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L515-L569)**　`print_campaign_result` 另数 HarnessError。即使很多种子没运行也可能打印未发现失败，必须结合有效执行数、静态位置与注入量解释。

**[L570–603](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L570-L603)**　`campaign_settings` 将超时转整秒。`static_site_report` 用 BTreeMap 使按种类汇总的次序稳定，`format_site_kinds` 供单行观察。

**[L604–638](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L604-L638)**　`write_replay_script` 生成 sh，只捕获三个相关环境变量、工作目录与可执行路径，Unix 再 chmod。`shell_quote` 与 `shell_quote_value` 通过跳出单引号表示内嵌引号。驱动和工具版本仍需另记。

**[L639–668](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L639-L668)**　`build_example` 调给定构建器，可传目标架构。`find_executable` 询问 Cargo metadata 的 target_directory 和所有 packages，兼容内含独立 kernel-lib 的样例。

**[L669–706](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L669-L706)**　筛出全部 bin 后按首次命中的 default_run 或规范名取值，找不到退到首个 bin。路径写死 release/name，未在这里补 Windows 的 .exe。

**[L707–721](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L707-L721)**　`run_variant` 超时后再试原程序，连原版也不能 Pass 就改记 GpuWedged。它是健康检查信号，其他外部因素也能造成这个组合。

**[L722–730](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L722-L730)**　`classify_output_change` 只在启用且当前 Pass 时比较去首尾空白后的 stdout。不比较 stderr，中间的时序数字仍可能扰动结果。

**[L731–753](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L731-L753)**　`run_binary` 不从终端读输入。启动失败记 Crash。双线程并行读管道，避免大量日志填满管道让进程假挂。

**[L754–788](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L754-L788)**　约每 20ms 轮询一次，超时尝试杀子进程，随后等进程和读线程，再把双流合并供标记检测。轮询粒度和线程回收都影响观察到的壁钟时间。

**[L789–818](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L789-L818)**　`classify_process_result` 固定超时、退出异常、错误文字、主动跳过、正常的优先级。`drain_pipe` 读到 EOF 再损失性解码，保存整份日志有内存成本。

**[L819–848](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L819-L848)**　`patch_executable` 复制后使用 [oxide-artifacts](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/src/lib.rs#L1) 读包、重建 .oxart，再由 OBJCOPY 或 objcopy 更新该节。只对副本操作。改对节仍须核对加载器选的是哪种载荷。

**[L849–873](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L849-L873)**　`rebuild_artifact_section` 先全局计 PTX 个数，精确匹配原字节的都换。只有一份时允许字节不一致的回退，避免多份时误猜。

**[L874–909](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L874-L909)**　原样传回名称、目标、编译选项、其他载荷与入口元数据，重新 build 再串联各包。没替换任何一份则显式失败。

**[L910–938](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L910-L938)**　`has_skip_marker` 对每行去前空白，只接受不分大小写的两类开头。忽略第二种 PASS (skipped) 会让没有真正运行的架构样例混进基线。

**[L939–961](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L939-L961)**　`has_mismatch_marker` 对整体做小写子串检测，覆盖多种输出习惯。像「0 mismatches」也含 mismatch，判断精度取决于样例的输出约定。

**[L962–1033](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L962-L1033)**　标记测试查大小写和反例，随后核对多个信号冲突时的优先级，种子范围测试覆盖相等端点和缺分隔符。

**[L1034–1087](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1034-L1087)**　枚举基线三类与所有变体线索，同一种 outcome 在比较前后的解释不同。标签测试还查超时保留 candidate 语义。

**[L1088–1113](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1088-L1113)**　默认不依赖 stdout，启用时才识别变化。再用内嵌单引号验证 shell 序列化。

**[L1114–1148](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1114-L1148)**　Unix 回归用复制后的脚本写 1 MiB 数据，避免并发 fork 继承可写句柄。核对进程及时退出和完整输出，Windows 不编译此例。

**[L1149–1160](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1149-L1160)**　造 objcopy 错误，验证它不会成为 GPU 失败线索，seed 与错误文字保留，注入数置零。

</details>

<details>
<summary>按函数名查定义（37 项）</summary>

## 直接查定义

[`RunKind::finding_label` L92](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L92-L101) · [`RunKind::is_finding` L103](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L103-L105) · [`RunKind::baseline_verdict` L118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L118-L129) · [`CampaignSummary::finding_count` L203](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L203-L208) · [`parse_seed_range` L211](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L211-L225) · [`run_campaign` L227](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L227-L351) · [`run_seed` L353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L353-L444) · [`harness_error_result` L449](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L449-L477) · [`print_seed_result` L479](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L479-L513) · [`print_campaign_result` L515](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L515-L568) · [`campaign_settings` L570](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L570-L582) · [`static_site_report` L584](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L584-L594) · [`format_site_kinds` L596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L596-L602) · [`write_replay_script` L604](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L604-L629) · [`shell_quote` L631](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L631-L633) · [`shell_quote_value` L635](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L635-L637) · [`build_example` L639](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L639-L647) · [`find_executable` L649](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L649-L705) · [`run_variant` L707](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L707-L720) · [`classify_output_change` L722](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L722-L729) · [`run_binary` L731](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L731-L787) · [`classify_process_result` L795](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L795-L807) · [`drain_pipe` L809](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L809-L817) · [`patch_executable` L819](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L819-L847) · [`rebuild_artifact_section` L849](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L849-L908) · [`has_skip_marker` L929](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L929-L937) · [`has_mismatch_marker` L940](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L940-L960) · [`tests::the_marker_predicates_fold_case_themselves` L970](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L970-L1001) · [`tests::failures_take_priority_over_skip_markers` L1004](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1004-L1025) · [`tests::seed_ranges_are_half_open` L1028](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1028-L1032) · [`tests::only_a_declined_baseline_sits_between_usable_and_broken` L1039](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1039-L1059) · [`tests::a_finding_as_the_baseline_is_a_broken_baseline` L1065](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1065-L1076) · [`tests::findings_use_schedule_sensitive_labels` L1079](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1079-L1086) · [`tests::output_comparison_is_opt_in` L1089](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1089-L1107) · [`tests::shell_quotes_replay_values` L1110](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1110-L1112) · [`tests::run_binary_drains_output_larger_than_a_pipe_buffer` L1116](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1116-L1147) · [`tests::harness_errors_are_recorded_without_becoming_findings` L1150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/campaign.rs#L1150-L1159)

</details>
