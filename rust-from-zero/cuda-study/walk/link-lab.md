# 链接成功后还要问哪三件事

[导图 G](../map/G.md) · [关键类型与调用者](../map/types.md#g) · [本轮实测目录](checks.md) · [逐段读打包实现](packages/oxide-artifacts/README.md) · [逐段读设备编译](packages/cuda-artifact-finalizer/README.md)

沿一段 GPU 代码走到运行时，会遇到两个链接器和一次实际计算。先问主机最终文件里还有没有设备包。接着问设备链接是否保留了要调的入口。最后问设备真正算出的结果是否符合预期。下面每个实验都只改变一个环节，并给出能推翻直觉的输入。

在离线导图中，选“指令与链接 → 代码怎样进入驱动？”后点 G22、G23、G25、G24 就能试不同组合。数字全部来自本地实验。

## 主机能链接，为什么没有设备包

实验在 Windows x64，用 MSVC 链接器 14.52.37029 和 14.30.30715 各做两轮。每轮交叉 5 种对象、3 种取法、5 种符号需求，共 75 次链接。四轮的每种组合，结果类别与成功后的文件长度都相同。每轮有 25 份文件读到一包，10 份文件读到零包，40 次因刻意缺少符号而报 LNK2019 和 LNK1120。没有运行生成的主机可执行文件。

每格三个字符依次是直链 `.obj`、普通 `.lib`、`/WHOLEARCHIVE`。数字是解析出的包数，× 表示主机链接失败。目标锚为 `target_anchor`，旧锚为 `legacy_anchor`。这里的“设备名”是主机侧刻意引用的 `device_fn`，用来测试符号回退。

| 对象 | 无引用 | 目标锚 | 旧锚 | 设备名 | 目标锚和设备名 |
| --- | :---: | :---: | :---: | :---: | :---: |
| 只有包 | 101 | ××× | ××× | ××× | ××× |
| 包和目标锚 | 101 | 111 | ××× | ××× | ××× |
| 包、目标锚与旧锚 | 101 | 111 | 111 | ××× | ××× |
| 只有旧锚 | 000 | ××× | 000 | ××× | ××× |
| 包、目标锚与设备名回退 | 101 | 111 | ××× | 1×1 | 111 |

- 看第二行的头两格。包在归档里，有没有引用决定本例是否取出对应成员。文件长度从 1536 增到 2560 B。对读出的每个包都检查了包名、目标 `sm_120a`、入口 `mark` 的种类及原始 PTX。
- 第四行是刻意只含 `.oxlink` 的兼容占位对象。即使链接通过、文件同为 2560 B，`.oxart` 也可能根本不存在。按字节数猜测设备代码是否随主机程序发布不可靠。
- 最后一行比较右面两格。普通归档下只引用设备名会失败，连同强锚一起引用就通过。`/alternatename` 在成员的 `.drectve` 里。先让链接器看见这个成员，规则才有机会参与。这里验证了回退能解决主机侧符号，没把回退地址当成可在主机调用的设备函数。
- 本例固定 `/OPT:REF` 并禁用增量链接。其他链接器、符号可见性及归档策略须另测。

### 从 192 字节读出内部协议

对单份 `probe`，包名 5 B、目标 7 B。下面的偏移以包首为零，右端不含。改变收缩与调试策略不改变这些位置。

| 区间 | 内容 | 怎么得到 |
| --- | --- | --- |
| [0, 32) | 固定头 | 版本在偏移 8，策略字节从 24 起 |
| [32, 44) | 包名与目标 | 32 + 5 + 7 |
| [44, 92) | 载荷与符号表 | 两个 24 B 记录 |
| [92, 104) | mark.ptx 与填充 | 8 字节的名字写完后对齐到 104 |
| [104, 184) | PTX 与填充 | 78 字节原文，补 2 字节 |
| [184, 192) | mark 与填充 | 4 字节的符号名，补 4 字节 |

按“无调试、保留行号、完整调试”排列，允许收缩的标志依次为 0、2、4，关闭时为 1、3、5。只有零标志的包使用版本 1。单独的选项文本对“无调试”两种情形都使用 v1。版本号要和所描述的格式一起读。六种策略都验证了二进制解析和独立文本往返。

## 设备链接返回有效 ELF，为什么找不到 kernel

从仓库的最小 NVVM IR 取同一段定义。保留 kernel 注解，第二组只删 `@llvm.used` 那一行，传入 libNVVM 编成 LTOIR。分别用空清单链接成 PTX 和 cubin，再换成要求找到 `kernel` 的清单独立链接。输入目标固定 `sm_86`，只编译和清点，未在这台 GPU 上加载这些镜像。

| CUDA | 保留引用 | LTOIR 字节 | PTX 字节 | cubin 字节 | PTX 与 cubin 各有几个入口 | 显式要求 kernel |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| 13.0 | 有 | 1752 | 259 | 2984 | 1 | 通过 |
| 13.0 | 无 | 1636 | 202 | 1464 | 0 | MissingKernels |
| 12.8 | 有 | 1752 | 259 | 2600 | 1 | 通过 |
| 12.8 | 无 | 1636 | 202 | 960 | 0 | MissingKernels |

两种配置产出的 cubin 都通过仓库的 `is_valid_cubin`。删引用后，传空清单仍然能返回镜像。再要求 `kernel`，两种格式都返回 `MissingKernels`，已找到 0 个。**可达性、可启动入口标志、产物结构**有不同的判据。到达最终使用者之前，至少要用自己的需求清单验收一次。独立 ptxas 的 API 不收这份清单，下面的程序在拿到 cubin 后自己调用检查函数。

## 哪条指令决定最后的舍入

设备为 RTX 5070 Laptop GPU，驱动 621.24。主机送入三个精确的 f32 参数，内核以一个线程写回一个 f32。输入乘积为 `(1 + 2⁻¹³)(1 − 2⁻¹³) = 1 − 2⁻²⁶`。若先按最近值舍入为 f32，1 与它下面的相邻值相差 2⁻²⁴，乘积更靠近 1，之后再减 1 就是正零。若乘加一起完成，精确差值 −2⁻²⁶ 可以表示，写回位型为 `0xb2800000`。

两套工具分别读同一份 PTX 8.7，目标 `sm_120a`。每种工具包版本都测 3 种写法 × 2 个开关值 × 2 条路径，两轮得到完全相同的打印记录。下表汇总两版一致的关键指令及 GPU 回读值。关闭一栏传给独立工具的是 `--fmad=false`，传给链接库的是 `-fma=0`。

| PTX 写法 | 收缩开关 | ptxas | nvJitLink 的 PTX 输入路径 |
| --- | --- | --- | --- |
| `mul.f32 后接 add.f32` | 关闭 | `UFMUL + FADD`，+0 | `FFMA`，−2⁻²⁶ |
| `mul.f32 后接 add.f32` | 允许 | `FFMA`，−2⁻²⁶ | `FFMA`，−2⁻²⁶ |
| `mul.rn.f32 后接 add.rn.f32` | 关闭 | `UFMUL + FADD`，+0 | `UFMUL + FADD`，+0 |
| `mul.rn.f32 后接 add.rn.f32` | 允许 | `UFMUL + FADD`，+0 | `UFMUL + FADD`，+0 |
| `fma.rn.f32` | 关闭 | `FFMA`，−2⁻²⁶ | `FFMA`，−2⁻²⁶ |
| `fma.rn.f32` | 允许 | `FFMA`，−2⁻²⁶ | `FFMA`，−2⁻²⁶ |

这里有两个对照。显式分步舍入时，两边都留下两条指令。显式融合时，两边都保留融合乘加。差异集中在**普通乘加且请求关闭收缩**这一格。没有据此推断 LTOIR 路径或其他 GPU、优化级别、工具版本的行为。若数值契约依赖舍入点，检查选项传递后，还要检查最终机器指令和有区分力的数值样例。

同一种写法内切换开关，nvJitLink 两份完整 cubin 字节相同。ptxas 的两份字节不同，哪怕分步和显式融合两种对照中，关键指令和结果仍然相同。仅比较镜像是否逐字相等，无法解释数值语义。两个版本另各用 CUDA 13.0 的 Compute Sanitizer 跑一遍全部 12 项实机计算，`memcheck` 均报告 0 个错误。

### 怎样确认工具来源

仅在新进程切换 `CUDA_TOOLKIT_PATH`，PATH 原样保留 CUDA 13.0。两个工具包的 ptxas 版本字符串分别为 V13.0.88、V12.8.61。运行程序输出库报告的文件摘要，再与独立读盘的 `Get-FileHash` 比较。libNVVM、libdevice、nvJitLink、ptxas 四项在各自版本下全部相符。下表为 SHA-256 的前 12 位，核对时使用全部 64 位。

| CUDA | libNVVM | libdevice | nvJitLink | ptxas |
| --- | --- | --- | --- | --- |
| 13.0 | `9cf585a5fb99` | `9b9aa33c257f` | `5f43ade412d5` | `dab94ea9ce31` |
| 12.8 | `52f1d6bcd4bc` | `ac34941fb4c4` | `4bc81414f0c9` | `882bdaf61218` |

注意仓库有两套可执行文件发现逻辑。之前测试 [cuda-toolkit-discovery](packages/cuda-toolkit-discovery/README.md) 的一般接口时，PATH 里的程序先被选中。这次走 [PtxAssembler 的候选实现](packages/cuda-artifact-finalizer/205-ptx.rs.md)，先看明确覆盖，再检查工具包根目录，最后才是 PATH。观测其中一套无法断言另一套选了哪个可执行文件。

## 为什么不在每次编译前强制 verify

[编译策略](packages/cuda-artifact-finalizer/202-nvvm.rs.md)选择用实际编译结果判断能否接受一段 IR。[低层库](packages/libnvvm-sys/README.md)中还暴露了单独的 `verify`。把两者串联，能不能更稳妥？

先取仓库里对同一位置进行 `load atomic` 的样本，限定 `syncscope("device") acquire`。制作只移除原子性和作用域的普通加载，再为两边分别加上 `@llvm.used`、第二个目标地址参数以及把读数写到这个地址的指令。原样本里没有消费读出的值，单凭它编译通过，无法判断最终会不会真的执行读操作。因此只对明确保留入口和写回的两个版本执行 GPU 试验。

每一格的验证和编译使用全新、相互独立的 Program，都先加入同一版本的 libdevice。基础版只给架构。LTO 版另加 `-gen-lto` 和 `-fma=1`。旧式空核选 compute_86，其余均为 compute_120a。总计 2 个版本 × 5 组输入 × 2 种选项 × 2 个 API，共 40 次调用，运行两轮结果相同。

| 工具包 | 输入 | verify 基础版 | verify LTO 版 | compile 基础版字节 | compile LTO 版字节 |
| --- | --- | --- | --- | ---: | ---: |
| 13.0 | 旧式空入口 | 通过 | 通过 | 259 | 1752 |
| 13.0 | 普通读 | 通过 | 通过 | 303 | 2184 |
| 13.0 | 原子读 | 错误 6 | 错误 6 | 303 | 2208 |
| 13.0 | 普通读并写回 | 通过 | 通过 | 586 | 2312 |
| 13.0 | 原子读并写回 | 错误 6 | 错误 6 | 598 | 2328 |
| 12.8 | 旧式空入口 | 通过 | 通过 | 259 | 1752 |
| 12.8 | 普通读 | 通过 | 通过 | 289 | 2200 |
| 12.8 | 原子读 | 通过 | 通过 | 289 | 2224 |
| 12.8 | 普通读并写回 | 通过 | 通过 | 558 | 2328 |
| 12.8 | 原子读并写回 | 通过 | 通过 | 570 | 2344 |

13.0 的两组原子读中，验证日志都指向这条 load，错误码为 6。去掉原子限定，验证通过。只改变是否要求 LTO 没有消除差异。若强制 verify 先通过，当前 13.0 的两组原子读都会止步于此。

把写回版交回仓库的完整 Finalizer，要求链接结果包含 `kernel`。一次输出 PTX 供查阅，另一次独立输出 cubin 反汇编并启动。每轮一个线程，输入 37，独立输出初值 −1。

| 工具包 | 写回版 | PTX 中取值 | cubin 的相关指令 | cubin 字节 | 读回 |
| --- | --- | --- | --- | ---: | ---: |
| 13.0 | 普通读并写回 | `ld.global.u32` | `LDG.E` | 5176 | 37 |
| 13.0 | 原子读并写回 | `ld.acquire.gpu.global.u32` | `LDG.E.STRONG.GPU + CCTL.IVALL` | 5336 | 37 |
| 12.8 | 普通读并写回 | `ld.global.u32` | `LDG.E` | 4976 | 37 |
| 12.8 | 原子读并写回 | `ld.acquire.sys.global.u32` | `LDG.E.STRONG.SYS + CCTL.IVALL` | 5136 | 37 |

两版都读回了 37，且对应 memcheck 为 0 个错误。12.8 的输出作用域写成 sys，13.0 写成 gpu。反汇编上也观察到 SYS 与 GPU 的差别。这里只确认具体工具、目标与输入下的生成结果和一次单线程读写。**单线程相等无法验证另一线程在何时看见某次写入。** 此处的 PTX 和 cubin 分别链接，不能把其中一份称为另一份的实际中间文件。

两套安装的 LibNvvm::version 均为 (2, 0)，ir_version 均报告 IR 2.0、调试 3.2，可选 llvm_version 查询都得到 None。load_for_cache 可以取得已验证句柄，普通 load 没有。另试了明确给工具链根目录的 load_from_root，两者都失败。这个快照[直接拼接了 Linux 的 .so 位置](packages/libnvvm-sys/README.md)，用于 Windows 时要注意它和一般的自动发现不等价。

## 有四个同名文件，加载器最终执行了哪一个

[文件加载路径](packages/cuda-host/359-ltoir.rs.md)和[内嵌包加载路径](packages/cuda-host/353-embedded.rs.md)的优先级不同。这里直接调用 `load_kernel_module`，只测文件加载。四个同名文件使用同一个入口 `kernel`、同一份单参数签名，向一个 u32 写入互不相同的值。保留哪些文件，另外有没有单行 `.target`，构成 32 种条件。临时文件分开存放，未让新生成的同名文件改变下一例的条件。

| 可选文件 | 内容 | 选中时的写回值 | 每轮选中数 |
| --- | --- | ---: | ---: |
| .ll | 针对 sm_86 的旧式 NVVM IR，保留入口并写值 | 11 | 12 |
| .ltoir | 同一模板由 libNVVM 预编译 | 22 | 6 |
| .cubin | 本机 sm_120a 的机器码 | 33 | 1 |
| .ptx | 本机 sm_120a 的 PTX | 44 | 8 |
| NoArtifact | 在入口装载之前停止 | 没有启动 | 5 |

单行目标存在时写 `sm_86`，没有时只为旧 IR 提供进程级显式来源 `CUDA_OXIDE_TARGET=sm_86`。上下文从实际设备查询到 12.0。IR 两条路径以原目标生成 PTX，再由当前 GPU 的驱动 JIT。这里没有执行 sm_86 cubin。加入 IR 时也加入了列有 kernel 的 `.kernels`。输出预填 91，报告中用数字 0 编码主机的 NoArtifact，实际内核没有返回过 0。

下表每格是去掉和保留 `.target` 的实测结果。即使 PTX 与 cubin 都能单独工作，一份表明当前应使用 IR 的记录也会让加载器在找不到 IR 时拒绝回退。

| 同时放入的文件 | 没有目标记录 | 有目标记录 |
| --- | --- | --- |
| 无 | NoArtifact | NoArtifact |
| .ll | 11 · NVVM IR | 11 · NVVM IR |
| .ltoir | 22 · LTOIR | 22 · LTOIR |
| .ll, .ltoir | 11 · NVVM IR | 11 · NVVM IR |
| .cubin | 33 · cubin | NoArtifact |
| .ll, .cubin | 11 · NVVM IR | 11 · NVVM IR |
| .ltoir, .cubin | 22 · LTOIR | 22 · LTOIR |
| .ll, .ltoir, .cubin | 11 · NVVM IR | 11 · NVVM IR |
| .ptx | 44 · PTX | NoArtifact |
| .ll, .ptx | 44 · PTX | 11 · NVVM IR |
| .ltoir, .ptx | 44 · PTX | 22 · LTOIR |
| .ll, .ltoir, .ptx | 44 · PTX | 11 · NVVM IR |
| .cubin, .ptx | 44 · PTX | NoArtifact |
| .ll, .cubin, .ptx | 44 · PTX | 11 · NVVM IR |
| .ltoir, .cubin, .ptx | 44 · PTX | 22 · LTOIR |
| .ll, .ltoir, .cubin, .ptx | 44 · PTX | 11 · NVVM IR |

Windows 两个工具包分别在新目录里做两轮，每轮 27 次真实启动，5 次拒绝，所有选择一致。另各经 memcheck 运行一轮，0 个错误。没有报告计时或以此推断编译速度。

### 为什么同一命令第二次才失败

继续用手工提供的旧式 `.ll`，起始目录没有 `.target`。在 `build_cubin_from_ll` 中显式传 `sm_86`，只检查编译与链接的产物，目标是观察写入元数据的副作用。选项文件由 `ArtifactCompileOptions` 生成，清单用 `expected_kernels_sidecar_text` 生成。

| 初始有 .options | 初始有 .kernels | 首次 | 生成的 .target | 原样再做一次 |
| --- | --- | --- | --- | --- |
| 否 | 否 | 成功 | 仅 sm_86 | 成功 |
| 否 | 是 | 成功 | 仅 sm_86 | 成功 |
| 是 | 否 | 成功 | sm_86 再加 compile-options=v1 | 拒绝，缺 .kernels |
| 是 | 是 | 成功 | sm_86 再加 compile-options=v1 | 成功 |

[源码](packages/cuda-host/359-ltoir.rs.md)中的顺序可以逐项预测这一现象。

1. L326–341 先读期望内核名单。第一次连目标记录都没有，所以缺名单时按旧格式处理，得到空期望集。
2. L1284–1300 只要邻近有合法选项文件，就把目标与版本标记一起写出。此时没有为手工文件补出 `.kernels`。
3. 第二次调用走到 L1187–1219，看到版本标记，缺少名单被判定为不完整产物。此次在查缓存前已经返回错误。补上真正的 `kernel` 名单后第三次成功，产物仍经独立入口验证。

两版工具都重现。这个条件针对**手工组合的输入**。不能据此说编译器正常同时生成完整配套文件时第二次也会失败。在系统设计上，这是一条值得加入回归测试的状态转换。读者兼容旧格式，写者会升级标记，升级时还需考虑新读者要求的其他文件。

## 在 Windows 复现

这里把小实验放在仓库外，避免加入主工作区。假设目录为 `cuda-rust`、`experiments/g-lab`、`experiments/g-compile`，三者中的前者与 `experiments` 同级。每个实验在自己目录下执行，清单依赖本地源码。使用 Rust 1.99.1、已配置 MSVC x64 的 PowerShell、可用的 CUDA 工具链和已有的 Cargo 依赖缓存。cuobjdump 取自 PATH 的 13.0。运行 GPU 实验前确认设备支持 `sm_120a`。测试脚本对安装目录布局有假设，其他环境需相应调整。运行时在本目录写出对象、日志和镜像，请使用独立空目录。

### 主机链接

保存下方文件，PTX 使用 UTF-8 无 BOM、LF 和一个行尾换行。可在两个工具版本对应的开发者 PowerShell 中分别运行。

```powershell
$ptx = (Get-Content -Raw -Encoding utf8 mark.ptx).Replace("`r","").TrimEnd()+"`n"
[IO.File]::WriteAllText((Join-Path $PWD 'mark.ptx'), $ptx, [Text.UTF8Encoding]::new($false))
ptxas.exe -arch=sm_120a mark.ptx -o mark.cubin
if ($LASTEXITCODE) { throw 'mark.ptx' }
cargo +1.99.1 build --offline
if ($LASTEXITCODE) { throw 'build' }
foreach ($i in 1,2) { .\test.ps1 | Set-Content -Encoding utf8 "coff-$i.txt" }
```

<details>
<summary>Cargo.toml</summary>

```toml
[workspace]
[package]
name="bundle_probe"
version="0.1.0"
edition="2024"
[dependencies]
oxide-artifacts={path="../../cuda-rust/cuda-oxide/crates/oxide-artifacts",features=["object"]}
```

</details>

<details>
<summary>mark.ptx</summary>

```text
.version 8.7
.target sm_120a
.address_size 64
.visible .entry mark() { ret; }
```

</details>

<details>
<summary>main.c</summary>

```c
#ifdef BOTH
extern const unsigned char target_anchor,device_fn;
#elif defined(NAME)
extern const unsigned char NAME;
#endif
int entry(void) {
#ifdef BOTH
   return (int)target_anchor + (int)device_fn;
#elif defined(NAME)
   return (int)NAME;
#else
   return 0;
#endif
}
```

</details>

<details>
<summary>src/main.rs</summary>

```rust
use oxide_artifacts::*;
use std::fs;
const HOST: &str = "x86_64-pc-windows-msvc";
fn main() {
    let args: Vec<_> = std::env::args().skip(1).collect();
    let ptx = include_bytes!("../mark.ptx").as_slice();
    if !args.is_empty() {
        for a in args {
            let data = fs::read(&a).unwrap();
            let bs = read_artifact_bundles_from_object_bytes(&data).unwrap();
            for b in &bs {
                assert_eq!(b.name, "probe");
                assert_eq!(b.target, "sm_120a");
                assert_eq!(b.entry("mark").unwrap().kind, ArtifactEntryKind::Kernel);
                assert_eq!(b.payload(ArtifactPayloadKind::Ptx), Some(ptx));
            }
            println!("READ {a} {} {}", data.len(), bs.len());
        }
        return;
    }
    let spec = ArtifactBundleSpec::new("probe", "sm_120a")
        .with_payload(ArtifactPayloadSpec::new(
            ArtifactPayloadKind::Ptx,
            "mark.ptx",
            ptx,
        ))
        .with_entry(ArtifactEntrySpec::new("mark", ArtifactEntryKind::Kernel));
    for fma in [true, false] {
        for debug in [
            ArtifactDebugPolicy::None,
            ArtifactDebugPolicy::LineTables,
            ArtifactDebugPolicy::Full,
        ] {
            let opt = ArtifactCompileOptions::new()
                .with_fma_contraction(fma)
                .with_debug_policy(debug);
            let b = build_artifact_blob(&spec.clone().with_compile_options(opt)).unwrap();
            let decoded = parse_artifact_blob(&b).unwrap();
            assert_eq!(decoded.compile_options, opt);
            assert_eq!(
                ArtifactCompileOptions::from_sidecar_text(opt.sidecar_text()).unwrap(),
                opt
            );
            let u16at = |i: usize| u16::from_le_bytes(b[i..i + 2].try_into().unwrap());
            let u32at = |i: usize| u32::from_le_bytes(b[i..i + 4].try_into().unwrap());
            let r = 32 + u16at(16) as usize + u16at(18) as usize;
            println!(
                "FORMAT {fma} {debug:?} {} {} {} {r} {} {} {} {} {}",
                u16at(8),
                b[24],
                b.len(),
                u32at(r + 12),
                u32at(r + 4),
                u32at(r + 8),
                u32at(r + 24 + 12),
                opt.sidecar_text().lines().next().unwrap()
            );
        }
    }
    let b = build_artifact_blob(&spec).unwrap();
    let modes = [
        ("plain", build_host_object_for_target(&b, HOST, None)),
        (
            "anchor",
            build_host_object_for_target(&b, HOST, Some("target_anchor")),
        ),
        (
            "dual",
            build_host_object_for_target_with_legacy_anchor(
                &b,
                HOST,
                "target_anchor",
                "legacy_anchor",
            ),
        ),
        (
            "stub",
            build_host_anchor_object_for_target(HOST, "legacy_anchor"),
        ),
        (
            "fallback",
            build_host_object_for_target_with_fallbacks(
                &b,
                HOST,
                "target_anchor",
                None,
                &["device_fn".to_string()],
            ),
        ),
    ];
    for (name, r) in modes {
        match r {
            Ok(bytes) => fs::write(format!("{name}.obj"), bytes).unwrap(),
            Err(e) => println!("ERR {name} {e}"),
        }
    }
}
```

</details>

<details>
<summary>test.ps1</summary>

```powershell
$ErrorActionPreference = 'Stop'
$probe = '.\target\debug\bundle_probe.exe'
& $probe
if($LASTEXITCODE){throw 'build bundles'}
$names = 'none','target_anchor','legacy_anchor','device_fn','both'
foreach ($sym in $names) {
    $def = @()
    if ($sym -eq 'both') { $def += '/DBOTH' }
    elseif ($sym -ne 'none') { $def += "/DNAME=$sym" }
    cl.exe /nologo /GS- /Zl /c /O2 @def "/Foask-$sym.obj" main.c
    if ($LASTEXITCODE) { throw "compile $sym" }
}
foreach($n in 'plain','anchor','dual','stub','fallback'){
    lib.exe /nologo "/out:$n.lib" "$n.obj"
    if($LASTEXITCODE){throw "archive $n"}
    & $probe "$n.obj"
    if($LASTEXITCODE){throw "read $n"}
    foreach ($method in 'obj','lib','all') {
        $inputFile = "$n.$method"
        if ($method -eq 'all') { $inputFile = "/wholearchive:$n.lib" }
        foreach ($sym in $names) {
            $z="case-$n-$method-$sym"
            $log = link.exe /nologo /machine:x64 /nodefaultlib /entry:entry /subsystem:console /opt:ref /incremental:no "/out:$z.exe" "ask-$sym.obj" $inputFile
            $code=$LASTEXITCODE
            if ($code -eq 0) {
                & $probe "$z.exe"
                if($LASTEXITCODE){throw "read $z"}
            }else{
                "FAIL $z $code $($log -join ' | ')"
            }
        }
    }
}
```

</details>

### 设备入口和数值

在另一个目录保存以下程序。`kernel.ll` 从仓库 [live_tests](packages/cuda-artifact-finalizer/README.md) 提取。PTX 内两条算术指令的缩进保持为四个空格，程序会验证替换是否成功。版本探针用新进程装入库，避免复用上一轮已经装入的库。脚本仅按本次环境的文件名生成独立校验值。请将输出中的 TOOL 行与对应目录下 ids.txt 的完整值逐项比较，检查是否有失败行，再对照 sass.txt 和 GPU 行。

```powershell
$env:CUDA_TOOLKIT_PATH = Join-Path $env:ProgramFiles 'NVIDIA GPU Computing Toolkit\CUDA\v13.0'
$ir = Get-Content -Encoding utf8 -Raw '../../cuda-rust/cuda-oxide/crates/cuda-artifact-finalizer/src/lib.rs'
if ($ir -notmatch '(?s)const LEGACY_NVVM_IR: &\[u8\] = br#"(.*?)"#;') { throw 'fixture' }
[IO.File]::WriteAllText((Join-Path $PWD 'kernel.ll'), $Matches[1].Replace("`r",""), [Text.UTF8Encoding]::new($false))
cargo +1.99.1 build --offline --bin entry --bin link_probe
if ($LASTEXITCODE) { throw 'build' }
.\test.ps1
$start = $env:CUDA_TOOLKIT_PATH
$san = Join-Path $start 'compute-sanitizer/compute-sanitizer.exe'
try {
    foreach ($ver in '13.0','12.8') {
        $env:CUDA_TOOLKIT_PATH = Join-Path $env:ProgramFiles "NVIDIA GPU Computing Toolkit\CUDA\v$ver"
        Push-Location "run-$ver"
        try {
            & $san --tool memcheck --error-exitcode 71 ..\target\debug\link_probe.exe
            if ($LASTEXITCODE) { throw 'memcheck' }
        } finally { Pop-Location }
    }
} finally { $env:CUDA_TOOLKIT_PATH = $start }
```

<details>
<summary>Cargo.toml</summary>

```toml
[workspace]
[package]
name="link_probe"
version="0.1.0"
edition="2024"
[dependencies]
cuda-host={optional=true,path="../../cuda-rust/cuda-oxide/crates/cuda-host"}
libnvvm-sys={path="../../cuda-rust/cuda-oxide/crates/libnvvm-sys"}
cuda-artifact-finalizer={path="../../cuda-rust/cuda-oxide/crates/cuda-artifact-finalizer"}
cuda-core={path="../../cuda-rust/cuda-core"}
[[bin]]
name="route"
path="src/bin/route.rs"
required-features=["cuda-host"]
[patch.crates-io]
oxide-artifacts={path="../../cuda-rust/cuda-oxide/crates/oxide-artifacts"}
```

</details>

<details>
<summary>eval.ptx</summary>

```text
.version 8.7
.target sm_120a
.address_size 64

.visible .entry eval(
    .param .u64 out_ptr,
    .param .f32 x,
    .param .f32 y,
    .param .f32 z
) {
    .reg .f32 %f<6>;
    .reg .u64 %rd;
    ld.param.u64 %rd, [out_ptr];
    ld.param.f32 %f1, [x];
    ld.param.f32 %f2, [y];
    ld.param.f32 %f3, [z];
    mul.f32 %f4, %f1, %f2;
    add.f32 %f5, %f4, %f3;
    st.global.f32 [%rd], %f5;
    ret;
}
```

</details>

<details>
<summary>src/main.rs</summary>

```rust
use cuda_artifact_finalizer::*;
use cuda_core::{Context, DeviceBuffer, launch_kernel_on_stream};
use std::fs;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let ctx = Context::new(0)?;
    let st = ctx.new_stream()?;
    let asr = PtxAssembler::discover()?;
    let linker = LtoLinker::discover()?;
    for (name, d) in [
        ("ptxas", asr.ptxas_digest()),
        ("jit", linker.nvjitlink_digest()),
    ] {
        if let Some(bytes) = d {
            println!(
                "TOOL {name} {}",
                bytes.iter().map(|b| format!("{b:02x}")).collect::<String>()
            );
        }
    }
    let src = include_str!("../eval.ptx").replace("\r\n", "\n");
    for (mode, s) in [
        ("auto", src.clone()),
        (
            "rn",
            src.replace("mul.f32", "mul.rn.f32")
                .replace("add.f32", "add.rn.f32"),
        ),
        (
            "fused",
            src.replace(
                "mul.f32 %f4, %f1, %f2;\n    add.f32 %f5, %f4, %f3;",
                "fma.rn.f32 %f5, %f1, %f2, %f3;",
            ),
        ),
    ] {
        assert_eq!(s.contains("fma.rn."), mode == "fused");
        let input = NamedInput::new("eval.ptx", s.as_bytes());
        let mut prev: Option<[Vec<u8>; 2]> = None;
        for on in [true, false] {
            let opt = FinalizationOptions::new("sm_120a".parse()?).with_fma_contraction(on);
            let bins = [
                asr.assemble_ptx(input, &opt)?,
                linker.link_ptx_to_cubin(input, &opt, &["eval"])?,
            ];
            for (name, body) in ["ptxas", "jit"].into_iter().zip(bins.iter()) {
                require_expected_kernels(body, FinalizerOutput::Cubin, &["eval"])?;
                fs::write(format!("{mode}-{name}-{on}.cubin"), body)?;
                let module = ctx.load_module_from_image(body)?;
                let f = module.load_function("eval")?;
                let out = DeviceBuffer::from_host(&st, &[19.0f32])?;
                let mut p = out.cu_deviceptr();
                let mut x = 1.0f32 + 1.0 / 8192.0;
                let mut y = 1.0f32 - 1.0 / 8192.0;
                let mut z = -1.0f32;
                let mut args = [
                    (&raw mut p).cast(),
                    (&raw mut x).cast(),
                    (&raw mut y).cast(),
                    (&raw mut z).cast(),
                ];
                // SAFETY: one thread, same context, four matching parameters, one writable f32 kept alive through sync.
                unsafe {
                    launch_kernel_on_stream(&f, (1, 1, 1), (1, 1, 1), 0, &st, &mut args)?;
                }
                st.synchronize()?;
                let value = out.to_host_vec(&st)?[0];
                println!(
                    "GPU {mode} {name} {on} {} {:08x} {value:e}",
                    body.len(),
                    value.to_bits()
                );
                assert!(value == 0.0 || value == -(1.0 / 67108864.0));
            }
            if let Some([a, b]) = prev {
                println!("SAME {mode} {} {}", a == bins[0], b == bins[1]);
            }
            prev = Some(bins);
        }
    }
    Ok(())
}
```

</details>

<details>
<summary>src/bin/entry.rs</summary>

```rust
use cuda_artifact_finalizer::*;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let fin = Finalizer::discover()?;
    let p = fin.provenance();
    for (name, d) in [
        ("nvvm", p.libnvvm_sha256),
        ("bitcode", Some(p.libdevice_sha256)),
        ("jit", p.nvjitlink_sha256),
    ] {
        if let Some(bytes) = d {
            println!(
                "TOOL {name} {}",
                bytes.iter().map(|b| format!("{b:02x}")).collect::<String>()
            );
        }
    }
    let code = include_str!("../../kernel.ll");
    let bare = code
        .lines()
        .filter(|line| !line.starts_with("@llvm.used"))
        .collect::<Vec<_>>()
        .join("\n");
    assert_ne!(bare, code.trim_end());
    let opt = FinalizationOptions::new("sm_86".parse()?);
    for (root, src) in [(true, code), (false, bare.as_str())] {
        let bitcode = fin
            .compiler()
            .compile_nvvm_ir_to_ltoir("k.ll", src.as_bytes(), &opt)?;
        let input = [NamedInput::new("k.ltoir", &bitcode)];
        for out in [FinalizerOutput::Cubin, FinalizerOutput::Ptx] {
            let body = fin.link_ltoir(&input, &opt, out, &[])?;
            let entries = match out {
                FinalizerOutput::Cubin => {
                    assert!(is_valid_cubin(&body));
                    cubin_entry_names(&body)
                }
                FinalizerOutput::Ptx => ptx_entry_names(&body),
            }
            .unwrap();
            let require = fin.link_ltoir(&input, &opt, out, &["kernel"]);
            let check = match require {
                Ok(_) => "ok",
                Err(FinalizerError::MissingKernels { present: 0, .. }) => "missing",
                Err(e) => return Err(Box::new(e)),
            };
            println!(
                "ENTRY {root} {out:?} {} {} {} {check}",
                bitcode.len(),
                body.len(),
                entries.len()
            );
        }
    }
    Ok(())
}
```

</details>

<details>
<summary>test.ps1</summary>

```powershell
$ErrorActionPreference='Stop'
$env:CUDA_OXIDE_PTXAS=$null
$startRoot=$env:CUDA_TOOLKIT_PATH
$homeDir=$PWD
try {
 foreach($ver in '13.0','12.8') {
  $env:CUDA_TOOLKIT_PATH=Join-Path $env:ProgramFiles "NVIDIA GPU Computing Toolkit\CUDA\v$ver"
  $files=@('bin/ptxas.exe','nvvm/libdevice/libdevice.10.bc')
  if($ver -eq '13.0'){$files+=@('bin/x64/nvJitLink_130_0.dll','nvvm/bin/x64/nvvm64_40_0.dll')}
  else {$files+=@('bin/nvJitLink_120_0.dll','nvvm/bin/nvvm64_40_0.dll')}
  $dir=New-Item -Path "run-$ver" -ItemType Directory -Force
  Push-Location -LiteralPath $dir.FullName
  try{
   $ids=foreach($f in $files){
      $path=Join-Path $env:CUDA_TOOLKIT_PATH $f
      "$f $((Get-FileHash -LiteralPath $path).Hash.ToLower())"
   }
   $ids|Set-Content -Encoding utf8 -LiteralPath ids.txt
   & "$env:CUDA_TOOLKIT_PATH\bin\ptxas.exe" --version
   foreach($i in 1,2) {
    foreach($probe in 'entry','link_probe') {
     $log="$probe-$i.txt"
     & "..\target\debug\$probe.exe" *> $log
     $st=$LASTEXITCODE
     if($i -eq 1 -or $st){Get-Content $log}
     if($st){Write-Output "Run failed $ver $probe $st";continue}
    }
   }
   $sass=foreach($file in Get-ChildItem -Filter '*.cubin') {
     $selected=cuobjdump.exe --dump-sass $file.FullName | Select-String 'F(FMA|MUL|ADD)'
     if ($LASTEXITCODE -ne 0){throw 'dump'}
     $file.Name + ' ' + ($selected.Line -join ' | ')
   }
   $sass |Set-Content -Encoding utf8 -LiteralPath sass.txt
  }finally{Pop-Location}
 }
}finally{$env:CUDA_TOOLKIT_PATH=$startRoot}
```

</details>

### 前端验证与编译对照

在设备实验同一目录，完成前述步骤后保存以下文件。运行 `.\front.ps1`，它需要已经生成的 `kernel.ll`、`run-13.0` 和 `run-12.8`，并会按本机路径重新从源码提取原子读例子。CHECK 的第二个字段是输入名，两个布尔值依次表示是否使用 LTO 选项和是否调用验证。验证成功的 0 是程序的占位返回值。

<details>
<summary>src/bin/frontend.rs</summary>

```rust
use libnvvm_sys::{LibNvvm, NvvmError, Program, find_libdevice, find_libdevice_in_root};
use std::{fs, path::PathBuf};
fn one(
    nvvm: &LibNvvm,
    lib: &[u8],
    ir: &[u8],
    opts: &[&str],
    test: bool,
) -> Result<usize, NvvmError> {
    let mut p = Program::new(nvvm)?;
    p.add_module(lib, "libdevice.10.bc")?;
    p.add_module(ir, "sample.ll")?;
    if test {
        p.verify(opts)?;
        Ok(0)
    } else {
        Ok(p.compile(opts)?.len())
    }
}
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let root = PathBuf::from(std::env::var_os("CUDA_TOOLKIT_PATH").unwrap());
    let dev = find_libdevice()?;
    assert_eq!(
        fs::canonicalize(&dev)?,
        fs::canonicalize(find_libdevice_in_root(&root)?)?
    );
    let data = fs::read(dev)?;
    let pinned = LibNvvm::load_for_cache()?;
    let general = LibNvvm::load()?;
    println!(
        "LOAD {} {} {}",
        pinned.loaded_file_if_unchanged().is_some(),
        general.loaded_file_if_unchanged().is_some(),
        LibNvvm::load_from_root(&root).is_ok()
    );
    println!("VERSION {:?} {:?}", pinned.version()?, pinned.ir_version()?);
    let atomic = include_str!("../../atomic.ll");
    let plain = atomic.replace(
        "load atomic i32, ptr %value syncscope(\"device\") acquire",
        "load i32, ptr %value",
    );
    assert_ne!(plain, atomic);
    fn writeback(ir: &str) -> String {
        ir.replace("define void @kernel(ptr %value) {","@llvm.used = appending global [1 x ptr] [ptr @kernel], section \"llvm.metadata\"\ndefine void @kernel(ptr %value, ptr %dst) {")
          .replace("  ret void","  store i32 %loaded, ptr %dst, align 4\n  ret void")
    }
    let used_a = writeback(atomic);
    let used_p = writeback(&plain);
    assert!(used_a.contains("store i32") && used_a.contains("@llvm.used"));
    let basic = include_str!("../../kernel.ll");
    for (case, ir, arch) in [
        ("legacy", basic, "compute_86"),
        ("plain", plain.as_str(), "compute_120a"),
        ("atomic", atomic, "compute_120a"),
        ("read", used_p.as_str(), "compute_120a"),
        ("acquire", used_a.as_str(), "compute_120a"),
    ] {
        let opt = format!("-arch={arch}");
        println!(
            "TARGET {case} {arch} {:?}",
            pinned.llvm_version(&arch.parse()?)?
        );
        for all in [false, true] {
            let opts = if all {
                vec![opt.as_str(), "-gen-lto", "-fma=1"]
            } else {
                vec![opt.as_str()]
            };
            for test in [true, false] {
                let outcome = match one(&pinned, &data, ir.as_bytes(), &opts, test) {
                    Ok(n) => format!("ok {n}"),
                    Err(NvvmError::Call {
                        operation,
                        code,
                        log,
                    }) => format!(
                        "err {operation} {code} {}",
                        log.unwrap_or_default()
                            .lines()
                            .take(2)
                            .collect::<Vec<_>>()
                            .join(" | ")
                    ),
                    Err(e) => return Err(Box::new(e)),
                };
                println!("CHECK {case} {all} {test} {outcome}");
            }
        }
    }
    use cuda_artifact_finalizer::{FinalizationOptions, Finalizer, FinalizerOutput, NamedInput};
    use cuda_core::{Context, DeviceBuffer, launch_kernel_on_stream};
    let fin = Finalizer::discover()?;
    assert!(fin.provenance_digest().is_some());
    let options = FinalizationOptions::new("sm_120a".parse()?);
    let ctx = Context::new(0)?;
    let stream = ctx.new_stream()?;
    let dir = PathBuf::from(std::env::var_os("OUT_LAB").unwrap());
    for (name, ir) in [("read", used_p), ("acquire", used_a)] {
        let bc = fin
            .compiler()
            .compile_nvvm_ir_to_ltoir("sample.ll", ir.as_bytes(), &options)?;
        let inputs = [NamedInput::new("sample.ll.ltoir", &bc)];
        let ptx = fin.link_ltoir(&inputs, &options, FinalizerOutput::Ptx, &["kernel"])?;
        let body = fin.link_ltoir(&inputs, &options, FinalizerOutput::Cubin, &["kernel"])?;
        fs::write(dir.join(format!("{name}.ptx")), &ptx)?;
        fs::write(dir.join(format!("{name}.bin")), &body)?;
        let loaded = ctx.load_module_from_image(&body)?;
        let kernel = loaded.load_function("kernel")?;
        let input = DeviceBuffer::from_host(&stream, &[37i32])?;
        let output = DeviceBuffer::from_host(&stream, &[-1i32])?;
        let mut src = input.cu_deviceptr();
        let mut dst = output.cu_deviceptr();
        let mut args = [(&raw mut src).cast(), (&raw mut dst).cast()];
        // SAFETY: two nonaliasing buffers of one aligned i32 on this context, no competing accesses, both kept through completion.
        unsafe {
            launch_kernel_on_stream(&kernel, (1, 1, 1), (1, 1, 1), 0, &stream, &mut args)?;
        }
        stream.synchronize()?;
        let got = output.to_host_vec(&stream)?;
        println!(
            "READ {name} {} {} {} {}",
            bc.len(),
            ptx.len(),
            body.len(),
            got[0]
        );
        assert_eq!(got, vec![37]);
    }
    Ok(())
}
```

</details>

<details>
<summary>front.ps1</summary>

```powershell
$ErrorActionPreference='Stop'
$x = Get-Content -Encoding utf8 -Raw '../../cuda-rust/cuda-oxide/crates/cuda-artifact-finalizer/src/nvvm.rs'
if($x -notmatch '(?s)const MODERN_ATOMIC_LOAD_NVVM_IR: &\[u8\] = br#"(.*?)"#;'){throw 'fixture'}
[IO.File]::WriteAllText((Join-Path $PWD 'atomic.ll'), $Matches[1].Replace("`r",""), [Text.UTF8Encoding]::new($false))
cargo +1.99.1 build --offline --bin frontend
if($LASTEXITCODE){throw 'build'}
$start=$env:CUDA_TOOLKIT_PATH
$lastOut=$env:OUT_LAB
$san=Join-Path $start 'compute-sanitizer/compute-sanitizer.exe'
try {
 foreach($ver in '13.0','12.8'){
    $env:CUDA_TOOLKIT_PATH=Join-Path $env:ProgramFiles "NVIDIA GPU Computing Toolkit\CUDA\v$ver"
    $env:OUT_LAB="run-$ver"
    foreach ($i in 1,2){
       $log="run-$ver/frontend-$i.txt"
       & ".\target\debug\frontend.exe" *> $log
       $code=$LASTEXITCODE
       if($i -eq 1 -or $code){Get-Content $log}
       if($code){throw "frontend $ver $code"}
    }
    & $san --tool memcheck --error-exitcode 71 .\target\debug\frontend.exe *> "run-$ver/front-san.txt"
    if ($LASTEXITCODE) {throw 'memcheck'}
    foreach($kind in 'read','acquire'){
        & cuobjdump.exe --dump-sass "run-$ver/$kind.bin" |Set-Content -Encoding utf8 "run-$ver/$kind.txt"
        if($LASTEXITCODE){throw 'dump'}
    }
 }
}finally{$env:CUDA_TOOLKIT_PATH=$start;$env:OUT_LAB=$lastOut}
```

</details>

### 同名产物和再次调用

仍在设备实验目录，先完成提取 `kernel.ll` 和运行 `test.ps1` 的步骤。保存并运行 `.\route.ps1`。这一步用 Cargo 命令行配置复现仓库 cuda-oxide 自己的 RUSTC_BOOTSTRAP 设置，只对本次构建生效。原因是 cuda-host 引用的 cuda-macros 用到了不稳定的过程宏功能，外部实验目录不会继承工作区的 .cargo/config.toml。此处使用 PowerShell 7 与已安装、支持所需目标的 CUDA 工具链。

ROUTE 后面第一个数的第 0 到 4 位依次代表 ll、ltoir、cubin、ptx 和 target 在场。第二个数是写回值或主机拒绝的编码。META 后面依次为选项文件、名单是否在场、调用轮次、结果与目标文件行数。每次运行会在 run 子目录中新建独立目录，不使用原有项目的缓存目录。

<details>
<summary>src/bin/route.rs</summary>

```rust
use cuda_artifact_finalizer::{
    FinalizationOptions, FinalizerOutput, NamedInput, NvvmCompiler, PtxAssembler,
    expected_kernels_sidecar_text, require_expected_kernels,
};
use cuda_core::{Context, DeviceBuffer, launch_kernel_on_stream};
use cuda_host::{
    embedded::ArtifactCompileOptions,
    ltoir::{self, LtoirError},
};
use std::{fs, path::PathBuf};
fn legacy(val: u32) -> String {
    let raw = include_str!("../../kernel.ll");
    raw.replace("void ()* @kernel", "void (i32*)* @kernel")
        .replace("define void @kernel()", "define void @kernel(i32* %dst)")
        .replace(
            "  ret void",
            &format!("  store i32 {val}, i32* %dst, align 4\n  ret void"),
        )
}
fn native(val: u32) -> String {
    format!(
        ".version 8.7\n.target sm_120a\n.address_size 64\n.visible .entry kernel(.param .u64 dst)\n{{\n .reg .u64 %p;\n .reg .u32 %v;\n ld.param.u64 %p, [dst];\n mov.u32 %v, {val};\n st.global.u32 [%p], %v;\n ret;\n}}\n"
    )
}
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let dir = PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR").unwrap());
    assert!(dir.is_absolute() && dir.read_dir()?.next().is_none());
    assert_eq!(std::env::var("CUDA_OXIDE_TARGET")?, "sm_86");
    let cc = NvvmCompiler::discover()?;
    let ll = legacy(11);
    assert!(ll.contains("store i32 11"));
    let opt = FinalizationOptions::new("sm_86".parse()?);
    let bc = cc.compile_nvvm_ir_to_ltoir("from_bitcode.ll", legacy(22).as_bytes(), &opt)?;
    let ptx = native(44);
    let bin = PtxAssembler::discover()?.assemble_ptx(
        NamedInput::new("native.ptx", native(33).as_bytes()),
        &FinalizationOptions::new("sm_120a".parse()?),
    )?;
    require_expected_kernels(&bin, FinalizerOutput::Cubin, &["kernel"])?;
    let ctx = Context::new(0)?;
    let stream = ctx.new_stream()?;
    let arch = ctx.compute_capability()?;
    assert_eq!(arch, (12, 0));
    let files = [
        ("ll", ll.as_bytes()),
        ("ltoir", &bc[..]),
        ("cubin", &bin[..]),
        ("ptx", ptx.as_bytes()),
        ("target", &b"sm_86\n"[..]),
    ];
    for mask in 0..32 {
        let name = format!("sel_{mask}");
        for (i, (ext, bytes)) in files.iter().enumerate() {
            if mask & (1 << i) != 0 {
                fs::write(dir.join(format!("{name}.{ext}")), bytes)?;
            }
        }
        if mask & 3 != 0 {
            fs::write(
                dir.join(format!("{name}.kernels")),
                expected_kernels_sidecar_text(["kernel"]),
            )?;
        }
        let got = match ltoir::load_kernel_module(&ctx, &name) {
            Ok(module) => {
                let f = module.load_function("kernel")?;
                let out = DeviceBuffer::from_host(&stream, &[91u32])?;
                let mut p = out.cu_deviceptr();
                let mut args = [(&raw mut p).cast()];
                // SAFETY: each fixture takes exactly one pointer to an aligned output u32. One thread, no concurrent access, storage retained through sync.
                unsafe {
                    launch_kernel_on_stream(&f, (1, 1, 1), (1, 1, 1), 0, &stream, &mut args)?;
                }
                stream.synchronize()?;
                out.to_host_vec(&stream)?[0]
            }
            Err(LtoirError::NoArtifact { .. }) => 0,
            Err(e) => return Err(Box::new(e)),
        };
        println!("ROUTE {mask} {got}");
        for (i, (ext, _)) in files.iter().enumerate() {
            assert_eq!(
                dir.join(format!("{name}.{ext}")).exists(),
                mask & (1 << i) != 0
            );
        }
    }
    for options in [false, true] {
        for kernels in [false, true] {
            let src = dir.join(format!("extra_{options}_{kernels}.ll"));
            fs::write(&src, &ll)?;
            if options {
                fs::write(
                    src.with_extension("options"),
                    ArtifactCompileOptions::new()
                        .with_fma_contraction(false)
                        .sidecar_text(),
                )?;
            }
            if kernels {
                fs::write(
                    src.with_extension("kernels"),
                    expected_kernels_sidecar_text(["kernel"]),
                )?;
            }
            for idx in 1..=2 {
                let status = match ltoir::build_cubin_from_ll(&src, "sm_86") {
                    Ok(path) => {
                        require_expected_kernels(
                            &fs::read(path)?,
                            FinalizerOutput::Cubin,
                            &["kernel"],
                        )?;
                        "ok"
                    }
                    Err(LtoirError::InvalidCompileOptions { path, .. })
                        if path == src.with_extension("kernels") =>
                    {
                        "needs_kernels"
                    }
                    Err(e) => return Err(Box::new(e)),
                };
                let tgt = fs::read_to_string(src.with_extension("target"))?;
                println!(
                    "META {options} {kernels} {idx} {status} {}",
                    tgt.lines().count()
                );
            }
            if options && !kernels {
                fs::write(
                    src.with_extension("kernels"),
                    expected_kernels_sidecar_text(["kernel"]),
                )?;
                let path = ltoir::build_cubin_from_ll(&src, "sm_86")?;
                require_expected_kernels(&fs::read(path)?, FinalizerOutput::Cubin, &["kernel"])?;
                println!("RESTORE ok");
            }
        }
    }
    Ok(())
}
```

</details>

<details>
<summary>route.ps1</summary>

```powershell
$ErrorActionPreference='Stop'
cargo +1.99.1 --config 'env.RUSTC_BOOTSTRAP="1"' build --offline --features cuda-host --bin route
if($LASTEXITCODE){throw 'build'}
$start=$env:CUDA_TOOLKIT_PATH
$old=$env:CARGO_MANIFEST_DIR
$target=$env:CUDA_OXIDE_TARGET
$san=Join-Path $start 'compute-sanitizer/compute-sanitizer.exe'
try{
 $env:CUDA_OXIDE_TARGET='sm_86'
 foreach($ver in '13.0','12.8'){
    $env:CUDA_TOOLKIT_PATH=Join-Path $env:ProgramFiles "NVIDIA GPU Computing Toolkit\CUDA\v$ver"
    foreach($i in 1,2,'san'){
       $dir=New-Item -Path "run-$ver/r-$i-$([guid]::NewGuid().ToString('N').Substring(0,8))" -ItemType Directory
       $env:CARGO_MANIFEST_DIR=$dir.FullName
       $dest="run-$ver/route-$i.txt"
       if($i -eq 'san'){& $san --tool memcheck --error-exitcode 71 .\target\debug\route.exe *> $dest}
       else {& .\target\debug\route.exe *> $dest}
       $code=$LASTEXITCODE
       Get-Content $dest -Tail 12
       if($code){throw "failed $ver $i"}
    }
 }
}finally{$env:CUDA_TOOLKIT_PATH=$start;$env:CARGO_MANIFEST_DIR=$old;$env:CUDA_OXIDE_TARGET=$target}
```

</details>
