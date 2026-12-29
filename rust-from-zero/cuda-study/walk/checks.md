# 逐段阅读时的验证记录

以下是在学习分支快照代码上、Windows MSVC、RTX 5070 Laptop GPU 和 CUDA Toolkit 13.0 的补充验证。测试按 Cargo 测试入口计数，不与[上版清单](../atlas/tests.md)相加。配置要求与[实验环境](../lab/experiment.md)一致。脚本没有修改工具链默认值。

## 主机入口与派生

在仓库根目录使用根工作区固定的 Rust 1.98.0。

```powershell
cargo test --locked -p cuda-bindings -- --test-threads=1
cargo test --locked -p cuda-core --test device_copy_derive -- --test-threads=1
cargo test --locked -p cuda-async --lib slot_table:: -- --test-threads=1
```

| 执行范围 | 通过 | 未执行与局限 |
| --- | ---: | --- |
| cuda-bindings | 17 | 4 个库内用例、两个单独的签名或语法测试、11 项选择表用例。cuRAND 调用真实驱动，v2 兼容用例只构造状态码，没更换驱动版本 |
| device_copy_derive | 1 | 内部含两个应通过、两个应编译失败的输入，都按预期完成 |
| cuda-async 的 slot_table | 3 | 默认忽略一个 A/B 性能基准，过滤其余 37 项，本命令没有开启 loom |

一个容易忽略的区别是，同一个“通过”在第一行可能意味着 CUDA 调用返回成功，也可能只意味着函数类型能赋值。第二行里还有两个小程序恰恰需要无法通过编译，才符合预期。

## 两个有对照的实测

独立临时项目只依赖本地的 `cuda-core`，没有改库代码。复用 [cuTile 示例](packages/cutile-examples/README.md)的三个原函数和 [cuda-core API](packages/cuda-core/79-api.rs.md)。测试设备为 5070 Laptop，这里的倍率只比较一次查属性后怎样做单位换算。

| 比较 | 观察值 | 能说明的事 |
| --- | --- | --- |
| 设备属性 → 包装函数，对照设备属性除以 1000 → MHz 入口 | 属性 1,425,000 kHz，结果之比 1,000.000000000 | 两条路径只差单位换算，5090 模型不能当作本机跑分。合成输入 2000 MHz 得 348.160000，核对公式本身 |
| `RNG` 在专用流上生成 f32，种子 123，每批 2²⁰ 个 | 零基批次 19，批内下标 591,469，总下标 20,514,413，位型 `0x3f800000` | 20,971,520 个已检查值里实际有 1.0，足以否定 `[0,1)`。样本不能证明 0 永远不会出现，不能推断 f64 的命中概率 |

