# libnvvm-sys · 把动态库寿命和每次编译分开管理

[逐段目录](../../README.md) · [`cuda-oxide/crates/libnvvm-sys/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs) · 1276 行 · 39 段 · 55 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md)

多次编译可以复用动态库句柄。每个程序实例单独拥有编译状态，销毁时还需要原来的库。　[L184–192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L184-L192)

<details>
<summary>逐段核对原文（39 段）</summary>

从 [调用方](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs#L113-L145) 反推本库只需解决三件事。把一个可用的库表示为一张仍然有效的函数表。把一轮编译的可变状态装进单独的 Program。让需要缓存的人有办法确认自己装入的文件。这里两套 Windows 工具的实际表现见[读回与验证器对照](../../link-lab.md)。

## 按源码顺序

**[L1–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1-L44)**　运行时查找 libNVVM，构建这层 Rust 绑定不要求用 bindgen 在本机读取工具头。模块文档列出显式覆盖、工具链搜索和 Linux 动态加载名。示例先持库再持程序，编译选项决定 PTX 或 LTOIR。

**[L45–71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L45-L71)**　系统相关导入都用 cfg 隔离。架构复用 cuda-target-spec。NvvmIrVersion 分两个主次版本对，分别描述 IR 和调试元数据，不能只用工具包目录名代替。

**[L72–95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L72-L95)**　NvvmProgram 用透明包装隔离裸指针。返回码来自可升级的外部库，NvvmResult 用 c_int 包装，只给已知数字命名，未来新增数值也有合法表示。

**[L96–124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L96-L124)**　NvvmError 先分库找不到与库已打开但少函数。后一类保留动态加载器的 source，能区分安装路径问题和接口版本不匹配。

**[L125–150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L125-L150)**　Call 包含调用名、实际整数码、可选日志。libdevice 单独有文件搜索错误，因为动态库成功装入也可能缺 bitcode 文件。

**[L151–183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L151-L183)**　LibNvvm 将 Library、可选的已打开文件和身份、所有函数指针放在同一对象。程序的建销、模块、校验、编译、结果与日志都要求符号存在。仅 LLVM 版本查询允许缺失。

**[L184–192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L184-L192)**　这里手写 Send 和 Sync 的依据是可共享库句柄与独立的程序状态。单次 Program 持裸句柄，不让多个线程把同一个可变编译会话随意传来传去。

**[L193–219](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L193-L219)**　resolve 从目标字段推断函数指针的确切类型。把 Symbol 移成原始值后，库的存活由外层结构承担，类型与 C ABI 匹配靠这里的声明。resolve_optional 把不存在转成 None。

**[L220–244](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L220-L244)**　load 与 load_for_cache 共用加载路径，后者请求保留来源文件并且预期调用者持续持有。进程级固定发生在上层，单调这个函数不会自动为所有调用共用一个 Rust 实例。

**[L245–265](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L245-L265)**　load_from_root 直接拼 nvvm/lib64/libnvvm.so。即便 Windows 安装中有 DLL，这个按根加载的入口也不会替换成 DLL 名。load_inner 走一般候选列表并保留顺序诊断。

**[L266–294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L266-L294)**　from_opened 在同一个库上解析所有函数。nvvmLLVMVersion 例外。任一必需符号缺失就返回错误，这里不会退回去继续试后续候选。

**[L295–322](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L295-L322)**　loaded_file_if_unchanged 要求既有身份又有打开文件并且仍能对上。普通 load 没有这份凭据。version 用两个整数返回一次调用结果，不能据此反推出完整 Toolkit 版本。

**[L323–366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L323-L366)**　ir_version 读取四个整数。llvm_version 需要把架构渲染为 compute 名再构成 CString。查不到函数返回 Ok(None)，函数存在但调用失败则保留错误。

**[L367–396](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L367-L396)**　Program<'a> 同时持有程序句柄和对来源库的借用。借用保证库连同析构函数指针至少活到程序销毁。new 以空句柄接收 C 输出，在状态成功后才包装。

**[L397–420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L397-L420)**　add_module 以数据指针和显式长度传 IR 或 bitcode。名称是诊断标签，可以和实际路径无关。底层 CString 构造遇到内部 NUL 会 panic，上层因此提前调用 validate_name。

**[L421–435](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L421-L435)**　verify 把选项转换成拥有所有权的 CString 向量，再从中取指针向量，两个容器都活到函数返回。结果取自 nvvmVerifyProgram，和下一方法没有隐式先后关系。

**[L436–461](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L436-L461)**　compile 用同一方式构建选项数组。真实编译失败尽量取回程序日志。这里的选项不自动验证目标与调用者所期待的输出种类。

**[L462–474](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L462-L474)**　编译成功再询长度，分配对应字节向量并让库写入。镜像保持原始形式，和下方只为打印而做 UTF-8 容错的诊断走不同路径。

**[L475–504](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L475-L504)**　try_log 在查询失败或只有终止符时返回 None，读取成功最多剥一个尾零。Drop 通过原库的 destroy 销毁句柄，即使上层在中途返回错误也会走到。

**[L505–536](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L505-L536)**　check 先验成功状态，出错时优先采用程序日志。没有日志才由 error_string 查错误码对应的静态文本，空指针继续返回 None，正常文本复制为 Rust String。

**[L537–574](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L537-L574)**　用 C 布局表示 Win32 时间与文件信息。windows_file_identity 在系统调用成功后才从 MaybeUninit 取值，用两个 32 位字段拼文件索引，同时留卷序号。

**[L575–616](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L575-L616)**　LibraryFileIdentity::capture_file 除通用的长度和修改时间，还采 Unix 设备、inode、ctime 或 Windows 卷号与文件索引。该进程内身份比跨进程 [ToolFileIdentity](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/src/provenance.rs#L39-L54) 在 Windows 多两个证据。

**[L617–654](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L617-L654)**　matches_file 对保留文件复查。测试专用 matches_path 重新打开指定路径。OpenedLibrary 把库与可缺身份一起交给上层。LibraryCandidate 类型区分明确路径与交给系统搜索的名字。

**[L655–693](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L655-L693)**　open_library 在 Windows 用 var_os 保留路径字符，再取共享发现库给出的候选。open_library_from_candidates 对每次尝试做记录，遇到可打开的第一个就停。单靠加载名成功时没有文件凭据。

**[L694–751](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L694-L751)**　library_candidates 将显式 LIBNVVM_PATH 放头部。Windows 缓存模式先添加已发现的路径，后面的平台分支用 push_candidate_once 去重。非 Windows 允许重复并追加三个 soname。target_triple_hint 只在两个平台提示间选。

**[L752–793](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L752-L793)**　声明两个 Win32 函数。windows_module_path 从 256 个 UTF-16 单元开始尝试，缓冲不足就倍增，最大 32768，失败返回 None。复制结果要按返回长度截断。

**[L794–817](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L794-L817)**　open_windows_library 只按规定搜索集合解决 DLL 的依赖。取出原始模块句柄后立刻恢复唯一拥有者，再用句柄查询实际路径。查询失败时仍有对象负责释放。

**[L818–844](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L818-L844)**　Linux 缓存模式尝试先打开普通文件，再用 /proc/self/fd 加载对应对象，避免同路径已有旧版本留在加载器缓存里。装载完还会复查原句柄。

**[L845–871](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L845-L871)**　Windows 先记录文件身份，装入库后按模块报告的路径重开，比较重开文件与原句柄。都匹配才传出身份。对不上仍可得到库，但不能据此开展精确的缓存复用。

**[L872–884](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L872-L884)**　其他普通按路径加载只交出库。单有路径无法保证动态加载器返回的映射与该路径当前指向的文件一致。

**[L885–917](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L885-L917)**　find_libdevice 先看 CUDA_OXIDE_LIBDEVICE，再看工具链候选。一般分支实际调用 exists，路径存在不等于内容能读取。上层读取失败还要单独处理。

**[L918–952](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L918-L952)**　find_libdevice_in_root 只看一个确定位置并要求 is_file。find_libdevice_with 可注入判定函数，先试覆盖值再按顺序遍历。失败清单来自循环里的候选，失效的覆盖值本身没有追加进去。

**[L953–1000](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L953-L1000)**　需要实际安装的 Windows 测试验证最后一个成功候选既匹配路径又匹配已打开的句柄。Linux 候选测试要求覆盖和重复根都保留。candidate_descriptions 供顺序检查使用。

**[L1001–1062](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1001-L1062)**　分别确认直接覆盖在首位、Windows 直接使用完整 DLL 路径、Linux 还留版本回退名、精确缓存优先用已发现路径。Windows 另用系统 version.dll 独立检查保留能力。

**[L1063–1124](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1063-L1124)**　Linux 用 cc 现场编两个同名探针库，让函数分别返回 1、2。第一个映射存活时替换路径，再以精确模式加载，要求新旧调用各返回原值并对比保留文件字节。

**[L1125–1172](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1125-L1172)**　文件层测试没有依赖真实的动态库。打开，再替换路径，断言旧身份已经和重开路径不符，Unix 还分别比较设备及 inode。与前一个动态调用用例覆盖不同阶段。

**[L1173–1194](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1173-L1194)**　未来返回码用 c_int::MAX 检查原数值仍可取。真实工具用例要求可辨认的文件与 IR 版本，若能问出 compute_86 的 LLVM 版本则要求 7。

**[L1195–1215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1195-L1215)**　最小旧式 IR 使用带类型的函数指针和 kernel 注解。调用的是 verify，没有据此验证目标代码、LTO 入口保留或设备执行。

**[L1216–1276](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1216-L1276)**　find_libdevice 的三个用例分别断定显式文件优先、两个候选同时存在取第一个、全部缺失时清单顺序和配置提示完整。通过自定义 exists 模拟环境，无需修改进程变量。

</details>

<details>
<summary>按函数名查定义（55 项）</summary>

## 直接查定义

[`resolve` L205](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L205-L212) · [`resolve_optional` L215](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L215-L218) · [`LibNvvm::load` L228](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L228-L230) · [`LibNvvm::load_for_cache` L241](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L241-L243) · [`LibNvvm::load_from_root` L248](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L248-L254) · [`LibNvvm::load_inner` L256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L256-L264) · [`LibNvvm::from_opened` L266](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L266-L293) · [`LibNvvm::loaded_file_if_unchanged` L304](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L304-L308) · [`LibNvvm::version` L315](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L315-L321) · [`LibNvvm::ir_version` L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L324-L344) · [`LibNvvm::llvm_version` L354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L354-L364) · [`Program<'a>::new` L390](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L390-L395) · [`Program<'a>::add_module` L407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L407-L419) · [`Program<'a>::verify` L423](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L423-L434) · [`Program<'a>::compile` L450](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L450-L473) · [`Program<'a>::try_log` L477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L477-L494) · [`Drop for Program<'_>::drop` L498](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L498-L502) · [`check` L509](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L509-L523) · [`error_string` L525](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L525-L535) · [`windows_file_identity` L560](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L560-L573) · [`LibraryFileIdentity::capture_file` L592](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L592-L615) · [`LibraryFileIdentity::matches_file` L617](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L617-L619) · [`LibraryFileIdentity::matches_path` L622](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L622-L629) · [`LibraryCandidate::description` L647](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L647-L652) · [`open_library` L655](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L655-L663) · [`open_library_from_candidates` L665](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L665-L692) · [`library_candidates` L694](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L694-L712) · [`platform_library_candidates` L715](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L715-L722) · [`platform_library_candidates` L725](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L725-L736) · [`push_candidate_once` L738](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L738-L742) · [`target_triple_hint` L744](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L744-L750) · [`extern::get_file_information_by_handle` L756](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L756-L759) · [`extern::get_module_file_name_w` L762](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L762) · [`windows_module_path` L766](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L766-L792) · [`open_windows_library` L795](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L795-L816) · [`open_library_path` L818](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L818-L883) · [`find_libdevice` L904](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L904-L916) · [`find_libdevice_in_root` L920](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L920-L929) · [`find_libdevice_with` L931](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L931-L951) · [`tests::installed_toolkit_reports_loaded_file` L960](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L960-L975) · [`tests::linux_candidate_order_preserves_repeated_roots_and_override` L979](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L979-L988) · [`tests::candidate_descriptions` L990](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L990-L999) · [`tests::direct_override_is_first_candidate` L1002](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1002-L1011) · [`tests::windows_candidates_use_discovered_paths_directly` L1015](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1015-L1026) · [`tests::linux_candidates_preserve_loader_names_and_toolkit_path` L1030](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1030-L1042) · [`tests::cache_candidates_prefer_exact_toolkit_path` L1045](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1045-L1050) · [`tests::windows_cache_loader_retains_loaded_module_file` L1054](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1054-L1061) · [`tests::compile_probe_library` L1064](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1064-L1078) · [`tests::cache_loader_uses_replacement_inode_even_when_path_is_already_loaded` L1082](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1082-L1123) · [`tests::open_descriptor_remains_bound_to_replaced_inode` L1126](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1126-L1171) · [`tests::nvvm_result_representation_accepts_cancelled_and_future_codes` L1174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1174-L1179) · [`tests::live_version_queries_and_legacy_verifier` L1183](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1183-L1214) · [`tests::find_libdevice_honors_explicit_override_file` L1217](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1217-L1227) · [`tests::find_libdevice_probes_roots_in_order` L1230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1230-L1249) · [`tests::find_libdevice_failure_lists_every_probed_path` L1252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/libnvvm-sys/src/lib.rs#L1252-L1275)

</details>
