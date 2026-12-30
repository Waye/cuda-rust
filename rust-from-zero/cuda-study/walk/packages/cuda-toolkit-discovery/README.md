# cuda-toolkit-discovery · 指定 CUDA 12.8，为什么还可能选到 13.0 的 ptxas

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs) · 860 行 · 33 段 · 42 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

显式工具包路径先进入候选列表。后面还有回退来源，要确认最终版本应核对实际选中的文件。　[L17–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L17-L36)

<details>
<summary>逐段核对原文（33 段）</summary>

本机同时存在 12.8 和 13.0 的可用文件。只在子进程改变 CUDA_TOOLKIT_PATH 后，两种 DLL 和 bitcode 的首个已有文件切到 12.8，两个可执行文件仍优先 13.0。原因在 L200 和 L397 两处相反的优先级。这里检查候选文件，真正加载哪一个还要看调用方。见[实测](../../checks.md)。

## 按源码顺序

**[L1–16](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L1-L16)**　只返回按优先级排列的候选路径，不要求 GPU 或驱动。路径和文件名用 OsStr、OsString、PathBuf 处理。要区别“推导出这个路径”和“该路径是可用文件”。

**[L17–36](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L17-L36)**　三个显式根依次为 CUDA_TOOLKIT_PATH、CUDA_HOME、CUDA_PATH。再分 Windows 的版本目录与 Linux 默认位置。libNVVM、nvJitLink 使用各自 DLL 前缀。

**[L37–52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L37-L52)**　`libnvvm_dll_candidates`、`nvjitlink_dll_candidates` 先选择平台根，再委托不同的目录构造器。共享安装搜索逻辑，保留各个库的独特布局。

**[L53–75](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L53-L75)**　`libdevice_candidates` 查固定相对位置的 bitcode。`toolkit_executable_candidates` 还读取 PATH，并将工具名、平台、根列表与 PATH 分开传递，后续可注入测试值。

**[L76–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L76-L97)**　`DefaultRoots::for_target` 按传入 target 选择平台。Windows 之外一律走 Linux 规则。这个选择可以在其他系统测，但读取文件的主机文件系统仍是现实约束。

**[L98–123](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L98-L123)**　`root_candidates` 取进程变量快照，`root_candidates_from_env` 接受注入的键值对。只有键需要先变成 String。Linux 分支还要求根值可转字符串，保留空项和重复项，最后接两处默认根。

**[L124–147](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L124-L147)**　Windows 先读取显式根并跳过真空串，再按变量名里的版本数字降序加入非空 CUDA_PATH_V 项，随后扫描默认安装位置，按首次出现去重。这里的非空检查没有做 trim，也没有要求显式根必须绝对。

**[L148–163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L148-L163)**　`env_value` 按字符串完全相等取第一个值，`push_if_not_empty` 保留非空 OS 字符串。与下面 DLL 前缀的大小写策略区分。

**[L164–199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L164-L199)**　`windows_default_roots` 委托 `versioned_cuda_roots` 扫描目录，读取失败返回空向量。只接纳可解析版本的目录，先比数值版本，再用小写名和路径打破平局。13.10 会排在 13.9 之前。

**[L200–223](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L200-L223)**　`windows_runtime_library_candidates` 先遍历每个根对应的库目录，再遍历 PATH 目录。版本高低只在一个搜索目录内部排序，后面目录里的更高版本不会越过显式优先级。

**[L224–240](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L224-L240)**　`windows_runtime_search_dirs` 取 PATH，`windows_path_dirs` 用系统规则拆分，只收绝对项并去重。空串、点和普通相对项不会因为工作目录不同而引入额外 DLL 路径。

**[L241–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L241-L269)**　`versioned_windows_dlls` 读取实际普通文件，忽略读取失败项和目录名伪装成 DLL 的目录，按数值版本降序，再以名字和完整路径稳定排序。

**[L270–289](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L270-L289)**　`compare_cuda_path_version_vars` 提取变量名里的数值段。`cuda_version_parts` 则要求目录名以 v 或 V 开头、每个点分段能解析成 u32。这两种解析规则宽严不同。

**[L290–306](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L290-L306)**　`windows_dll_version` 通过 get 与 checked_sub 避免在多字节字符中间或过短处直接切割，大小写不敏感地匹配前缀与 .dll，再交给数字段提取。

**[L307–324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L307-L324)**　`numeric_version_parts` 按任何非 ASCII 数字分割，丢空项，要求至少一段且不超 u32。它容许多种分隔符。`is_windows_target` 只检查三元组中有无 windows。

**[L325–336](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L325-L336)**　`dedup` 按 PathBuf 相等保留第一个，用小向量线性查找。最坏比较次数呈平方增长，换来明确的优先级和很少的辅助结构。没有做路径规范化或比较文件身份。

**[L337–359](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L337-L359)**　`libnvvm_dll_candidates_from_roots` 在 Windows 对每个根先查 nvvm/bin/x64，再查 nvvm/bin。其他平台只拼 nvvm/lib64 下固定库名。

**[L360–377](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L360-L377)**　`nvjitlink_dll_candidates_from_roots` 在 Windows 改查 bin/x64 和 bin，在 Linux 每根先 lib64 再 lib。库名与上一个函数的相对结构不能混用。

**[L378–396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L378-L396)**　`libdevice_candidates_from_roots` 在两平台拼同一 bitcode 相对路径。`toolkit_executable_filename` 仅在 Windows 且没有扩展名时补 .exe，显式传入的扩展名原样保留。

**[L397–429](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L397-L429)**　`toolkit_executable_candidates_from_roots_and_path` 先排绝对 PATH 目录，再排 toolkit 根。Windows 每个根先 bin 再 bin/x64，Linux 只加 bin。最后整体去重。只改安装根未必能改变 ptxas 的首选。