[CUDA 13.0 cuRAND Host API](https://docs.nvidia.com/cuda/archive/13.0.0/curand/group__HOST.html) 说明两个 uniform 入口使用 `(0,1]`。试验只检查 f32。不同版本、生成器和顺序可能改变命中位置。用下面的 PowerShell 重新提取源码并再次运行，倍率和命中的位型、位置都相同。

### 在独立目录复验

创建一个与本地 `cuda-rust` 并列的新目录，在其中创建 `src`。使用本文的源码快照。以下为临时 `Cargo.toml`。

```toml
[workspace]
[package]
name="study_probe"
version="0.1.0"
edition="2021"
[dependencies]
cuda-core={path="../../cuda-rust/cuda-core"}
```

在该临时目录中运行 PowerShell，从仓库取出保留许可头、import 与原函数的 `src/measured.rs`。固定提交对应的行号采用零基数组下标。

```powershell
$src = git -C ../cuda-rust show b6464743ab49bf4fc058e22fd180bc52c0556fcd:cutile-rs/cutile-examples/src/lib.rs
$src[(0..3) + 17 + (100..140)] | Set-Content -Encoding utf8 src/measured.rs
```

`src/main.rs` 使用下面的程序。设备缓冲区大小为 4 MiB，生成器、写入和读回在一条流上。保留所有者直到同步结束。倍率断言用于固定快照，修正单位后这条断言应改成 1。

```rust
use cuda_core::curand::RNG;
use cuda_core::{get_device_clock_rate, Context, DeviceBuffer};
mod measured;
fn main() {
    let c = Context::new(0).unwrap();
    let khz = unsafe { get_device_clock_rate(c.cu_device()).unwrap() } as f64;
    let raw = measured::rtx_5090_tensorcore_f16_sol_tflops(0);
    let scaled = measured::rtx_5090_tensorcore_f16_sol_tflops_at(khz / 1000.0);
    let fixed = measured::rtx_5090_tensorcore_f16_sol_tflops_at(2000.0);
    println!(
        "khz={khz} ratio={:.9} fixed_2000mhz={fixed:.6}",
        raw / scaled
    );
    assert!((raw / scaled - 1000.).abs() < 1e-8 && (fixed - 348.16).abs() < 1e-8);
    c.bind_to_thread().unwrap();
    let stream = c.new_stream().unwrap();
    const N: usize = 1024 * 1024;
    let buf = DeviceBuffer::<f32>::zeroed(&stream, N).unwrap();
    let rng = unsafe { RNG::new_on_stream(Some(123), &stream) };
    for i in 0..128 {
        unsafe { rng.generate_uniform_f32(buf.cu_deviceptr(), N) };
        stream.synchronize().unwrap();
        let v = buf.to_host_vec(&stream).unwrap();
        assert!(v.iter().all(|x| 0.0 < *x && *x <= 1.0));
        if let Some(j) = v.iter().position(|x| *x == 1.0) {
            println!(
                "saw one in batch={i} local_index={j} absolute_index={} bits={:08x} checked={}",
                i * N + j,
                v[j].to_bits(),
                (i + 1) * N
            );
            return;
        }
    }
    println!("did not see one in 128 batches");
}
```

按 [机器实验](../lab/experiment.md) 的环境，运行 `cargo +1.98.0 run`。依赖已经缓存的机器可附加 `--offline`。程序至多扫描 128 批，未命中上界时只报告未观察到。

## cuTile 的宏和字节码

在 `cutile-rs` 目录，用固定的 1.98.0 工具链和本地依赖缓存运行。

```powershell
cargo test --locked --offline -p cutile-macro -p cutile-ir --lib -- --test-threads=2
```

cutile-ir 通过 80 项，cutile-macro 通过 2 项，均无失败、忽略或过滤。后者分别验证导入的 Tensor 别名被拒绝时的指引，以及影子分派的两个公开名字是否都保留安全说明。`--lib` 不包含单独的集成用例或文档示例。这次没有因此构建 C++ 桥。

## Oxide 主机、设备、宏和共享后端

以下命令在 `cuda-oxide` 下，用该工作区固定的 1.99.1 和工作区内的 Cargo 配置运行。`-e normal,features` 故意不含 dev 边。

```powershell
cargo tree --locked --offline -p cuda-device -e normal,features
cargo tree --locked --offline -p cuda-host -e normal,features
cargo tree --locked --offline -p cuda-host --features async -e normal,features -i cuda-macros
cargo test --locked --offline -p cuda-device -p cuda-host -p cuda-oxide-codegen -p cuda-macros -p cuda-target-spec -p cuda-toolkit-discovery --lib -- --test-threads=2
cargo test --locked --offline -p cuda-host --lib live_file_cache_hits_and_source_changes_miss -- --ignored --test-threads=1
```

单独的 cuda-device 树里有宏，没有 cuda-core 或 cuda-bindings。主机包普通图里可以找到这两个包和宏的 host。打开主机 async 再看宏的反向树，可以同时看到 host 与 async 两条特性边。

| 测试包 | 默认通过 | 默认忽略 |
| --- | ---: | ---: |
| cuda-device | 132 | 0 |
| cuda-host | 79 | 1 |
| cuda-macros | 160 | 0 |
| cuda-oxide-codegen | 1,315 | 13 |
| cuda-target-spec | 13 | 0 |
| cuda-toolkit-discovery | 15 | 0 |

默认合计 1,714 项通过、0 失败、14 忽略。最后一条命令单独打开了其中 1 项并通过。[该用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir.rs#L1953-L2072) 实际调用编译库，以一个空内核验证 sm_86 与 compute_86 的目标别名、不可变缓存文件及源码变化。它不要求在 5070 上运行 sm_86 的 cubin。其余 13 项是 CUTLASS 编译测试，注释分别要求固定编译器、4.7 或 4.8.1 等条件，有的还要求额外构建证据。这次没有计作通过。

## 中间表示与变换

```powershell
cargo test --locked --offline -p dialect-iket -p dialect-mir -p dialect-nvvm -p dialect-ptx -p iket-lower -p mir-transforms -p nvvm-transforms -p mir-lower -p llvm-export -p cuda-oxide-mlir-export -p dialect-cute -p cute-layout -p cute-rs -p cutlass-primitives --lib -- --test-threads=2
```

| 分组 | 各包的通过数 |
| --- | --- |
| 方言 | IKET 8、MIR 18、NVVM 0、PTX 43、CuTe 93 |
| 优化与降低 | iket-lower 22、mir-transforms 39、nvvm-transforms 41、mir-lower 366 |
| 导出 | llvm-export 61、cuda-oxide-mlir-export 93 |
| CuTe 库 | cute-layout 64、cute-rs 50、cutlass-primitives 4 |

共 902 项通过，无失败和忽略。dialect-nvvm 的 `--lib` 实际运行 0 项，不代表它没有其他层次的用例。这次也没有把生成 MLIR 文本记成用 CUTLASS 编译成功。

## 追查零项结果与编译反例

还是在 `cuda-oxide` 运行。

```powershell
cargo test --locked --offline -p dialect-nvvm --test ops_test -- --test-threads=2
cargo test --locked --offline -p cute-layout -p cute-rs -p cutlass-primitives --doc -- --test-threads=2
```

`dialect-nvvm` 的操作验证在独立的集成测试目标里，58 项全过，包含参数类型和返回宽度的正反例。文档测试分别为 1、6、30 项全过，包含 [寄存器预算](packages/cutlass-primitives/README.md) 的四段编译失败示例。合法立即数但缺 unsafe 与非法立即数是两类检查，均没有实际在设备上调整寄存器。

## CLI、生成器、最终编译与 provider

```powershell
cargo tree --locked --offline -p cargo-oxide -e normal,build --prefix none
cargo test --locked --offline -p cargo-oxide -p cuda-intrinsics-gen --bins -- --test-threads=2
cargo run --locked --offline -p cuda-intrinsics-gen -- check
$artifact = cargo pkgid --offline --locked --manifest-path crates/oxide-artifacts/Cargo.toml
cargo test --locked --offline -p cuda-artifact-finalizer -p libnvvm-sys -p nvjitlink-sys -p $artifact -p oxide-tile-export -p oxide-tilebc -p ptx-parse -p ptx-schedule -p reserved-oxide-symbols -p fuzzer -p lean-exporter --lib -- --test-threads=2
cargo test --locked --offline --no-fail-fast -p cuda-artifact-finalizer -p libnvvm-sys -p nvjitlink-sys --lib -- --ignored --test-threads=1
cargo test --locked --offline --no-fail-fast -p oxide-tile-provider-sys -p oxide-tile-provider --lib -- --test-threads=2
```

- CLI 图中能找到 libnvvm-sys 和 nvjitlink-sys，没有 cuda-bindings、cuda-core 或 cuda-async。CLI 的 324 项与生成器的 341 项都通过。独立的 [check 模式](packages/cuda-intrinsics-gen/371-generate.rs.md) 返回 `generated intrinsic outputs are current`，涵盖漏登记输入、格式化后的预期输出和带标记的陈旧输出。
- **同名同版本，两个来源。** 最初直接选 `-p oxide-artifacts` 时 Cargo 报 ambiguous。候选一个来自 crates.io，一个来自本地 path，均为 0.2.1。使用上面的 `cargo pkgid` 选择树内包后，这组 11 个包通过 183 项、默认忽略 13 项。lean-exporter 在该命令中有 0 个库内用例。没有改动依赖清单。
- **这些被忽略的测试能在本机跑。** 单独启用上面 13 项后，finalizer 7 项、libNVVM 2 项、nvJitLink 4 项均通过。包含实际编译、坏输入诊断、内核缺失检测、资源报告和并发汇编，不能与此前标为忽略的 CUTLASS 项混为一组。
- **文档与默认构建的差异。** 未设置 `TILEIR_LINKAGE_PROVIDER_INCLUDE_DIR`，实际走[复制现成绑定](packages/oxide-tile-provider-sys/1499-build.rs.md)的分支，provider-sys 3 项、provider 15 项全部通过。未读取外部私有头、未重新生成 ABI、未用仓库锁文件中提到的其他版本汇编器做加载实验。

## Windows 上一处可复现的测试路径问题

```powershell
cargo test --locked --offline --no-fail-fast -p dialect-mir -p mir-transforms -p mir-lower -p llvm-export -p lean-exporter -p cuda-oxide-mlir-export --tests -- --test-threads=2
```

原样运行共 1,150 项通过、1 项失败、1 项忽略。这里面有 577 个库或二进制内部测试与前面的命令存在交集。单看 32 个集成测试目标，573 项通过、1 项失败、1 项忽略。Lean 导出集成用例通过 53 项。忽略项是需要指定 CUTLASS Python 环境的 proxy fence 验证。

**复现单个失败**

```powershell
cargo test --locked --offline -p llvm-export --test export_test debug_info::llvm_as_verifies_the_placement_selected_for_its_major -- --exact --nocapture
```

[工具发现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/debug_info.rs#L3120-L3180) 能找到 Rust 1.99.1 自带的 LLVM 23。真正报错的是 [run_llvm_as 的输出目标](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/llvm-export/tests/export_test/debug_info.rs#L3213-L3227)。代码为 `-o /dev/null`，本机在第一个应接受的模块上返回 `no such file or directory`。

**如何排除 IR 自身问题**

用同一次 Cargo 构建产生的依赖、同一个 rustc 版本和工作目录，把测试目标原样编成一份，再在仓库外的临时测试副本中只改 L3221，编成另一份。两次都用 `--exact` 选择同一用例，并保留 stderr 断言。差异为

```diff
-        .arg("/dev/null")
+        .arg("-")
```

原版退出 101，复现同一失败。临时副本退出 0，1 通过、109 过滤，没有进入工具缺失的跳过分支。`Command::output()` 已经单独捕获 stdout 和 stderr，可以让前者接收 bitcode。用例仍需证明应接受的形式没有无效调试信息警告，另一形式出现指定的验证器拒绝消息。这个对照支持“输出路径导致本机失败”，未将原快照算作全绿。文件内其余四处也写了相同路径，是否触发还取决于各处找工具的逻辑。

## 在 Windows 补上仅 Unix 运行的 LLVM 目标表检查

[目标表入口](packages/cuda-target-spec/README.md) 的最后三个后端实验在 `cfg(unix)` 下，本机前述 13 项测试没有运行它们。我按同一 IR、同一 Rust 工具链的 llc.exe 单独重做。LLVM 报告 `23.1.1-rust-1.99.1-stable`。28 个默认目标全部同时匹配输出的 `.target` 和 `.version`。另测八个显式组合，拒绝时还核对了 `Minimum required PTX version` 诊断。

| 目标 | 接受的显式 PTX | 被拒绝的显式 PTX |
| --- | --- | --- |
| sm_90a | 8.0 | 7.8 |
| sm_103a | 8.8 | 8.6 |
| sm_120 | 8.7 | 未测 |
| sm_120a | 8.7 | 未测 |
| sm_120f | 8.8 | 8.7 |

下面是在仓库中可复跑的精简 PowerShell 版本，复核 28 个默认值和最后一行的两个显式输入。最后的负例会输出 LLVM 诊断，预期拒绝后再跑正例。临时目录保留文本以便查看。这里测的是编译工具的目标选择，没有在某张卡上运行这 28 种内核。


```powershell
$sysroot = rustc +1.99.1 --print sysroot
$hostTriple = ((rustc +1.99.1 -vV | Select-String '^host: ').Line -split ' ')[1]
$llc = Join-Path $sysroot "lib/rustlib/$hostTriple/bin/llc.exe"
$probe = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
New-Item -ItemType Directory -Path $probe | Out-Null
$ir = Join-Path $probe 'probe.ll'
@'
target triple = "nvptx64-nvidia-cuda"
define void @probe() {
entry:
  ret void
}
'@ | Set-Content -Encoding ascii -LiteralPath $ir
$src = git show b6464743ab49bf4fc058e22fd180bc52c0556fcd:cuda-oxide/crates/cuda-target-spec/src/lib.rs
$table = $src[311..452] -join ' '
$rows = [regex]::Matches($table, "capability: (\d+),\s*suffix: (?:None|Some\('([af])'\)),\s*floor: (\d+)")
if ($rows.Count -ne 28) { throw 'unexpected target count' }
foreach ($row in $rows) {
    $arch = 'sm_' + $row.Groups[1].Value + $row.Groups[2].Value
    $path = Join-Path $probe "$arch.ptx"
    & $llc -mtriple=nvptx64-nvidia-cuda "-mcpu=$arch" -filetype=asm $ir -o $path
    if ($LASTEXITCODE) { throw $arch }
    $text = Get-Content -Raw -LiteralPath $path
    $version = [regex]::Match($text, '(?m)^\.version (\d+)\.(\d+)')
    $target = [regex]::Match($text, '(?m)^\.target (\w+)')
    $floor = 10 * [int]$version.Groups[1].Value + [int]$version.Groups[2].Value
    if (($floor -ne [int]$row.Groups[3].Value) -or ($target.Groups[1].Value -ne $arch)) { throw $arch }
}
"28 matched. PTX files are in $probe"
& $llc -mtriple=nvptx64-nvidia-cuda -mcpu=sm_120f '-mattr=+ptx87' -filetype=asm $ir -o (Join-Path $probe 'negative.ptx')
if ($LASTEXITCODE -eq 0) { throw 'unexpected acceptance of sm_120f with PTX 8.7' }
& $llc -mtriple=nvptx64-nvidia-cuda -mcpu=sm_120f '-mattr=+ptx88' -filetype=asm $ir -o (Join-Path $probe 'positive.ptx')
if ($LASTEXITCODE) { throw 'unexpected rejection of sm_120f with PTX 8.8' }
```

## 库与可执行文件可能来自不同 Toolkit

在有 12.8 和 13.0 的 Windows 机器上，直接导入[路径发现模块](packages/cuda-toolkit-discovery/README.md)列出候选，只保留确实为文件的路径。以下列的是首个已有文件来自哪个版本。改变安装根时不动 PATH，重复运行两次结果一致。

| 当前进程中的设置 | libNVVM | nvJitLink | libdevice.10.bc | ptxas | nvcc |
| --- | --- | --- | --- | --- | --- |
| 原有环境 | 13.0 | 13.0 | 13.0 | 13.0 | 13.0 |
| 只改 CUDA_TOOLKIT_PATH 为 12.8 根目录 | 12.8 | 12.8 | 12.8 | 13.0 | 13.0 |

这个实验没有执行这些候选工具，也没有装入 DLL。它能说明搜索优先级可能导致混用版本。要检查一次实际链接，还须核对调用端的版本过滤和装入记录。

把下面的 `probe.rs` 放到与 `cuda-rust` 并排的新目录中。使用可运行 `rustc` 的 Windows 开发者 PowerShell，确保 `CUDA_PATH_V12_8` 已指向另一份有效安装。

```rust
#[path = "../cuda-rust/cuda-oxide/crates/cuda-toolkit-discovery/src/lib.rs"]
mod find;
fn main() {
    let target = "x86_64-pc-windows-msvc";
    for (name, choices) in [
        ("nvvm", find::libnvvm_dll_candidates(target)),
        ("nvJitLink", find::nvjitlink_dll_candidates(target)),
        ("bitcode", find::libdevice_candidates(target)),
        ("ptxas", find::toolkit_executable_candidates("ptxas", target)),
        ("nvcc", find::toolkit_executable_candidates("nvcc", target)),
    ] {
        let first = choices.iter().find(|p| p.is_file());
        println!("{name} {first:?}");
    }
}
```

```powershell
if (-not $env:CUDA_PATH_V12_8) { throw 'Need a second toolkit at CUDA_PATH_V12_8' }
rustc --edition 2024 -A dead_code probe.rs -o probe.exe
if ($LASTEXITCODE) { throw 'Build failed' }
$previous = $env:CUDA_TOOLKIT_PATH
try {
    .\probe.exe
    $env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH_V12_8
    .\probe.exe
} finally { $env:CUDA_TOOLKIT_PATH = $previous }
```