**[L430–491](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L430-L491)**　Linux 测试逐项比对三种环境快照，包含空值、重复和不应引入的 Windows 版本变量。还验证两个动态库与 bitcode 的完整候选顺序。

**[L492–506](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L492-L506)**　Windows PATH 用例把空串、点、相对项和重复绝对项放在一起，只保留一个绝对目录。

**[L507–529](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L507-L529)**　库优先级测试刻意给 PATH 里的假文件更大版本 999。显式根里 130 仍排在它前面，证明排序不是对所有文件全局选最大值。

**[L530–557](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L530-L557)**　Windows 专属用例在子进程里检查两种 DLL。要求首项来自显式根、最后一项来自受控 PATH，并排除测试工作目录内的候选。

**[L558–611](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L558-L611)**　父进程创建空文件夹具，子进程只运行当前精确用例并使用隔离环境。清除继承的 CUDA_ 项后重新加标记和显式根。隔离进程避免修改测试线程共享环境。结束后检查退出码和诊断。

**[L612–641](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L612-L641)**　`unique_temp_dir` 组合时间与进程号。根扫描测试同时放入不可解析目录和伪装高版本的普通文件，验证数值顺序与目录过滤。

**[L642–671](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L642-L671)**　Windows 默认根不继承 Linux 目录。版本变量用 13_9 对比 13_10，防止按字典顺序造成版本逆转。

**[L672–685](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L672-L685)**　畸形 DLL 名测试包括多字节字符、缺失扩展名、无数值以及超过 u32。要求返回 None，不允许 panic。

**[L686–728](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L686-L728)**　目录夹具测试把大小写变化、数字排序、错误前缀与同名目录放在一起。只有预期三个文件入选，130_10 在 130_9 前面。

**[L729–765](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L729-L765)**　只配置 CUDA_PATH 时它应排首位。两种显式根同时存在时，即使输入先列 CUDA_PATH，CUDA_TOOLKIT_PATH 也优先。

**[L766–779](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L766-L779)**　带空格的根仍能正确拼出 libdevice。路径拼接与通过 shell 拆字符串有不同风险。

**[L780–831](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L780-L831)**　Windows 命令测试验证 PATH 优先、相对项排除、bin 在 bin/x64 之前及 exe 补全。第二个测试传入 nvcc.exe，避免重复加后缀。

**[L832–860](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L832-L860)**　Linux 命令保持裸名。配置根目录与 PATH 重叠时只保留首次出现项。这里测试的是路径集合和顺序，没有启动这些候选工具。

</details>

<details>
<summary>按函数名查定义（42 项）</summary>

## 直接查定义

[`libnvvm_dll_candidates` L41](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L41-L43) · [`nvjitlink_dll_candidates` L49](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L49-L51) · [`libdevice_candidates` L57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L57-L59) · [`toolkit_executable_candidates` L67](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L67-L74) · [`DefaultRoots::for_target` L89](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L89-L95) · [`root_candidates` L100](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L100-L102) · [`root_candidates_from_env` L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L106-L146) · [`env_value` L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L150-L154) · [`push_if_not_empty` L158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L158-L162) · [`windows_default_roots` L166](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L166-L169) · [`versioned_cuda_roots` L173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L173-L198) · [`windows_runtime_library_candidates` L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L202-L222) · [`windows_runtime_search_dirs` L226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L226-L228) · [`windows_path_dirs` L232](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L232-L239) · [`versioned_windows_dlls` L243](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L243-L268) · [`compare_cuda_path_version_vars` L272](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L272-L274) · [`cuda_version_parts` L278](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L278-L288) · [`windows_dll_version` L292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L292-L305) · [`numeric_version_parts` L309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L309-L317) · [`is_windows_target` L321](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L321-L323) · [`dedup` L327](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L327-L335) · [`libnvvm_dll_candidates_from_roots` L339](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L339-L358) · [`nvjitlink_dll_candidates_from_roots` L362](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L362-L376) · [`libdevice_candidates_from_roots` L380](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L380-L385) · [`toolkit_executable_filename` L389](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L389-L395) · [`toolkit_executable_candidates_from_roots_and_path` L399](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L399-L428) · [`tests::linux_candidates_match_upstream_in_order` L438](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L438-L490) · [`tests::windows_path_does_not_add_the_current_directory` L493](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L493-L505) · [`tests::windows_toolkit_candidates_precede_path_candidates` L508](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L508-L528) · [`tests::windows_runtime_scan_excludes_cwd_dlls` L532](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L532-L610) · [`tests::unique_temp_dir` L612](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L612-L618) · [`tests::windows_default_roots_are_discovered_in_numeric_order` L621](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L621-L640) · [`tests::windows_targets_do_not_inherit_linux_default_roots` L643](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L643-L650) · [`tests::versioned_cuda_path_variables_are_sorted_numerically` L653](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L653-L670) · [`tests::windows_dll_scan_rejects_malformed_names_without_panicking` L673](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L673-L684) · [`tests::windows_dll_scan_is_case_insensitive_and_numeric` L687](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L687-L727) · [`tests::cuda_path_only_is_first_root` L730](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L730-L738) · [`tests::cuda_toolkit_path_precedes_cuda_path` L741](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L741-L764) · [`tests::spaces_in_cuda_root_are_preserved` L767](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L767-L778) · [`tests::windows_executable_candidates_append_exe_and_exclude_relative_path_entries` L781](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L781-L811) · [`tests::windows_executable_candidates_preserve_explicit_exe_extension` L814](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L814-L830) · [`tests::linux_executable_candidates_keep_bare_name_and_exclude_relative_path_entries` L833](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs#L833-L859)

</details>
