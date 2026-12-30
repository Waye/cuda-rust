# 逐段阅读时的验证记录

以下是在学习分支快照代码上、Windows MSVC、RTX 5070 Laptop GPU 和 CUDA Toolkit 13.0 的补充验证。测试按 Cargo 测试入口计数，不与[上版清单](../atlas/tests.md)相加。配置要求与[实验环境](../lab/experiment.md)一致。脚本没有修改工具链默认值。

<a id="decisions"></a>

## 跨层设计、性能优化与编译决策

[决策实验](../map/decisions.md)沿用固定快照 `b6464743`。每题在“核查范围与证据”中列出命令。主机绑定用 CUDA 13.0，cuTile 的设备汇编另用 [tileiras 13.5.79](decision-lab.md#case-03)。下表只累计 Rust 测试，不含额外的数值对照与 Python 脚本。同一目标中相同名称的 Rust 用例只计一次。这里不累加之前专题的测试数。[独立实验](decision-lab.md)单列设备与主机观察。

| 问题 | 涉及文件 | 新读行 | 新读段 | 新计通过测试 |
| --- | ---: | ---: | ---: | ---: |
| [01 线程块形状](../map/decisions.md#step-01) | 5 | 314 | 16 | 14 |
| [02 调优复测](../map/decisions.md#step-02) | 5 | 648 | 21 | 102 |
| [03 张量与指针](../map/decisions.md#step-03) | 7 | 460 | 20 | 20 |
| [04 字段与填充](../map/decisions.md#step-04) | 5 | 494 | 20 | 21 |
| [05 共享指针宽度](../map/decisions.md#step-05) | 5 | 466 | 19 | 28 |
| [06 局部数组代价](../map/decisions.md#step-06) | 6 | 506 | 19 | 40 |
| [07 增量构建](../map/decisions.md#step-07) | 5 | 494 | 20 | 27 |
| [08 乘加舍入](../map/decisions.md#step-08) | 6 | 410 | 20 | 11 |
| [09 访存顺序](../map/decisions.md#step-09) | 5 | 419 | 19 | 25 |
| [10 共享内存](../map/decisions.md#step-10) | 5 | 405 | 21 | 11 |
| [11 缓存发布](../map/decisions.md#step-11) | 6 | 494 | 24 | 5 |
| [12 注意力合并](../map/decisions.md#step-12) | 6 | 582 | 26 | 14 |
| [13 工作线程束](../map/decisions.md#step-13) | 7 | 440 | 24 | 13 |
| [14 图重放](../map/decisions.md#step-14) | 6 | 525 | 25 | 11 |
| [15 量化尺度](../map/decisions.md#step-15) | 6 | 656 | 29 | 10 |
| [16 点积导出](../map/decisions.md#step-16) | 6 | 643 | 24 | 9 |
| [17 指针重定位](../map/decisions.md#step-17) | 7 | 754 | 26 | 28 |
| [18 专家分组](../map/decisions.md#step-18) | 5 | 797 | 32 | 7 |
| [19 异步补零](../map/decisions.md#step-19) | 7 | 870 | 28 | 15 |
| [20 片段顺序](../map/decisions.md#step-20) | 7 | 692 | 27 | 20 |
| [21 预填充时序](../map/decisions.md#step-21) | 6 | 797 | 35 | 15 |
| 合计（文件去重） | 123 | 11,866 | 495 | 446 |

<a id="optimization"></a>

## CuTe 与编译器优化核对记录

[优化专题](../map/optimization.md)依照快照 `b6464743`。按批次列出实跑通过的测试和新读范围。点问题，在“核查范围与证据”中查看命令、过滤条件与限制。单元测试不衡量 GPU 性能。

| 问题 | 涉及文件 | 新读行 | 新读段 | 通过测试 |
| --- | ---: | ---: | ---: | ---: |
| [01 两圈屏障](../map/optimization.md#step-01) | 7 | 472 | 16 | 3 |
| [02 缩放值配对](../map/optimization.md#step-02) | 7 | 561 | 20 | 10 |
| [03 张量内存寿命](../map/optimization.md#step-03) | 6 | 415 | 19 | 16 |
| [04 识别真实定义](../map/optimization.md#step-04) | 7 | 577 | 20 | 21 |
| [05 按值传描述符](../map/optimization.md#step-05) | 7 | 643 | 21 | 24 |
| [06 循环展开](../map/optimization.md#step-06) | 6 | 674 | 22 | 78 |
| [07 异步累加器](../map/optimization.md#step-07) | 5 | 488 | 16 | 56 |
| [08 合并原子加](../map/optimization.md#step-08) | 6 | 513 | 19 | 31 |
| [09 目标架构交集](../map/optimization.md#step-09) | 7 | 618 | 19 | 54 |
| [10 移动边界检查](../map/optimization.md#step-10) | 5 | 697 | 21 | 36 |
| [11 嵌套分派](../map/optimization.md#step-11) | 7 | 627 | 22 | 35 |
| [12 字节码验证](../map/optimization.md#step-12) | 6 | 438 | 20 | 69 |
| [13 常驻调度](../map/optimization.md#step-13) | 6 | 628 | 22 | 19 |
| [14 注意力布局](../map/optimization.md#step-14) | 8 | 489 | 24 | 20 |
| [15 在线 softmax](../map/optimization.md#step-15) | 6 | 570 | 24 | 23 |
| [16 枚举判别值](../map/optimization.md#step-16) | 6 | 638 | 23 | 73 |
| [17 保留断言](../map/optimization.md#step-17) | 7 | 614 | 25 | 15 |
| [18 跨模块链接](../map/optimization.md#step-18) | 6 | 513 | 22 | 42 |
| 合计（文件去重） | 115 | 10,175 | 375 | 625 |

<a id="two-modules"></a>

### 双模块实验　能导出 PTX，是否已经能运行？

对应[第 18 题](../map/optimization.md#step-18)。模块 A 含一个内核 `entry_sum`，调用另一个模块 B 内的普通设备函数 `from_b(x) = x + 17`。保留入口和传参方式，只改变链接时是否提供 B。A 与 B 分别编译成 LTOIR，再交给同一个链接器。

本机使用 Windows、CUDA Toolkit 13.0 和 RTX 5070 Laptop GPU。以 `sm_120` 为目标，A 和 B 分别得到 2,356 和 2,100 字节的 LTOIR。下表记录本机输出，大小可能受工具版本影响。

| 提供的模块 | 要求的产物 | 实际观察 | 能下的结论 |
| --- | --- | --- | --- |
| 只有 A | PTX | 795 字节，包含 `.extern .func` 和 `from_b` | 外部符号仍待解析。这里只检查文本。 |
| 只有 A | cubin | 在链接完成阶段报告 `Unresolved extern function 'from_b'` | 此时没有可以直接装载的 cubin。 |
| A 与 B | PTX | 550 字节，只含一个入口。能看到加 17 和全局写回 | 通过驱动装载这份 PTX，输入 25，读回 42。 |
| A 与 B | cubin | 5,176 字节，镜像结构通过检查，入口表只有 `entry_sum` | 直接装载，输入 25，也读回 42。 |
| A 与 B | 两种产物 | 把 `from_b` 也列为预期入口，均返回 `MissingKernels`，存在的入口数为 1 | 函数定义能供链接器使用，不代表它可独立启动。 |

只启动一个线程，给一个 i32 的输出缓冲区预写 −777。两种完整产物各自装载、查找函数、启动、同步再读取。这个实验从手写 NVVM IR 开始，覆盖模块编译、链接、入口检查和设备执行。Rust 前端的名称还原由另一组测试覆盖。这里没有测量吞吐，也没有在该设备上运行 SM100 注意力内核。实验不计入上表的测试数。

<details>
<summary>展开 SM120 复验程序和 Windows 命令</summary>

在含本页的学习分支中进入 `cuda-oxide` 目录执行。本实验用到的库源码与 `b6464743` 一致。下方命令从本页提取 Rust 代码到新临时目录。需要本机已缓存两个工作区的 Cargo 依赖，`CUDA_PATH` 指向 CUDA 13.0，`LIBCLANG_PATH` 指向含 `libclang.dll` 的目录，0 号设备能运行该目标。`cuda-core` 属于上层工作区，所以分别构建两个库，共用 `cuda-oxide/target`。单独链接 A 为 cubin 时报错是预期的对照，程序会核对其中的函数名。

```powershell
$work = Join-Path ([IO.Path]::GetTempPath()) ("cuda-pair-" + [guid]::NewGuid().ToString("N"))
[void][IO.Directory]::CreateDirectory($work)
$page = Get-Content -Encoding utf8 -Raw -LiteralPath "../rust-from-zero/cuda-study/walk/checks.md"
$sample = [regex]::Match($page, '(?s)<!-- pair-sm120 -->\s*\x60{3}rust\s*\r?\n(.*?)\r?\n\x60{3}')
if (-not $sample.Success) { throw "Missing Rust example" }
[IO.File]::WriteAllText("$work\pair_sm120.rs", $sample.Groups[1].Value, [Text.UTF8Encoding]::new($false))
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo build --offline --locked -j 1 -p cuda-artifact-finalizer
if ($LASTEXITCODE) { throw "Finalizer build failed" }
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "Cargo build failed" }
rustc --edition=2021 "$work\pair_sm120.rs" -L dependency=target/debug/deps --extern cuda_artifact_finalizer=target/debug/libcuda_artifact_finalizer.rlib --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$work\pair_sm120.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$work\pair_sm120.exe"
if ($LASTEXITCODE) { throw "Unexpected link or launch result" }
```

<!-- pair-sm120 -->
```rust
use cuda_artifact_finalizer::{
    cubin_entry_names, is_valid_cubin, ptx_entry_names, FinalizationOptions, Finalizer,
    FinalizerError, FinalizerOutput, NamedInput,
};
fn module(text: &str) -> String {
    format!(
        r#"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"
{text}
!nvvmir.version = !{{!0}}
!0 = !{{i32 2, i32 0, i32 3, i32 2}}
"#
    )
}
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let caller = module(
        r#"
@llvm.used = appending global [1 x ptr] [ptr @entry_sum], section "llvm.metadata"
declare i32 @from_b(i32)
define void @entry_sum(ptr %out, i32 %x) {
  %y = call i32 @from_b(i32 %x)
  store i32 %y, ptr %out, align 4
  ret void
}
!nvvm.annotations = !{!1}
!1 = !{ptr @entry_sum, !"kernel", i32 1}
"#,
    );
    let provider = module(
        r#"
define i32 @from_b(i32 %x) {
  %y = add i32 %x, 17
  ret i32 %y
}
"#,
    );
    let f = Finalizer::discover()?;
    let opts = FinalizationOptions::new("sm_120".parse()?);
    let a = f
        .compiler()
        .compile_nvvm_ir_to_ltoir("a.ll", caller.as_bytes(), &opts)?;
    let b = f
        .compiler()
        .compile_nvvm_ir_to_ltoir("b.ll", provider.as_bytes(), &opts)?;
    let modules = [
        NamedInput::new("a.ltoir", &a),
        NamedInput::new("b.ltoir", &b),
    ];
    println!("A and B LTOIR: {} {} bytes", a.len(), b.len());
    let ctx = cuda_core::Context::new(0)?;
    let stream = ctx.new_stream()?;
    for output in [FinalizerOutput::Cubin, FinalizerOutput::Ptx] {
        let image = f.link_ltoir(&modules, &opts, output, &["entry_sum"])?;
        let names = match output {
            FinalizerOutput::Ptx => {
                let s = std::str::from_utf8(&image)?;
                for line in s.lines().filter(|s| {
                    s.contains(".entry")
                        || s.contains("from_b")
                        || s.contains("17;")
                        || s.contains("st.global")
                }) {
                    println!("{}", line.trim());
                }
                ptx_entry_names(&image)
            }
            FinalizerOutput::Cubin => {
                assert!(is_valid_cubin(&image));
                cubin_entry_names(&image)
            }
        };
        assert_eq!(names.as_deref(), Some(&[String::from("entry_sum")][..]));
        println!("{output:?} linked {} bytes {names:?}", image.len());
        let m = ctx.load_module_from_image(&image)?;
        let fun = m.load_function("entry_sum")?;
        let buffer = cuda_core::DeviceBuffer::from_host(&stream, &[-777_i32])?;
        let mut ptr = buffer.cu_deviceptr();
        let mut x = 25_i32;
        let mut args = [
            std::ptr::from_mut(&mut ptr).cast(),
            std::ptr::from_mut(&mut x).cast(),
        ];
        // SAFETY: 同一上下文，只发一个线程。两个槽分别存设备地址和 i32。
        // 输出缓冲区保留到流完成，一次写入一个 i32。
        unsafe {
            cuda_core::launch_kernel_on_stream(&fun, (1, 1, 1), (1, 1, 1), 0, &stream, &mut args)?;
        }
        stream.synchronize()?;
        let result = buffer.to_host_vec(&stream)?;
        println!("{output:?} input {x} output {result:?}");
        assert_eq!(result, [42]);
        let missing = f
            .link_ltoir(&modules, &opts, output, &["entry_sum", "from_b"])
            .unwrap_err();
        assert!(
            matches!(missing, FinalizerError::MissingKernels{ref missing,present:1,..} if missing==&["from_b"])
        );
        println!("{output:?} helper as kernel: rejected");
        let alone = f.link_ltoir(&modules[..1], &opts, output, &["entry_sum"]);
        match output {
            FinalizerOutput::Cubin => {
                let error = alone.unwrap_err();
                println!("A alone: {error}");
                assert!(error.to_string().contains("from_b"));
            }
            FinalizerOutput::Ptx => {
                let blob = alone?;
                let ptx = std::str::from_utf8(&blob)?;
                println!("A alone: {} bytes", blob.len());
                assert!(ptx
                    .lines()
                    .any(|line| line.contains(".extern") && line.contains("from_b")));
            }
        }
    }
    Ok(())
}
```

</details>

<a id="compiler-trace"></a>

## 编译追踪核对记录

沿[八个问题](../map/compiler.md)逐批核对快照 `b6464743`。前七批在 `cuda-oxide` 使用 Rust 1.99.1，最后一批在 `cutile-rs` 使用 Rust 1.98.0。构建与测试各开一个任务。下面只计这轮实际通过的测试，命令与过滤词收在每个问题下方。

| 重点 | 涉及文件 | 新读行 | 新读段 | 通过测试 |
| --- | ---: | ---: | ---: | ---: |
| [01 分支选择](../map/compiler.md#step-01) | 5 | 942 | 28 | 5 |
| [02 切片与别名](../map/compiler.md#step-02) | 6 | 485 | 13 | 9 |
| [03 消除局部槽](../map/compiler.md#step-03) | 5 | 700 | 19 | 22 |
| [04 指针偏移](../map/compiler.md#step-04) | 6 | 438 | 14 | 7 |
| [05 后端选择](../map/compiler.md#step-05) | 5 | 971 | 20 | 23 |
| [06 泛型入口](../map/compiler.md#step-06) | 5 | 955 | 21 | 16 |
| [07 主机传参](../map/compiler.md#step-07) | 5 | 760 | 17 | 15 |
| [08 cuTile 缓存](../map/compiler.md#step-08) | 7 | 932 | 23 | 21 |
| **去重合计** | **41** | **6,183** | **155** | **118** |

`body.rs`、`facts.rs` 和 `memory.rs` 各有两批选读，区间互不重复。以上 41 个文件中只有 2 个覆盖全文，其他 39 个只读了相关片段。没有运行整仓测试或用这些结果推算 GPU 吞吐量。

### 在 Windows 上观察磁盘缓存命中

本机安装的 CUDA 13.0 缺少 cuTile 所需的 `tileiras`。这里让测试程序兼任模拟汇编器。父进程调用仓库的序列化和磁盘缓存接口。子进程解码 143 字节的最小内核，累计调用次数，写入带序号的测试数据。全程不装载模拟镜像。这个实验在上表 118 项之外单列。

首次、重复、改选项、截短原条目、复用修复结果和手动调用恢复函数后，累计汇编次数分别是 **1、1、2、3、3、4**。命中省去汇编。恢复时即使原键曾经命中，也绕开缓存读。实际设备驱动会不会拒绝某个 cubin 不在这个实验范围内。

<details>
<summary>展开 PowerShell 复验程序</summary>

在仓库的 `cutile-rs` 目录使用 PowerShell 7。需已缓存 Cargo 依赖，按本机安装位置配置 `CUDA_TOOLKIT_PATH`、`LIBCLANG_PATH` 和所需的 libffi 路径。以下程序只在新建的临时目录里读写实验缓存，最后打印该目录。测试不会接触默认 JIT 缓存。

```powershell
& {
    $ErrorActionPreference = 'Stop'
    $lab = Join-Path ([IO.Path]::GetTempPath()) ("cutile-l2-" + [guid]::NewGuid().ToString("N"))
    [void][IO.Directory]::CreateDirectory($lab)
    $oldFolder = $env:CUTILE_PROBE_FOLDER
    $oldPath = $env:PATH
    try {
        $env:CUTILE_PROBE_FOLDER = $lab
        $toolkit = $env:CUDA_TOOLKIT_PATH
        if (!$toolkit) { $toolkit = $env:CUDA_PATH }
        if ($env:LIBFFI_BIN_DIR) { $env:PATH += ";" + $env:LIBFFI_BIN_DIR }
        $libs = @{}
        cargo build --offline --locked -j 1 -p cutile-compiler --lib --message-format=json-render-diagnostics |
            ForEach-Object {
                $a = $_ | ConvertFrom-Json
                if ($a.reason -eq 'compiler-artifact' -and $a.target.name -in 'cutile_compiler','cutile_ir') {
                    $libs[$a.target.name] = $a.filenames | Where-Object { $_ -like '*.rlib' } | Select-Object -First 1
                }
            }
        if ($LASTEXITCODE -ne 0 -or !$libs.cutile_compiler -or !$libs.cutile_ir) {
            throw "Failed to build the two libraries"
        }
        $source = @'
use cutile_compiler::{
    cuda_tile_runtime_utils::{self as rt, Stage2Source, TileirasOptions, ToolkitCapabilities},
    jit_cache::{self, FileSystemJitStore, JitStore},
};
use cutile_ir::{
    builder::{OpBuilder, append_op, build_single_block_region},
    bytecode::{BytecodeVersion as V, Opcode},
    capabilities::TargetCapabilities,
    ir::*,
    toolchain::negotiate_bytecode_version,
};
use std::{env, fs, path::PathBuf, sync::Arc};

fn sample(v: V) -> Vec<u8> {
    let mut module = Module::new("cache_probe");
    let (region, block, _) = build_single_block_region(&mut module, &[]);
    let (return_op, _) = OpBuilder::new(Opcode::Return, Location::Unknown).build(&mut module);
    append_op(&mut module, block, return_op);
    let (entry, _) = OpBuilder::new(Opcode::Entry, Location::Unknown)
        .attr("sym_name", Attribute::String("probe".into()))
        .attr(
            "function_type",
            Attribute::Type(Type::Func(FuncType {
                inputs: vec![],
                results: vec![],
            })),
        )
        .region(region)
        .build(&mut module);
    module.functions.push(entry);
    let (bc, _) = rt::serialize_tile_ir_bytecode_for_version(&module, v).unwrap();
    assert!(cutile_ir::decode_bytecode(&bc).unwrap().contains("probe"));
    bc
}

fn main() {
    let base = PathBuf::from(env::var_os("CUTILE_PROBE_FOLDER").unwrap());
    let counter = base.join("launches");
    let count = || -> usize {
        fs::read_to_string(&counter)
            .unwrap_or_default()
            .parse()
            .unwrap_or(0)
    };
    let args = env::args().skip(1).collect::<Vec<_>>();
    if !args.is_empty() {
        if args[0] == "--version" {
            println!("simulated assembler v1");
            return;
        }
        if args[0] == "--list-versions" {
            println!("13.2\n13.3");
            return;
        }
        let k = args.iter().position(|a| a == "-o").unwrap();
        let bytes = fs::read(&args[k + 2]).unwrap();
        assert!(
            cutile_ir::decode_bytecode(&bytes)
                .unwrap()
                .contains("probe")
        );
        let n = count() + 1;
        fs::write(&counter, n.to_string()).unwrap();
        fs::write(&args[k + 1], format!("test-payload-{n}")).unwrap();
        return;
    }
    let exe = env::current_exe().unwrap();
    let negotiated = negotiate_bytecode_version(&exe, None).unwrap();
    assert_eq!(negotiated, V::V13_3);
    assert!(negotiate_bytecode_version(&exe, Some("13.4".as_ref())).is_err());
    let caps = ToolkitCapabilities {
        tileiras: exe,
        tileiras_version: "simulated assembler v1",
        target: TargetCapabilities::new(negotiated, "sm_90"),
        driver_version: 0,
    };
    let store = Arc::new(FileSystemJitStore::new(base.join("store")).unwrap());
    jit_cache::enable(store.clone());
    let bc = sample(negotiated);
    let opts = TileirasOptions::default();
    let request =
        |o: &TileirasOptions| rt::compile_bytecode_cached_with_toolkit(&bc, o, &caps).unwrap();
    let (first, src) = request(&opts);
    assert!(matches!(src, Stage2Source::Tileiras));
    assert_eq!(count(), 1);
    println!(
        "13.3 negotiated, 13.4 override rejected, real bytecode {} bytes, cold calls {}",
        bc.len(),
        count()
    );
    let (second, src) = request(&opts);
    let Stage2Source::DiskCache { key, .. } = src else {
        panic!("expected a hit")
    };
    assert_eq!(first, second);
    assert_eq!(count(), 1);
    println!("warm calls {}", count());
    let other = TileirasOptions {
        sanitize_memcheck: true,
        ..opts.clone()
    };
    assert!(matches!(request(&other).1, Stage2Source::Tileiras));
    assert_eq!(count(), 2);
    println!("changed flag calls {}", count());
    store.delete(&key).unwrap();
    store.put(&key, b"short").unwrap();
    let (replaced, src) = request(&opts);
    assert!(matches!(src, Stage2Source::Tileiras));
    assert_eq!(count(), 3);
    assert_ne!(first, replaced);
    println!("truncated entry calls {}", count());
    let (roundtrip, src) = request(&opts);
    assert_eq!(roundtrip, replaced);
    assert_eq!(count(), 3);
    println!("repaired hit calls {}", count());
    let Stage2Source::DiskCache {
        store: received,
        key: hitkey,
    } = src
    else {
        panic!("expected a repaired hit")
    };
    assert_eq!(key, hitkey);
    let retry = rt::recompile_after_disk_rejection_with_toolkit(
        received.as_ref(),
        &hitkey,
        &bc,
        &opts,
        &caps,
    )
    .unwrap();
    assert_ne!(retry, roundtrip);
    assert_eq!(count(), 4);
    assert!(store.get(&key).unwrap().is_none());
    println!("forced recovery calls {}, old entry absent", count());
    jit_cache::disable();
}
'@
        $probe = Join-Path $lab "probe.rs"
        $exe = Join-Path $lab "probe.exe"
        [IO.File]::WriteAllText($probe, $source, [Text.UTF8Encoding]::new($false))
        $deps = Split-Path -Parent $libs.cutile_ir
        $flags = @('--edition','2024','-C','debuginfo=0','-C','codegen-units=1',
            '--extern',"cutile_compiler=$($libs.cutile_compiler)",'--extern',"cutile_ir=$($libs.cutile_ir)",
            '-L',"dependency=$deps",'-L',"native=$toolkit\lib\x64")
        if ($env:LIBFFI_LIB_DIR) { $flags += @('-L',"native=$env:LIBFFI_LIB_DIR") }
        rustc @flags -o $exe $probe
        if ($LASTEXITCODE -ne 0) { throw "Failed to build probe" }
        & $exe
        if ($LASTEXITCODE -ne 0) { throw "Probe failed" }
    } finally {
        $env:PATH = $oldPath
        $env:CUTILE_PROBE_FOLDER = $oldFolder
        Write-Output "Test directory $lab"
    }
}
```

</details>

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

## 宿主与设备边界的实测

### 设备独立构建

按 [原检查脚本](others/4925-check-device-only-build.sh.md)的两个条件，在单独的 Windows PowerShell 子进程使用 1.99.1 和已有离线依赖测试。子进程移除所有名称以 CUDA 开头的环境变量，并在工作树外使用新的目标目录。机器上仍安装 Toolkit，PATH 中也可能存在其工具，所以另行核对依赖图。

```powershell
# 从仓库根目录运行。环境调整只在此子进程内有效。
Get-ChildItem Env:CUDA* | ForEach-Object { [Environment]::SetEnvironmentVariable($_.Name, $null, 'Process') }
$env:CARGO_TARGET_DIR = Join-Path $env:TEMP ("device-fixture-" + [guid]::NewGuid())
$manifest = "cuda-oxide/crates/cuda-macros/tests/device-only/Cargo.toml"
$meta = cargo +1.99.1 metadata --locked --offline --format-version 1 --manifest-path $manifest | ConvertFrom-Json
if ($LASTEXITCODE) { throw 'Cannot read locked graph' }
$names = $meta.packages.name
if ($names.Count -lt 4 -or @($names | Where-Object { $_ -in @("cuda-host","cuda-core","cuda-bindings") }).Count) { throw 'Unexpected host dependency graph' }
cargo +1.99.1 check --locked --offline --manifest-path $manifest
if ($LASTEXITCODE) { throw 'Type check failed' }
```

本次元数据中有 21 个包记录，包含两个版本的 syn。没有这三个主机包，两种宏入口都通过了类型检查。脚本注释中的历史 8 项无需照搬到这个快照。另在独立的 [pair-layout](others/5594-Cargo.toml.md) 清单执行 `cargo +1.99.1 test --locked --offline --manifest-path rust-from-zero/module/Cargo.toml`，5 个集成测试和 1 个文档测试全部通过。

### 六个跨包程序

在 `cuda-oxide` 下用已经构建的 `target/debug/cargo-oxide.exe`，每项执行 `.\target\debug\cargo-oxide.exe run <示例名>`。沿用上面的 Windows、CUDA 13.0 与 1.99.1 环境，本组均实际运行并读回 GPU 结果。以下每行是一份示例程序，与单元测试套件分开统计。

| 示例 | 实测与判读 |
| --- | --- |
| [cross_crate_recursion](others/1747-main.rs.md) | 求和返回 136。配置为一块 256 线程，只有一个结果位置。没有测量各线程真实指令次数。 |
| [extern_crate_closure](others/1962-main.rs.md) | 1000 处结果与宿主参考一致。参考复用相同的两个辅助函数。 |
| [cuda_module_in_lib](others/1760-main.rs.md) | 检出 cuda_module_in_lib 和 module-kernels 两份包，库里的缩放与加法、应用里的 iota 都通过。 |
| [cross_crate_embedded](others/1730-main.rs.md) | 库声明的 scale 在应用侧实例化，f32 与 i32 两种调用验证通过。 |
| [cross_crate_kernel](others/1736-main.rs.md) | 五组调用通过，涵盖两种 scale、加法、辅助函数和常量参数 4 与 8。 |
| [cross_crate_merged_symbols](others/1741-main.rs.md) | 正反两种合并顺序下各运行六个内核。两份动态共享内存声明和两份地址检查均通过，另跑 memcheck 报告 0 个错误。 |

```powershell
$examples = "crates/rustc-codegen-cuda/examples"
& "$examples/cuda_module_in_lib/target/release/cuda_module_in_lib.exe" --verify-bundles
& "$examples/cross_crate_kernel/target/release/cross_crate_kernel.exe" --verify-ptx
& "$examples/cross_crate_kernel/target/release/cross_crate_kernel.exe" --print-specializations
compute-sanitizer --tool memcheck --error-exitcode 33 "$examples/cross_crate_merged_symbols/target/release/cross_crate_merged_symbols.exe"
```

前两项分别在建立上下文前核对包名与四个 PTX 实例入口。这次没有进入“无 PTX 文本”的提前返回。名字输出包含两个不同的 `scale_TID_…` 和两个不同的 `add_const_TID_…`。后缀不作为未来构建的固定值。合并例子编译时的动态共享内存提示仍然存在，两个使用池的启动都显式传入 256 字节。

### 四个指令调用负例

同一环境下改用 `.\target\debug\cargo-oxide.exe build <示例名>`，只执行编译。四项都以 101 结束，逐项核对了第一条领域诊断。它们是有意拒绝的用例，不与正常运行通过的程序混计。

| 示例 | 从诊断确认的拒绝点 |
| --- | --- |
| [error_generated_intrinsic_abi](others/1897-main.rs.md) | v2 下的 i0001，后端只支持 v1 |
| [error_generated_intrinsic_unknown_id](others/1908-main.rs.md) | 已支持 v1，但账本没有 i9999 |
| [error_generated_intrinsic_callable](others/1900-main.rs.md) | 指令作为函数项交给 Fn 调用，不能在设备代码中这样传递 |
| [error_generated_intrinsic_fn_pointer](others/1903-main.rs.md) | 在 L14 把 i0001 转为函数指针，翻译阶段要求直接调用 |

前两项标题都包含 ABI mismatch，还需要看具体路径才能定位。后两项涉及的是已知指令，差异发生在调用形式。将“认识编号”和“允许调用形式”分开比单看退出码更有信息量。

### Rustlantis 的零长度区间对照

这是[生成器辅助区间表](others/rangemap-1097.md)的 CPU 侧结果，与 CUDA 缓冲区的空切片逻辑无关。用原始 abi 和 rangemap 源码直接构建 rlib，另以 `rustc --test` 执行后者随附的 4 个测试，全部通过。再用下面的独立探针查未覆盖的边界。

```rust
use abi::size::Size;
use rangemap::RangeMap;
fn main() {
    let mut empty = RangeMap::<u8>::new(Size::ZERO, 7);
    assert_eq!(empty.iter_mut(Size::ZERO, Size::ZERO).count(), 0);
    let read = std::panic::catch_unwind(|| empty.iter(Size::ZERO, Size::ZERO).count());
    assert!(read.is_err());
    let mut m = RangeMap::new(Size::from_bytes(16), 0);
    for (_, x) in m.iter_mut(Size::from_bytes(3), Size::from_bytes(6)) { *x = 1 }
    let v = m.iter(Size::from_bytes(5), Size::from_bytes(2))
        .map(|(s, v)| (s.bytes(), *v)).collect::<Vec<_>>();
    assert_eq!(v, [(3, 1)]);
}
```

将其存在与源码检出并排的试验目录中，命名为 `ranges.rs`，在该目录运行。

```powershell
$src = "../cuda-rust/cuda-oxide/crates/fuzzer/rustlantis"
rustc +1.99.1 --edition 2024 --crate-name abi --crate-type rlib $src/abi/src/lib.rs -o libabi.rlib
rustc +1.99.1 --edition 2024 --crate-type rlib --crate-name rangemap --extern abi=libabi.rlib $src/rangemap/src/lib.rs -o librangemap.rlib
rustc +1.99.1 --edition 2024 --extern abi=libabi.rlib --extern rangemap=librangemap.rlib ranges.rs -o probe_ranges.exe
.\probe_ranges.exe
rustc +1.99.1 --edition 2024 --test --crate-name check_ranges --extern abi=libabi.rlib $src/rangemap/src/lib.rs -o check_ranges.exe
.\check_ranges.exe
```

容量为零时，可写空查询返回 0 项。只读空查询仍在 L90 对末项做 unwrap，触发可被 catch_unwind 捕获的 panic。非空表的 [5,7) 查询返回相交块起点 3，与逐字节返回索引的直觉不同。

## 两个不相交的视图能在不同流上同时登记吗

在仓库根目录重跑主机库测试，第一条通过 49 项，第二条把默认忽略的两项单独在 GPU 上跑完。两项分别验证清零的同步以及释放流等待分配流的事件。后者核对 Record 和 Wait 的方向，没有追踪最终 free 发生在哪条流。

```powershell
cargo +1.98.0 test --locked --offline -p cuda-core --lib -- --test-threads=1
cargo +1.98.0 test --locked --offline -p cuda-core --lib device_buffer::gpu_fence_tests -- --ignored --test-threads=1
```

用上文独立临时项目，新建 `src/bin/permissions.rs`，运行 `cargo +1.98.0 run --offline --bin permissions`。下文在已有锁文件的情况下额外加了 `--locked`。1024 个 u32 分为不重叠的两半，地址相差 2048 字节，分配 ID 相同。真实调用设备清零和读回，两个流都来自设备 0 的同一上下文。中间 32 次只在 [访问表](packages/cuda-core/78-allocation.rs.md) 上试登记，未提交冲突写入或真正捕获图。

| 条件 | 组合数 | 实测拒绝数 |
| --- | ---: | ---: |
| 普通执行，同一条流 | 4 | 0 |
| 普通执行，两条流 | 4 | 3 |
| 至少一项带录图标记 | 24 | 0 |

位 0 和 1 表示前、后请求的写意图，位 2 表示不同流，位 3 和 4 为前、后请求的录图标志。实际仅 5、6、7 返回 DriverError 600。解除两个视图后，持有写租约时 `is_unique()` 为真，跨流读仍被拒绝，放下租约才通过。此处读写许可粒度是整块分配。测试结果无法证明重放无需重新拿租约。

```rust
use cuda_core::{Context, DeviceBuffer, DriverError};

fn main() -> Result<(), DriverError> {
    let context = Context::new(0)?;
    let a = context.new_stream()?;
    let b = context.new_stream()?;
    assert_ne!(a.cu_stream(), b.cu_stream());
    let buf = DeviceBuffer::<u32>::zeroed(&a, 1024)?;
    let left = buf.slice(0..512)?;
    let right = buf.slice(512..1024)?;
    assert_eq!(left.storage().allocation_id(), right.storage().allocation_id());
    assert_eq!(right.cu_deviceptr() - left.cu_deviceptr(), 2048);
    let mut blocked = Vec::new();
    for mask in 0..32 {
        let old_write = mask & 1 != 0;
        let new_write = mask & 2 != 0;
        let other = mask & 4 != 0;
        let old_record = mask & 8 != 0;
        let new_record = mask & 16 != 0;
        let old = left.storage().acquire(&a, old_write, old_record)?;
        let req = right.storage().acquire(
            if other { &b } else { &a }, new_write, new_record,
        );
        if req.is_err() {
            blocked.push(mask);
            println!("mask {mask} {:?}", req.as_ref().err());
        }
        drop(req);
        drop(old);
    }
    assert_eq!(blocked, [5, 6, 7]);
    let hold = left.storage().acquire(&a, true, false)?;
    assert!(!buf.storage().is_unique());
    drop(left);
    drop(right);
    assert!(buf.storage().is_unique());
    assert!(buf.storage().acquire(&b, false, false).is_err());
    drop(hold);
    assert!(buf.storage().acquire(&b, false, false).is_ok());
    assert_eq!(buf.to_host_vec(&b)?, vec![0; 1024]);
    println!("32 cases, {} refused, unique test ok", blocked.len());
    Ok(())
}

```

## 异步执行的三个独立问题

### 等待者消失后谁还活着

在根工作区运行 [取消与保活](packages/cuda-async/55-drop_in_flight.rs.md) 的 4 项测试和 [设备完成与通知](packages/cuda-async/60-reactor_correctness.rs.md) 的 6 项测试。将短自旋预算设为 0，避免短任务直接通过内联查询。以下三个设置各跑一次，单独进程使一次性缓存能够重新读环境。

```powershell
$env:CUDA_ASYNC_SPIN_BUDGET_US = '0'
foreach ($choice in @($null, 'spin', 'block')) {
    $env:CUDA_ASYNC_HOST_SYNC = $choice
    cargo +1.98.0 test --locked --offline --no-fail-fast -p cuda-async --test drop_in_flight --test reactor_correctness -- --test-threads=1
    if ($LASTEXITCODE) { throw 'async test failed' }
}
```

本机分别通过 4 + 6、4 + 6、4 + 6。共有 10 个不同测试用例。默认分支允许在注册失败后使用普通主机回调，成功输出无法证明每次都分配到了槽位。显式两种设置请求对应的主机回调策略。部分断言依靠[可控制的设备等待门](packages/cuda-async/61-gate.rs.md)，关闭期间丢弃 Future 仍保留设备资源，开门后才允许完成。另一些用例只检查读回的前 4096 字节，见对应笔记。

### 一个槽如何在两个线程间交接

以下代码块按独立 PowerShell 进程执行，第一条命令带 loom，后两条使用常规配置。

```powershell
$env:RUSTFLAGS = '--cfg loom'
cargo +1.98.0 test --locked -p cuda-async --lib loom_single_slot_handoff -- --nocapture --test-threads=1
$env:RUSTFLAGS = $null
cargo +1.98.0 test --locked --offline -p cuda-async --lib device_operation::execute_once_wait_tests -- --ignored --test-threads=1
cargo +1.98.0 test --locked --offline --no-fail-fast -p cuda-async --test concurrent_capture --test cuda_graph --test execute_once --test execution_lock -- --test-threads=1
```

- [单槽交接](packages/cuda-async/50-slot_table.rs.md) 的 loom 用例通过，构建提示 release 在本配置下未使用。模型含登记者、模拟设备写入及扫描者，不含 CUDA 驱动内存映射。没有在这里运行 Miri 或 TSan。
- 争用时等待者收到生产者错误这项 GPU 用例通过。另四组分别通过 2、12、19、7 项。阻塞再次进入和建立跨流事件是两个不同问题，前者控制同线程嵌套执行，后者控制设备访问先后。

### 减少唤醒是否能提升吞吐量

[作者报告](packages/cuda-async/33-REACTOR_AB_REPORT.md.md) 的方法写了三次取最佳，和实现一致。[源码 L641–648](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/slot_table.rs#L641-L648) 那一行注释却写成中位数。实际测试循环按吞吐量比较后保留最高的一轮。

```powershell
cargo +1.98.0 test --locked --offline -p cuda-async --release --lib ab_reactor_variants -- --nocapture --ignored --test-threads=1
```

本机原用例通过。按 AP、EP、AS、ES 顺序，饱和下输出 2.63、3.03、3.20、3.82，间歇下输出 2.76、3.61、3.36、2.80，单位为百万次登记每秒。这部分是 CPU 测试，标志由普通原子写入模拟。每次运行有 8 个登记者，每个发 15 万次。A 表示每次都通知扫描者，E 只在空转活时通知。P 允许空闲休眠，S 保持忙等。

**另一次采样**　在独立目录复用原始 run，改为每种配置预热一轮，再轮换顺序采五轮并保存逐次结果。第 0 轮不入表。此处是不同的测量批次，不能把上一段最佳值当成本表的最大值。

| 负载 | 策略 | 5 轮吞吐量（百万次每秒） | 中位数 | 最大值 | unpark 计数中位数 |
| --- | --- | --- | ---: | ---: | ---: |
| 饱和 | AP | 2.694、3.263、2.468、1.864、1.965 | 2.468 | 3.263 | 1,200,000 |
| 饱和 | EP | 3.481、4.007、2.225、2.201、1.982 | 2.225 | 4.007 | 8,091 |
| 饱和 | AS | 2.609、2.796、2.149、1.943、1.908 | 2.149 | 2.796 | 1,200,000 |
| 饱和 | ES | 2.838、3.509、3.554、2.098、2.089 | 2.838 | 3.554 | 8,372 |
| 间歇 | AP | 2.072、1.973、2.415、2.068、2.629 | 2.072 | 2.629 | 1,200,000 |
| 间歇 | EP | 2.346、2.500、2.557、2.793、3.864 | 2.557 | 3.864 | 8,403 |
| 间歇 | AS | 2.313、1.991、2.159、3.672、3.062 | 2.313 | 3.672 | 1,200,000 |
| 间歇 | ES | 2.466、2.075、2.624、4.158、3.048 | 2.624 | 4.158 | 9,037 |


饱和、允许休眠时，EP 的最大值高于 AP，中位数却略低。EP 的 unpark 调用次数明显少于 AP，两者之间的吞吐排序仍受调度和测量波动影响。这里的次数只统计工作线程，不能当作真实唤醒了多少次，更推不出 GPU 执行加速了多少。没有固定核心、控制功耗或采集置信区间，不据此宣布通用的最快策略。

<details>
<summary>复现第二批数据</summary>

使用 Windows PowerShell，在与 `cuda-rust` 平级的新空目录中执行。复制的都是本地代码，改动仅在新目录的测试外层。每行 SAMPLE 包含饱和标志、轮次、配置、每秒次数、通知计数和扫描轮数。按饱和标志与配置分组，剔除第 0 轮，对五个观测量排序取中间的值。

```powershell
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path ../cuda-rust).Path
$raw = Get-Content -Raw -Encoding utf8 "$root/cuda-async/src/slot_table.rs"
$start = $raw.IndexOf('fn ab_reactor_variants()')
if ($start -lt 0) { throw 'unexpected source' }
$body = @'
fn ab_reactor_variants() {
    let cfg = [
        (Unpark::Always, Idle::Park, "AP"),
        (Unpark::EmptyWake, Idle::Park, "EP"),
        (Unpark::Always, Idle::NeverSpin, "AS"),
        (Unpark::EmptyWake, Idle::NeverSpin, "ES"),
    ];
    for saturated in [true, false] {
        for round in 0..=5 {
            for step in 0..4 {
                let (u, i, name) = cfg[(step + round) % cfg.len()];
                let r = run(u, i, saturated);
                eprintln!("SAMPLE {saturated} {round} {name} {} {} {}",
                    r.ops_per_sec, r.unparks, r.scan_passes);
            }
        }
    }
}
}
'@
$utf8 = [System.Text.UTF8Encoding]::new($false)
[System.IO.File]::WriteAllText("$PWD/slot_table.rs", $raw.Substring(0,$start) + $body, $utf8)
Copy-Item -LiteralPath "$root/cuda-async/src/loom_compat.rs" -Destination "$PWD/loom_compat.rs"
[System.IO.File]::WriteAllText("$PWD/run.rs", "mod loom_compat; mod slot_table;", $utf8)
rustc +1.98.0 --edition 2021 -O --test run.rs -o sample.exe
if ($LASTEXITCODE) { throw 'build failed' }
.\sample.exe ab_reactor_variants --ignored --nocapture --test-threads=1
if ($LASTEXITCODE) { throw 'benchmark failed' }

```

</details>

## 相同的 256 个线程，哪些块能发出去

对照 [BlockRequirement 与 PreparedLaunch](packages/cuda-core/88-launch.rs.md)、[内核属性入口](packages/cuda-macros/README.md) 和 [NVIDIA PTX ISA 第 11.4.2、11.4.3 节](https://docs.nvidia.com/cuda/archive/13.0.0/parallel-thread-execution/index.html#performance-tuning-directives-maxntid)。`.maxntid` 限制维度乘积。`.reqntid` 要求每个指定维度分别相等。上限、固定形状、整个问题是否都有人做，三件事各有证据。

**隔离驱动行为。** 在 Windows 的 RTX 5070 Laptop GPU 上用驱动 JIT 两份只含 `ret` 的 PTX 8.7 空内核。每次只提交一块，只改形状或指令，没有内存读写。每种指令最后再发一遍合法块。整组**在两个进程各运行一次**，12 个返回码和名称逐一相同。0 是 CUDA_SUCCESS，1 是 CUDA_ERROR_INVALID_VALUE。每次调用后的上下文同步都成功。

| 实际块 | 线程数 | .maxntid 256,1,1 | .reqntid 256,1,1 |
| --- | ---: | --- | --- |
| 256 × 1 × 1 | 256 | 0，通过 | 0，通过 |
| 16 × 16 × 1 | 256 | 0，通过 | 1，拒绝 |
| 8 × 8 × 4 | 256 | 0，通过 | 1，拒绝 |
| 128 × 1 × 1 | 128 | 0，通过 | 1，拒绝 |
| 17 × 16 × 1 | 272 | 1，拒绝 | 1，拒绝 |
| 256 × 1 × 1 再试 | 256 | 0，通过 | 0，通过 |

只看线程总数无法推断每个 X 坐标被多少线程使用。一块 16 × 16 里只看 X 会出现 16 个候选者指向同一个编号。该空内核刻意不访问内存，避免把一个反例变成真的写冲突。实际一维安全索引还会利用契约或者检查维度。

<details>
<summary>复现空内核的驱动返回值</summary>

在有 Windows NVIDIA 驱动并支持目标的机器上用 64 位 Python 独立执行。这里只使用 ctypes 和标准库。返回码取自这台机器，每次都检查模块与上下文操作的状态。

```python
import ctypes as c, json
cuda=c.WinDLL('nvcuda.dll')
P=c.c_void_p
U=c.c_uint
def checked(label, *args):
    rc=getattr(cuda,label)(*args)
    if rc: raise RuntimeError(label, rc)
def errname(rc):
    p=c.c_char_p()
    checked('cuGetErrorName',rc,c.byref(p))
    return p.value.decode()
checked('cuInit',0)
device=c.c_int()
checked('cuDeviceGet',c.byref(device),0)
ctx=P()
checked('cuDevicePrimaryCtxRetain',c.byref(ctx),device)
try:
    checked('cuCtxSetCurrent',ctx)
    rows=[]
    for directive in ['.maxntid 256, 1, 1','.reqntid 256, 1, 1']:
        # probe contains no memory operations or arguments
        ptx=('.version 8.7\n.target sm_120\n.address_size 64\n'
             '.visible .entry probe()\n'+directive+'\n{\n  ret;\n}\n')
        mod=P()
        checked('cuModuleLoadData',c.byref(mod),c.c_char_p(ptx.encode('ascii')))
        try:
            f=P()
            checked('cuModuleGetFunction',c.byref(f),mod,c.c_char_p(b'probe'))
            for x,y,z in [(256,1,1),(16,16,1),(8,8,4),(128,1,1),(17,16,1),(256,1,1)]:
                rc=cuda.cuLaunchKernel(f,1,1,1,x,y,z,0,P(),P(),P())
                checked('cuCtxSynchronize')
                rows.append((directive,(x,y,z),x*y*z,rc,errname(rc)))
        finally:
            checked('cuModuleUnload',mod)
    print(json.dumps(rows))
finally:
    checked('cuCtxSetCurrent',P())
    checked('cuDevicePrimaryCtxRelease_v2',device)
```

</details>

## 为什么计算通过，PTX 检查却失败

[完整程序的逐段笔记](others/1754-main.rs.md) · [示例自述](others/1753-README.md.md) · [符号命名](packages/mir-lower/1326-context.rs.md) · [共享池转换](packages/mir-lower/1413-extern_shared.rs.md)

在 `cuda-oxide` 中运行以下命令。默认生成的 PTX 头为 `.version 8.7`、`.target sm_120a`。第一条实际计算，第二条只读生成的 PTX。两条均使用原文件。

```powershell
.\target\debug\cargo-oxide.exe run cuda_module_contract
$ex = 'crates/rustc-codegen-cuda/examples/cuda_module_contract'
& "$ex/target/release/cuda_module_contract.exe" --verify-ptx
Select-String -Path "$ex/cuda_module_contract.ptx" -Pattern '^\.extern \.shared|^\.(reqntid|maxntid)'
```

| 检查点 | 在本机观察到的结果 |
| --- | --- |
| 原例正常运行 | 混合 ABI、泛型实例、两个描述符的地址关系及分步采样结果通过。输入只有 64 项而要求 512 项，得到大小关系错误。`usize::MAX × 2` 得到独立的溢出错误。之后合法启动仍能执行。 |
| 原版 `--verify-ptx` | **失败**。在第一条 128 字节对齐检查提前返回，未到其余检查。 |
| 看 .ll、优化后 .ll 与 .ptx | 三者的 128 对齐都保留。动态共享内存名字中有 16 个十六进制数字的模块标识。PTX 还包含 256、64、32 三份对齐声明与 11 个 reqntid。 |
| 仓库外单独编译原检查函数 | 对同一 PTX 的原样副本返回 1，仍报第一项错误。 |
| 仅在副本期望的全名里加上实测模块标识 | 其余条件与输入 PTX 保持不变，检查通过。 |
| 把另一份测试输入的目标声明从 align 128 改成 align 16 | 带标识的副本检查器仍拒绝错误对齐。这份变体只作离线文本测试，从未交给 GPU。 |

本机原例期望与实际的区别可以从下面两行直接读出。构建标识可能随代码来源等条件变化，不能把这串数字当作稳定命名规范。

```ptx
.extern .shared .align 128 .b8 __dynamic_smem_aligned_dynamic_shared[];
.extern .shared .align 128 .b8 __dynamic_smem_f4b794464a63bb50_aligned_dynamic_shared[];
```

为什么保留中间的标识？同一份依赖中的函数可能进入多个编译单元。把不同的 PTX 拼在一起时，重名的共享池声明可能按先后顺序保留错误的对齐。[降低阶段](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/context.rs#L52-L75)支持有标识和无标识两种形式，[对应测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/ops/memory/tests/shared.rs#L747-L795)也分别固定了格式。长期的检查可以解析声明、校验类别与对齐，再按约定识别模块和所属函数。单纯删除整个名字判断，会放过其他函数的同对齐声明。

下表是从本机 PTX 的入口头逐个读取的槽位。零大小值在这一份产物中不占槽。`.align 64 .b8 [128]` 表示按值传入一份按 64 字节对齐、长 128 字节的描述符。

| 入口 | Rust 形参 | PTX 槽 | 拆分方式 |
| --- | ---: | ---: | --- |
| mixed_abi | 6 | 8 | 三个 f32、一个输入切片的两槽、一个裸地址、一个受限输出的两槽 |
| mixed_grid_constants | 8 | 10 | 两个单元类型省去，输入占 0–1，两个常量占 2–3，三个输出依次占 4–9 |
| strided_scale | 4 | 6 | n、stride、输入的地址和长度、输出的地址和长度 |

<details>
<summary>复现名字与对齐的两次单变量对照</summary>

先成功运行原例。再在与 `cuda-rust` 平级的一个空实验目录中使用 PowerShell。脚本将源文件末尾已有的检查函数单独编译，解析器沿用原示例编出的库，仅在实验目录下写入 `verify-cuda-abi`。错误输出按上述结果预期出现。最后还原测试副本为原始 PTX。

```powershell
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path '../cuda-rust/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract').Path
$dir = Join-Path $PWD 'verify-cuda-abi'
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$deps = Join-Path $root 'target/release/deps'
$parser = (Get-ChildItem -LiteralPath $deps -Filter 'libptx_parse*.rlib' | Sort-Object -Property LastWriteTime -Descending | Select-Object -First 1).FullName
$raw = Get-Content -Encoding utf8 -Raw -LiteralPath "$root/src/main.rs"
$start = $raw.IndexOf('fn verify_launch_contract_ptx()')
if ($start -lt 0) { throw 'missing verifier' }
$unit = "fn main() -> Result<(), Box<dyn std::error::Error>> { verify_launch_contract_ptx() }`n" + $raw.Substring($start)
$utf8 = [System.Text.UTF8Encoding]::new($false)
$ptx = Get-Content -Raw -Encoding utf8 -LiteralPath "$root/cuda_module_contract.ptx"
$decl = [regex]'(?m)^\.extern \.shared \.align 128 \.b8 __dynamic_smem_([0-9a-f]{16}_)aligned_dynamic_shared\[\];'
$m = $decl.Matches($ptx)
if ($m.Count -ne 1) { throw 'unexpected name or alignment' }
$id = $m[0].Groups[1].Value
$expected = '__dynamic_smem_aligned_dynamic_shared[];'
if (-not $unit.Contains($expected)) { throw 'source change' }
$old = $env:CARGO_MANIFEST_DIR
try {
    $env:CARGO_MANIFEST_DIR = $dir
    Copy-Item -LiteralPath "$root/cuda_module_contract.ptx" -Destination "$dir/cuda_module_contract.ptx"
    foreach ($cond in 'verbatim','withid') {
        $code = $unit
        if ($cond -eq 'withid') {
            $code = $code.Replace($expected,"__dynamic_smem_$($id)aligned_dynamic_shared[];")
        }
        [System.IO.File]::WriteAllText("$dir/verify.rs", $code, $utf8)
        rustc +1.99.1 --edition 2024 -O "$dir/verify.rs" --extern "ptx_parse=$parser" -L "dependency=$deps" -o "$dir/verifier.exe"
        if ($LASTEXITCODE) { throw 'rustc failed' }
        & "$dir/verifier.exe"
        $status = $LASTEXITCODE
        Write-Output "$cond -> $status"
        if (($cond -eq 'withid') -ne ($status -eq 0)) { throw 'unexpected result' }
    }
    $bad = $ptx.Replace($m[0].Value,$m[0].Value.Replace('.align 128 ','.align 16 '))
    [System.IO.File]::WriteAllText("$dir/cuda_module_contract.ptx",$bad,$utf8)
    & "$dir/verifier.exe"
    if ($LASTEXITCODE -eq 0) { throw 'negative control accepted' }
    Write-Output 'altered 16-byte alignment -> rejected as expected'
} finally {
    $env:CARGO_MANIFEST_DIR = $old
    Copy-Item -LiteralPath "$root/cuda_module_contract.ptx" -Destination "$dir/cuda_module_contract.ptx"
}
```

</details>

## 从五份 Rust 签名追到 PTX 参数

打开[交互导图](../map/README.md)，在 D 的类型关系图点中下方的 `CollectedFunction`，或选择 D31。切换五个入口，再点形参，观察下方物理参数序号。数据来自前文那次 `cuda_module_contract` 构建的 `.ll`、`.opt.ll` 与 `.ptx` 三个文件。PTX 声明 `.version 8.7`、`.target sm_120a` 和 64 位地址。

[设备端声明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cuda_module_contract/src/main.rs#L66-L168)里的两种现象往往会混在一起。一个参数可以占多个位置，一个位置也可以容纳整份结构体。数字从零开始，表中的 `∅` 表示没有物理参数。优化前后统计只在对应函数定义的正文里数赋值指令。

| 入口 | 按声明顺序逐个列出物理位置 | insertvalue | extractvalue | phi |
| --- | --- | ---: | ---: | ---: |
| mixed_grid_constants | ∅ · 0,1 · 2 · ∅ · 3 · 4,5 · 6,7 · 8,9 | 17 → 0 | 20 → 0 | 11 → 0 |
| mixed_abi | 0 · 1 · 2 · 3,4 · 5 · 6,7 | 7 → 0 | 8 → 0 | 7 → 0 |
| grid_constant_read | 0,1 · 2 | 5 → 0 | 6 → 0 | 3 → 0 |
| generic_grid_constant（u8） | 0 · 1 · 2 | 0 → 0 | 0 → 0 | 3 → 0 |
| ordinary_calls_generic | 0 · 1 | 0 → 0 | 0 → 0 | 2 → 0 |

**以 second 为例**　它是第五个 Rust 参数，零基序号为 4。先略过一个空元组，给 input 的地址和长度留两个位置，再放入 first，另一个空元组同样略过。于是 second 对应 3，后面的输出从 4 开始。若只看指针形状，会把需要传入的值大小误判成地址宽度。

| 阶段 | 本机文本定位 | 如何解释 |
| --- | --- | --- |
| 源码 | main.rs 第 150 行 | `#[grid_constant] second: &GridConstants` 的设备语法是只读引用 |
| 刚导出的 LLVM | .ll 第 377 行 | `%v3` 带 `byval({ [32 x i32] }) align 64` 和 `dereferenceable(128)` |
| 优化后 | .opt.ll 第 191 行 | 同一物理形参还可直接看到 `"nvvm.grid_constant"`，入参个数保持不变 |
| PTX | .ptx 第 300 行 | `.param .align 64 .b8 mixed_grid_constants_param_3[128]`，整个值 128 字节，对齐 64 |
| 对照入口 | .ptx 第 405–407 行 | `ordinary_calls_generic` 的 constants 传设备指针。它在内部调用了同一泛型函数，外层没有采用描述符入口 ABI |

[下标表](packages/mir-lower/1442-lowering.rs.md)同时用于引用属性、对齐和描述符。[桥接代码](packages/rustc_codegen_cuda/2577-device_codegen.rs.md)保存使用哪一版函数、哪些控制流边和哪些内联意图。签名拆开以后，入口能重建便于表达语义的聚合值，而优化器有机会再次消除这些临时构造。表里三列只描述本次五个函数的 LLVM 文本。没有测量每条指令耗时，也不能据此断定只由某一个优化 pass 消除。

在 `cuda-oxide` 目录运行 `cargo test --locked --offline -p mir-lower --lib lowering:: -- --test-threads=1`，本机 15 项通过、351 项被过滤。测试覆盖 ZST、普通与透明结构、packed 对齐、传递对齐、引用属性与 grid constant。回看上面产物可运行以下 PowerShell。

```powershell
$dir = 'crates/rustc-codegen-cuda/examples/cuda_module_contract'
Select-String -Path "$dir/*.ll" -Pattern '^define ptx_kernel .*@(mixed_|grid_constant|generic_grid_constant|ordinary_calls_generic)'
Select-String -Path "$dir/*.ptx" -Pattern '^\.visible \.entry (mixed_|grid_constant|generic_grid_constant|ordinary_calls_generic)' -Context 0,11
foreach ($file in Get-ChildItem "$dir/*.ll") {
    $body = [IO.File]::ReadAllText($file.FullName)
    foreach ($func in [regex]::Matches($body, '(?ms)^define ptx_kernel void @((?:mixed_|grid_constant|generic_grid_constant|ordinary_calls_generic)\w*)\(.*?^\}')) {
        $counts = foreach ($op in 'insertvalue','extractvalue','phi') {
            [regex]::Matches($func.Value,"= $op\b").Count
        }
        "$($file.Name) $($func.Groups[1].Value) $($counts -join ', ')"
    }
}
```

## 固定输入形状，移动地址。固定缓存键，改变形状

[类型关系图 E](../map/types.md#e) 里的两个实验采用相反的控制方法。第一个把张量保持为 128×128，只移动起始地址。第二个让不同大小的张量拥有相同的特化条件。实验使用 Windows、RTX 5070 Laptop GPU、Rust 1.98.0，版本与环境见下文。示例中的 L1、L2 都是 cuTile 的软件缓存名称。

### 同形状，三个键

一份连续的 f32 输入先做一维切片，再改成 128×128 的视图。基址至少 16 字节对齐，输出始终是同一份 128×128 分配。输出每块 32×32，网格 4×4。取完键后用相同对象和分区方式发起复制。键按完整结构的相等关系分组，A、B、C 表示遇到的先后。

| 按顺序每次移动到的下标 | 离基址的字节数 | 对齐提示，字节 | 键 | 首进程的动作 | 保留磁盘缓存，另起进程做相同步骤 |
| ---: | ---: | ---: | --- | --- | --- |
| 0 | 0 | 16 | A | 编译、安装 | 磁盘命中、安装 |
| 1 | 4 | 4 | B | 编译、安装 | 磁盘命中、安装 |
| 2 | 8 | 8 | C | 编译、安装 | 磁盘命中、安装 |
| 3 | 12 | 4 | B | 进程内复用 | 进程内复用 |
| 4 | 16 | 16 | A | 进程内复用 | 进程内复用 |
| 5 | 20 | 4 | B | 进程内复用 | 进程内复用 |
| 6 | 24 | 8 | C | 进程内复用 | 进程内复用 |
| 7 | 28 | 4 | B | 进程内复用 | 进程内复用 |
| 8 | 32 | 16 | A | 进程内复用 | 进程内复用 |
| 8 | 32 | 16 | A | 进程内复用 | 进程内复用 |

每个进程逐次检查全部 16,384 个值是否等于 `偏移 + 输出下标`。用两个独立的新目录各做一次首进程与重启，四个进程共核对 655,360 个输出值。每对的统计完全相同。

| 每 10 次 copy32 | L1 成功安装 | 后端实际编译 | 磁盘命中 |
| --- | ---: | ---: | ---: |
| 新目录，首进程 | 3 | 3 | 0 |
| 同目录，新进程 | 3 | 0 | 3 |

[视图的偏移与封送](packages/cutile/5346-tensor.rs.md)必须与[对齐提示的计算](packages/cutile-compiler/5199-specialization.rs.md)一致。这里 `base_ptr_div = 1 << min(4, trailing_zeros(实际地址))`，步长和形状用元素计。封顶把更强的对齐条件合并，能减少变体，也放弃了根据更大对齐继续细分的机会。

统计只取每次 copy32 前后的差，排除 arange、zeros、取键和回读。重启后的 L1 安装仍为 3，第二阶段日志由 tileiras 变成 disk，前端仍运行。单看三项差值都为零，无法区分是刚好命中了上次的 LaunchSite，还是要到进程共享表里寻找。同一处先后改用 B=4、8，或显式清缓存后重跑的证据在[仓库测试](packages/cutile/5412-launch_site.rs.md)。

### 同一个键，36 种形状

取 x 的形状为 [16,C]，y 的形状为 [R,16]，按 16×16 分块。循环用 x 的列块数作上限，每次从 y 读一块相加。输入均为 1，输出只有一个块。只测 16 的正整数倍，C 与 R 都在 16 到 96 之间。所有组合同一进程内用一个完整 L1 键，一次加载。每个格子的数字是实际检查通过的 256 个输出元素各自的值。× 表示启动被主机拒绝。

| C ＼ R | 16 | 32 | 48 | 64 | 80 | 96 |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 16 | 1 | 1 | 1 | 1 | 1 | 1 |
| 32 | × | 2 | 2 | 2 | 2 | 2 |
| 48 | × | × | 3 | 3 | 3 | 3 |
| 64 | × | × | × | 4 | 4 | 4 |
| 80 | × | × | × | × | 5 | 5 |
| 96 | × | × | × | × | × | 6 |

两次独立运行，逐格结果相同。每次 21 组通过、15 组拒绝。以 C=64、R=48 为例，循环会要求行块 0 至 3，y 只够 0 至 2。对每个预计会被拒绝的组合，先单独执行主机谓词并确认失败，再确认正常入口返回 `launch check failed`。这些组合不会把越界访问发到 GPU。

本机该内核的 `validator.launch_checks.len()` 为 2，计时行的 `checks_hoisted` 却为 0。后者统计[设备循环前置检查等放置决策](packages/cutile-compiler/5153-compile_api.rs.md)，主机启动谓词另存。把它们混为一谈会错判安全条件。这里的 R ≥ C 由本实验的整块条件推得，其他形状还要看充填、分块数和实际的编译条件。

### 环境与仓库测试

本机系统 CUDA Toolkit 13.0 仍用于构建宿主代码。为运行 cuTile，按 [NVIDIA 的 13.5.1 发行清单](https://developer.download.nvidia.com/compute/cuda/redist/redistrib_13.5.1.json)从 NVIDIA 取 Windows x86-64 的 cuda_tileiras、libnvvm、cuda_nvcc 三个 13.5.79 组件，逐个核对大小与 SHA-256，在仓库外合并其 bin、nvvm 等子目录，仅给测试进程指定路径。未升级全局工具链，未提交这些二进制。首次单独指定汇编器的 2 项测试均失败，独立调用 tileiras 返回 5。把 CUDA_PATH 一起指向这套组件后，相同字节码的独立调用返回 0，以下测试才通过。这个对照仅说明本机的配置差异。

| cutile-rs 内的测试 | 通过 | 验证对象 |
| --- | ---: | --- |
| cutile 库内 tensor::、tile_kernel:: | 32、10 | 分配保活、别名、覆盖、启动条件及惰性取键 |
| cutile-compiler 库内 specialization::、tile_library::、launch_checks:: | 20、5、2 | 特化单位与地址边界、链接库身份、来源合并 |
| cutile 库内 tile_kernel::compilation_flights | 7 | 开启 experimental-tune，使用 CPU 测试闭包检查等待、取消、重试、递归和清理 |
| [tensor_views](packages/cutile/5467-tensor_views.rs.md)、[launch_site_suite](packages/cutile/5440-launch_site_suite.rs.md) | 17、2 | 真数据复制、视图、交替使用特化、同步后清缓存 |
| [pipeline_preparation](packages/cutile/5450-pipeline_preparation.rs.md) | 4 | 两个 CPU 任务和普通启动共享一次编译，前台加载，保留主机检查 |

最后一行的 [CPU 注册表](packages/cutile/5348-compilation_flights.rs.md) 只在仍有持有人时留存共享结果。[准备和安装](packages/cutile/5349-preparation.rs.md) 模式下先从前台取得目标信息，另一线程编译时前后的当前上下文都为空。普通启动可以直接复用尚未显式安装的准备结果。上述 36 组实验额外走默认特性路径。

以下在新 PowerShell 进程内执行，沿用前文的编译环境，当前位置为 `cutile-rs`。构建机已缓存 Cargo 依赖。若使用分离的组件目录，先把其根路径放到当前进程的 `TILE_TOOLS`。测试二进制取本次构建产物。

```powershell
foreach ($filter in 'tensor::','tile_kernel::') {
    cargo +1.98.0 test --locked --offline -p cutile --lib $filter -- --test-threads=1
}
foreach ($filter in 'specialization::','tile_library::','launch_checks::') {
    cargo +1.98.0 test --locked --offline -p cutile-compiler --lib $filter -- --test-threads=1
}
cargo +1.98.0 test --locked --offline -p cutile --features experimental-tune --lib tile_kernel::compilation_flights -- --test-threads=1
cargo +1.98.0 test --locked --offline -p cutile --test launch_site_suite --test tensor_views --no-run
cargo +1.98.0 test --locked --offline -p cutile --features experimental-tune --test pipeline_preparation --no-run

# 宿主构建继续用原先的 CUDA_TOOLKIT_PATH
$root = $env:TILE_TOOLS
$env:CUDA_PATH = $root
$env:CUTILE_TILEIRAS_PATH = Join-Path $root 'bin\tileiras.exe'
$env:PATH = "$root\nvvm\bin\x64;$root\bin;$root\bin\x64;" + $env:PATH
$env:CUTILE_JIT_TIMING = '1'
$env:CUTILE_JIT_CACHE = $null
foreach ($test in 'launch_site_suite','tensor_views','pipeline_preparation') {
    $exe = Get-ChildItem "target/debug/deps/$test-*.exe" |
        Sort-Object LastWriteTime -Descending | Select-Object -First 1
    & $exe.FullName --test-threads=1 --nocapture
    if ($LASTEXITCODE) { throw $test }
}
```

### 复现两个附加实验

在与本仓库 `cuda-rust` 同级的目录内新建 `cuda-rust-review/tile-lab`，下列相对路径从 tile-lab 开始。在设置运行时路径前构建，然后沿用上面的子进程环境运行。两个短程序独立于源码工作区，默认特性。它们断言的是本次版本的预期行为。

**Cargo.toml**

```toml
[workspace]
[package]
name = "tile_view_probe"
version = "0.1.0"
edition = "2021"
[dependencies]
cutile = { path = "../../cuda-rust/cutile-rs/cutile" }
```

<details>
<summary>src/main.rs　滑动 128×128 窗口，测量三项增量</summary>

```rust
use cutile::{jit_cache as cache, prelude::*, tile_kernel::jit_compile_count};

#[cutile::module]
mod view_probe {
    use cutile::core::*;

    #[cutile::entry()]
    fn copy32(output: &mut Tensor<f32, { [32, 32] }>, input: &Tensor<f32, { [-1, -1] }>) {
        let x: Tile<f32, { [32, 32] }> = load_tile_like(input, output);
        output.store(x);
    }
}

fn counts() -> [u64; 3] {
    [
        jit_compile_count(),
        cache::jit_backend_compile_count(),
        cache::jit_disk_hit_count(),
    ]
}

fn run() {
    let dir = std::env::args_os().nth(1).expect("isolated cache path");
    cache::enable(Arc::new(cache::FileSystemJitStore::new(dir).unwrap()));
    let count = 128 * 128;
    let base = api::arange::<f32>(count + 16).sync().unwrap();
    let mut output = api::zeros::<f32>(&[128, 128]).sync().unwrap();
    let mut keys = Vec::new();
    let mut total = [0u64; 3];
    for off in [0, 1, 2, 3, 4, 5, 6, 7, 8, 8] {
        let span = base.slice(&[off..off + count]).unwrap();
        let v = span.view(&[128, 128]).unwrap();
        let key = view_probe::copy32((&mut output).partition([32, 32]), &v)
            .l1_cache_key()
            .unwrap();
        let group = keys.iter().position(|k| k == &key).unwrap_or(keys.len());
        if group == keys.len() {
            keys.push(key);
        }
        assert_eq!(group, [0, 1, 2, 1][off % 4]);
        assert_eq!(v.spec().base_ptr_div.divisor, [16, 4, 8, 4][off % 4]);
        let before = counts();
        view_probe::copy32((&mut output).partition([32, 32]), &v)
            .sync()
            .unwrap();
        let after = counts();
        let handle = Arc::new(output);
        let got: Vec<f32> = (&handle).to_host_vec().sync().unwrap();
        output = Arc::try_unwrap(handle).ok().unwrap();
        assert_eq!(got.len(), count);
        for (i, x) in got.iter().enumerate() {
            assert_eq!(*x, (off + i) as f32);
        }
        let delta: [u64; 3] = std::array::from_fn(|i| after[i] - before[i]);
        for i in 0..3 {
            total[i] += delta[i];
        }
        println!(
            "PROBE {off} {} {group} {} {} {} {}",
            v.spec().base_ptr_div.divisor,
            delta[0],
            delta[1],
            delta[2],
            got[0]
        );
    }
    println!("TOTAL {} {total:?}", keys.len());
    assert_eq!(keys.len(), 3);
    assert_eq!(total[0], 3);
    assert_eq!(total[1] + total[2], 3);
}
fn main() {
    std::thread::Builder::new()
        .stack_size(32 << 20)
        .spawn(run)
        .unwrap()
        .join()
        .unwrap();
}
```

</details>

<details>
<summary>src/bin/checks.rs　用一把键核对 36 对形状</summary>

```rust
use cutile::{
    prelude::*,
    tile_kernel::{jit_compile_count, kernel_cache_slot, validate_launch_checks},
};

#[cutile::module]
mod limits {
    use cutile::core::*;
    #[cutile::entry()]
    fn sum(
        z: &mut Tensor<f32, { [16, 16] }>,
        x: &Tensor<f32, { [-1, -1] }>,
        y: &Tensor<f32, { [-1, -1] }>,
    ) {
        let a = x.partition(shape![16, 16]);
        let b = y.partition(shape![16, 16]);
        let mut total: Tile<f32, { [16, 16] }> = constant(0.0, shape![16, 16]);
        for k in 0i32..num_tiles(&a, 1) {
            total = total + b.load([k, 0i32]);
        }
        z.store(total);
    }
}

fn run() {
    let mut unique = None;
    let mut changes = 0;
    for c in (16..=96).step_by(16) {
        let x = api::ones::<f32>(&[16, c]).sync().unwrap();
        for r in (16..=96).step_by(16) {
            let y = api::ones::<f32>(&[r, 16]).sync().unwrap();
            let mut z = api::zeros::<f32>(&[16, 16]).sync().unwrap();
            let key = limits::sum((&mut z).partition([16, 16]), &x, &y)
                .l1_cache_key()
                .unwrap();
            assert_eq!(unique.get_or_insert_with(|| key.clone()), &key);
            let before = jit_compile_count();
            if r < c {
                let slot = kernel_cache_slot(&key);
                let checks = &slot.get().unwrap().0.validator.launch_checks;
                let shapes = [vec![16, 16], vec![16, c as i32], vec![r as i32, 16]];
                assert!(validate_launch_checks(checks, &shapes, &shapes, (1, 1, 1)).is_err());
            }
            let result = limits::sum((&mut z).partition([16, 16]), &x, &y).sync();
            let delta = jit_compile_count() - before;
            changes += delta;
            let checks = kernel_cache_slot(&key)
                .get()
                .unwrap()
                .0
                .validator
                .launch_checks
                .len();
            assert!(checks > 0);
            if r >= c {
                result.unwrap();
                let values: Vec<f32> = z.to_host_vec().sync().unwrap();
                assert_eq!(values, vec![(c / 16) as f32; 256]);
            } else {
                let e = result.err().unwrap().to_string();
                assert!(e.contains("launch check failed"), "{e}");
            }
            println!("WALK {c} {r} {checks} {delta} {}", u8::from(r >= c));
        }
    }
    assert_eq!(changes, 1);
}
fn main() {
    std::thread::Builder::new()
        .stack_size(32 << 20)
        .spawn(run)
        .unwrap()
        .join()
        .unwrap();
}
```

</details>

```powershell
cargo +1.98.0 build --offline
# 先为本进程设置上面的 CUDA_PATH、CUTILE_TILEIRAS_PATH、PATH 和计时开关
foreach ($round in 1,2) {
    $cache = Join-Path $PWD ([guid]::NewGuid().ToString())
    foreach ($pass in 1,2) {
        & .\target\debug\tile_view_probe.exe $cache
        if ($LASTEXITCODE) { throw 'copy32' }
    }
    & .\target\debug\checks.exe
    if ($LASTEXITCODE) { throw 'sum' }
}
```

## CuTe 怎样把线程任务变成地址

[打开类型关系图 F](../map/types.md#f) 后，在离线版进入“类型关系 → 线程分工与真实访存 → CooperativeCopyPlan”。下方的 144 种选择来自同一台 Windows 主机的两次 Rust 运行，逐行结果相同。这里没有执行 GPU 复制。

### 为什么不相邻的格号可以连续

在线程和值分别取 `(4,1):(1,0)` 和 `(1,4):(0,1)` 时，四个线程各负责一行。逻辑编号总是让第一根轴先变化。取第 0 个线程，保持四个值的次序不动，只改变存储解释。

| 局部编号 | 逻辑格号 | 解码的行、列 | 线性布局的起始字节，4 B 元素 | 4×4 行主序的起始字节，4 B 元素 |
| ---: | ---: | --- | ---: | ---: |
| 0 | 0 | (0,0) | 0 | 0 |
| 1 | 4 | (0,1) | 16 | 4 |
| 2 | 8 | (0,2) | 32 | 8 |
| 3 | 12 | (0,3) | 48 | 12 |

线性解释到组内第 4 号字节就断了，预期偏移 4，实际 16。换成行主序，区间从 0 到 15，刚好一次搬完。反过来给第 0 个线程连续格号 0、1、2、3，两列结果会互换。这是两层映射的组合性质。

实验对照四种 TV、六种字节图、两种元素宽度、三种复制宽度。所有组合都给出 16 B 的基址对齐承诺。[逐线程检查](packages/cute-layout/2743-thread_value.rs.md)按顺序返回第一个错误。计数以每次调用的返回值为准，一种配置可能违反多项要求。

| 观察到的返回 | 2 B 元素 | 4 B 元素 | 怎样复现 |
| --- | ---: | ---: | --- |
| 通过 | 16 | 31 | 按列跳号，行主序存储，每组取四个元素 |
| DuplicateCell | 18 | 18 | T0V1 与 T1V0 都领取格子 1 |
| AtomDoesNotDivide | 18 | 0 | 2 B 元素每线程四个，若每组要 16 B，人数再多也补不够本线程的八个值 |
| AtomStartMisaligned | 3 | 9 | 线性地址整体加 4 B，改成 8 B 一组 |
| AtomNotContiguous | 17 | 14 | 保持按列跳号，存储改成线性，8 B 一组 |

- 其中 47 组通过单边检查。另对上表首行的两种元素宽度调用[完整协作复制验证](packages/cute-layout/2738-cooperative.rs.md)，逐一比较计划给出的全部 16 个格号及两端字节图。两个计划的最低共享容量均为 16 个元素，分别占 32 与 64 B。计划由 4 个逻辑线程组成，未将其当成完整 warp 来启动。
- 另一个好反例是顺号、4 B 元素、字节单位的 S〈1,3,3〉。固定偏移为 0 时，全部 64 B 的重排源位为 0。偏移改成 64 后，第一线程的四个元素起点为 72、76、64、68。按 8 B 分成两组通过，16 B 一组最先报起点 72 未对齐。仅测偏移 0 会错过这一差异。
- [静态标记与动态树](packages/cute-layout/2734-static_layout.rs.md)另用 2×3 的六个位置核对。行主序偏移均为 0、3、1、4、2、5，加入元素版 S〈1,0,2〉后均为 0、3、1、5、2、4。手构两棵空元组树有 rank 0、checked_size 为 Some(1)、逻辑 0 映到 Some(0)，而 `():()` 文本解析失败。有效性取决于构造入口。

### 主机计划、MLIR 和设备执行的边界

在 `cuda-oxide` 下重新跑以下子集，13 项通过。它们包含在前述 93 项 MLIR 导出测试中。

```powershell
cargo test --locked --offline -p cuda-oxide-mlir-export --lib cute::cooperative_tests -- --test-threads=2
```

[这些测试](packages/cuda-oxide-mlir-export/883-cooperative.rs.md)以 `sm_120a` 配置生成 MLIR，解释实际发出的计算，截取每条复制的两个地址与有效字节数来核对。包括两字节整数存储、超大块号、行尾补零和 `ldmatrix` 的窗口与 lane 排列。当前[这条导出路径](packages/cuda-oxide-mlir-export/856-cooperative.rs.md)只接受 f16 或其他两字节载体，8、32、64 位整数的拒绝用例也通过了。上面的 4 B 布局实验只证明主机验证器对相应组合的判断。仓库固定的 [CUTLASS 编译器构建路线](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cuda-oxide-book/cute/build-with-cutlass.md)依赖 Linux 环境。本轮 Windows 验证没有用它编译运行 CuTe 设备内核。

### 独立复现

与 `cuda-rust` 并列建立一个小目录。保存下方清单和两个程序，用 Rust 1.99.1 执行以下命令。`--offline` 需要本机已有依赖。

```powershell
cargo +1.99.1 run --offline --quiet --bin layout_probe
cargo +1.99.1 run --offline --quiet --bin bounds
```

<details><summary>展开 Cargo.toml、src/main.rs、src/bin/bounds.rs</summary>

```toml
[workspace]
[package]
name = "layout_probe"
version = "0.1.0"
edition = "2024"
[dependencies]
cute-layout = {path="../../cuda-rust/cuda-oxide/cute-rs-preview/cute-layout"}
```

```rust
use cute_layout::{
    ComposedLayout,
    IntTuple::{Leaf, Tuple},
    Layout, OffsetUnit, Swizzle, validate_per_thread_atom_contiguity as check,
    validate_tv_exact_coverage as cover,
};
fn main() {
    let tvs = [
        "(4,4):(4,1)",
        "(4,4):(1,4)",
        "(4,(2,2)):(2,(1,8))",
        "(4,4):(1,1)",
    ];
    let mem = [
        (Swizzle::IDENTITY, 0),
        (Swizzle::IDENTITY, 4),
        (Swizzle::new(1, 3, 3), 0),
        (Swizzle::new(1, 3, 3), 64),
        (Swizzle::new(1, 4, 3), 128),
        (Swizzle::IDENTITY, 0),
    ];
    for size in [2i64, 4] {
        println!("SIZE {size}");
        let tile: Layout = "(4,4):(4,1)".parse().unwrap();
        let plan = cute_layout::validate_cooperative_copy_plan(
            (size * 4) as u32,
            &"(4,1):(1,0)".parse().unwrap(),
            &"(1,4):(0,1)".parse().unwrap(),
            &tile,
            &ComposedLayout::from_layout(tile.clone(), OffsetUnit::Elements),
            size,
        )
        .unwrap();
        println!(
            "COPY {} {} {} {}",
            plan.thread_count,
            plan.values_per_thread,
            plan.tile_elements,
            plan.minimum_smem_capacity
        );
        for (i, s) in tvs.iter().enumerate() {
            let tv = s.parse::<Layout>().unwrap();
            let owned = cover(&tv, 4, 4, 16);
            let cells: Vec<_> = (0..4)
                .flat_map(|t| (0..4).map(move |v| Tuple(vec![Leaf(t), Leaf(v)])))
                .map(|p| tv.checked_call(&p).unwrap())
                .collect();
            println!("PLAN {i} {cells:?} {owned:?}");
            for (j, (sw, off)) in mem.iter().enumerate() {
                let layout = if j == 5 {
                    format!("(4,4):({},{size})", 4 * size)
                } else {
                    format!("16:{size}")
                };
                let m = ComposedLayout::new(*sw, *off, layout.parse().unwrap(), OffsetUnit::Bytes)
                    .unwrap();
                let offsets: Vec<_> = cells
                    .iter()
                    .map(|&c| m.checked_call(&Leaf(c)).unwrap())
                    .collect();
                if i == 1 && j == 5 {
                    for (n, (&c, &b)) in cells.iter().zip(&offsets).enumerate() {
                        let coord = Tuple(vec![Leaf((n / 4) as i64), Leaf((n % 4) as i64)]);
                        assert_eq!(plan.tv_layout.checked_call(&coord), Some(c));
                        assert_eq!(plan.smem_byte_layout.checked_call(&Leaf(c)), Some(b));
                        assert_eq!(plan.gmem_byte_layout.checked_call(&Leaf(c)), Some(b));
                    }
                }
                println!("ADDR {i} {j} {offsets:?}");
                for bytes in [4, 8, 16] {
                    let result = check(&tv, 4, 4, bytes, size, &m, 16);
                    println!("CHECK {i} {j} {bytes} {result:?}");
                }
            }
        }
    }
}
```

```rust
use cute_layout::markers::{ComposedLayout as Comp, RowMajor, Swizzle as S};
use cute_layout::static_layout::{StaticLayout, crd2idx_2d, idx2crd_2d, max_offset_2d};
use cute_layout::{
    ComposedLayout,
    IntTuple::{Leaf, Tuple},
    Layout, OffsetUnit, Swizzle, idx2crd,
};

type M = RowMajor<2, 3>;
type N = Comp<S<1, 0, 2>, 0, M>;

fn main() {
    let r = "(2,3):(3,1)".parse::<Layout>().unwrap();
    let mem =
        ComposedLayout::new(Swizzle::new(1, 0, 2), 0, r.clone(), OffsetUnit::Elements).unwrap();
    println!(
        "shape stride size={} affine_max={} swizzle_max={} two_d_max={}",
        M::SIZE,
        M::MAX_OFFSET,
        N::MAX_OFFSET,
        max_offset_2d::<N>()
    );
    for i in 0..M::SIZE {
        let coord = idx2crd(i as i64, &r.shape);
        let p = r.checked_call(&coord).unwrap() as usize;
        let v = mem.checked_call(&coord).unwrap() as usize;
        let t = coord.flatten();
        assert_eq!(M::crd2idx(i), p);
        assert_eq!(idx2crd_2d::<M>(p), (t[0] as usize, t[1] as usize));
        assert_eq!(N::crd2idx(i), v);
        assert_eq!(crd2idx_2d::<N>(t[0] as usize, t[1] as usize), v);
        println!("POINT {i} {} {} {p} {v}", t[0], t[1]);
    }
    let nil = Layout::new(Tuple(vec![]), Tuple(vec![]));
    println!(
        "empty rank={} size={:?} offset={:?} parse={:?}",
        nil.rank(),
        nil.checked_size(),
        nil.checked_call(&Leaf(0)),
        "():()".parse::<Layout>()
    );
}
```

</details>

## 从归档到 GPU 上的一次乘加

[主机归档、设备入口、浮点舍入、原子读编译和文件选择五组实验](link-lab.md)附完整复现程序。两版 MSVC 各跑两轮 75 组归档链接。两套 CUDA 工具分别检查 sm_86 的入口保留与 sm_120a 的数值行为。后者共 24 种组合，在 RTX 5070 Laptop 上比较了 SASS 与实际位型。两套工具的 PTX 路径在请求关闭普通乘加收缩时给出了不同结果。

## 验证调度工具自己有没有改错

[32 对受控写回、11 份项目输出与一处 Windows CLI 诊断差异](schedule-lab.md)给出单文件改写、结构复查、汇编、反汇编和逐项读回。库单测共 101 项通过，CLI 9 项通过、1 项失败。两套工具各取 71 份产物上卡对比。即使 memcheck 无错，行注释也可能让写回整条消失。

## 命令入口与设备导出

`cargo +1.99.1 test --offline --locked -p reserved-oxide-symbols -p oxide-tile-export -p oxide-tile-provider -p oxide-tilebc` 在 cuda-oxide 工作区完成。四个库分别通过 15、16、15、24 个单测，tilebc 的 disasm 集成通过 2 个。文档测试另通过 23 个，provider 的两段示意代码标为忽略。合计本条命令 95 个通过，2 个忽略。这里没有据此推断已在设备链接和执行跨语言调用。

另在同一工作区用已生成的 `target/debug/cargo-oxide.exe` 运行[这些参数](packages/cargo-oxide/README.md)，仅给子进程设置环境，结果如下。

- 直接传 `list --json` 与先传 `oxide` 再传 `list --json`，退出码、JSON 和 stderr 一致。
- 把 `--materialize-cubin` 分别放到子命令前面与选项最后，9 组各测两次。list、lean-export、fuzz-schedule、inspect、emit-ltoir、tilelib 以及带 --emit-nvvm-ir 的 build、run、pipeline 都按预期返回 2，前后两种放法收到相同的冲突诊断。
- `build vecadd` 后分别追加单独的 `--`、`--cargo-target-dir target/probe`、`--device-codegen-crate test`、`--device-cfg test`、`-- -p demo`。五组均失败退出 2。首尾两组诊断指出透传参数，中间三组分别点名触发它的标志。
- 用内部 `__debug-policy` 观察 `CUDA_OXIDE_DEBUG`。没有设置返回 unset。`0` 和 `off` 返回 none，`1`、`line` 和带外侧空白的 `Line` 返回 line-tables，`2` 和 `full` 返回 full。空串、`lineinfo`、带空白的 `G` 和 `invalid` 都返回 unrecognized。CLI 上的 --lineinfo 由[调试选项](packages/cargo-oxide/184-passthrough.rs.md)转成 line，环境值和 CLI 标志的拼写要分别查。

## 用控制字与载荷分别核对 GPU 哈希表

[完整实验、原始样本与主机侧 Rust 源码](hashmap-lab.md)对应 14 项库测试、27 个原有 GPU 场景和独立的键唯一性、墓碑位置、warp 局部性实验。两个原始进程里 v2 协议 B 的跨组提交分别有 18/32、32/32 轮出现同键多槽。v3 有一个顺序即可复现的跨块提前回收问题，删掉值 99 后旧值 17 又能查到。两版各做了一次附加 memcheck，均无报错。另以同一版生成的 PTX 核对两种 warp 查找的调用指令，并记录原有基准各五个进程的吞吐中位数。

## 从 Cargo 反推依赖边界

[关系与使用证据](../map/dependencies.md) · [可复现实验](../map/cargo-lab.md) · [图数据](../map/cargo-graphs.json)

在 Windows MSVC 目标按四个工作区采集 12 份 `cargo metadata`，再以 51 个主要包逐个作为根分别采集 5 份 `cargo tree`，共 255 份。均使用 `--locked --offline` 复核。首次补全注册表缓存后没有改动锁文件。135 条显式声明有 129 条给出 Rust 里的使用位置，其余 6 条只记录清单侧的依据。范围不含工作区之外的示例工程，也没有把编译器进程或生成文件自动当作普通依赖。

六组独立对照均得到预期结果。两份来源不同的 `oxide-artifacts 0.2.1` 互传枚举失败，E0308。根清单补丁统一来源后通过。原特性配置里只请求读或写都出现了两端，保留 `dep:object` 并把三处转发改为弱转发后可以分别启用。四份 `cargo tree` 特性集合都与 `cargo check -vv` 发给 rustc 的配置一致。只修改实验副本，未改任何被研读的包。

还交叉核对了 5 × 51 × 51 个起终点选择。交互查找给出 1,150 条可达结果，其余为当前图无路径。对每个可达选择都用独立的最短距离计算复查，检查了路径上的每个相邻包对确实来自同一次解析。
## Oxide 供 cuTile 调用与换库

[实验、对照表和完整复现源码](tilelib-lab.md) · [互调图](../map/tilelib.svg) · [十轮换库](../map/swap.svg)

Windows 上 Cargo 生成了真实的 provider DLL，CLI 随后按 .so 文件名查找而失败。保留原始失败，另用匹配的 Windows 汇编器直接打包 DLL。模拟调用验证 5/5，固定 Tile C++ 调用在两版库各 3/3，参数化调用在提供者版 3/3。用 13.5 反汇编器显式启用 oxide-tilebc 的两个测试，均通过。另写的三个 cuTile Rust 配置每组对照 26,496 个值，核对显存、缓存、反汇编和 14 组编译条件。

两份同名、等长且修改时间相同的库，在 Windows 的快速路径上可能执行旧代码。十轮里第 4、5、8 轮各有 127/128 个结果不符。对比在先与刚写入的文件，单独重取完整键的结果也有差别。等长但修改时间变化的对照正确。在新的外置目录重建，再次重放三轮完整的十步序列，结果一致。只改实验副本，未改上游实现。

## 四元素窗口与 BF16 的实测

[从输入位置到字节码的验证记录与八个源文件](window-lab.md) · [线程分工图](../map/window.svg)

- 真正的过程宏通过了 16 个单测和 1 个含九种编译场景的集成测试。另用真实宏生成的描述作模板，枚举 8,192 组静态长度、窗口大小与同步。逐地址核对了 1,432 组通过的布局。
- 人工修改步幅、表达式和探测长度仅在主机进行。验证器对三轴乘积和实际下标唯一性的检查范围不同。
- Windows 上 RTX 5070 Laptop GPU 验证三种窗口操作共 26,112 项，另做 65,536 种 BF16 位型的恒等传递。两项各自通过 memcheck，再用新目录重复构建并验证。

## 直接测试宿主动态库的协议

[调用序列、结果、实验驱动](provider-lab.md) · [三份源码](provider-sources.zip)

使用编译器同一份预发布 ABI 的 Rust 绑定直接加载上一次实验创建的 DLL，分别覆盖 2 次创建请求、4 次目录查询、3 次评分和 5 次实例化。两处构建与一次脚本重跑的 15 行结果一致。单独保留真实汇编器没有打印评分日志的限制。原有两个包的单元测试 15 + 3 项也已通过。

<a id="async-pool"></a>

## 同一条流，为什么有时读不到已注册的池

在 `b6464743` 对应的主机源码上，用 Windows x64、Rust 1.98.0、CUDA Toolkit 13.0 和 RTX 5070 Laptop GPU（驱动 621.24）核对[设备表的借出与归还](packages/cuda-async/38-device_context.rs.md)。把判断标准定为「这次构造的 `ExecutionContext` 持有哪一只池」，避免从耗时或显存用量猜测。

| 对照 | 固定什么 | 观测值 |
| --- | --- | --- |
| 在默认策略回调之前、之内、返回后各构造一次上下文 | 同一线程、设备、流和已注册的池 P，用 `Arc::ptr_eq` 比较身份 | `P → None → P` |
| 取出策略后 `schedule`，在策略回调里 `schedule`，对普通 `with_context` 操作直接 `.await` | 同一默认策略和同一操作构造式，每次只返回 `get_pool().is_some()` | `true → false → true` |
| 操作结束后再查线程表 | 与最初注册的 P 比较 | 仍为 P |

独立进程连续运行三次，读数一致。[`with_context_map`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L294-L320) 调用回调前把表从 `Cell` 取走。回调里通过 [`schedule`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L366-L376) 构造 [`ExecutionContext`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L135-L148)，会经 [`pool_for_stream`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L479-L488) 再次查表，此时取到的是新建条目，池为空。回调返回时 [`MapLease::drop`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L277-L292) 才放回原表。普通 [`StreamOperation::into_future`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_operation.rs#L1795-L1808) 先结束选流回调，随后才创建执行上下文。这解释了为什么[原有的普通等待用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/tests/pool_allocation.rs#L177-L203)也能通过。

两个异步内核启动类型的 [`into_future`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/launch.rs#L774-L804) 采用回调内调度的写法，[图重放入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/cuda_graph.rs#L436-L452)也在回调内构造执行上下文。这是对调用顺序的源码对照。实验只读池的存在性与身份，没有运行这两个内核入口或图重放，也没有测实际分配路径的性能。

<details>
<summary>复验程序与测试范围</summary>

在根工作区配置好 `CUDA_TOOLKIT_PATH` 和 `LIBCLANG_PATH` 后运行。以下使用本机已经缓存的依赖。

```powershell
cargo test --offline --locked -p cuda-async --lib -- --test-threads=1
cargo test --offline --locked -p cuda-async --test pool_allocation -- --test-threads=1
cargo test --offline --locked -p cuda-async --lib device_operation::execute_once_wait_tests -- --ignored --test-threads=1
```

库测试默认通过 39 项，忽略 2 项。单独运行其中的 GPU 等待用例又通过 1 项。`pool_allocation` 的 18 项均通过。未运行被忽略的吞吐量基准。上述合计 58 项，下面的独立对照不并入 Cargo 测试数。

将下列程序保存为临时目录中的 `probe.rs`。只需要依赖快照的 `cuda-async`，异步执行器使用该包重新导出的 `futures`。

```rust
use cuda_async::{
    device_context::{get_device_pool, global_policy, init_device_contexts, set_device_pool,
        with_default_device_policy, with_device},
    futures::executor::block_on,
    prelude::{value, with_context, DeviceOp, ExecutionContext},
};
use std::sync::Arc;

fn main() {
    init_device_contexts(0, 1).unwrap();
    let pool = with_device(0, |d| d.new_mem_pool()).unwrap().unwrap();
    set_device_pool(0, pool.clone()).unwrap();
    let stream = global_policy(0).unwrap().next_stream().unwrap();
    let read = || ExecutionContext::new(stream.clone()).get_pool()
        .is_some_and(|p| Arc::ptr_eq(p, &pool));
    let before = read();
    let inside = with_default_device_policy(|_| read()).unwrap();
    let after = read();
    println!("same stream -> before={before}, inside={inside}, after={after}");
    let op = || with_context(|ctx| value(ctx.get_pool().is_some()));
    let policy = global_policy(0).unwrap();
    let outer = op().schedule(&policy).unwrap();
    let nested = with_default_device_policy(|p| op().schedule(p)).unwrap().unwrap();
    let a = block_on(outer).unwrap();
    let b = block_on(nested).unwrap();
    let c = block_on(async { op().await }).unwrap();
    let d = get_device_pool(0).unwrap().is_some_and(|p| Arc::ptr_eq(&p, &pool));
    println!("schedule outside={a}, schedule inside={b}, ordinary await={c}, original pool={d}");
    assert_eq!((before, inside, after), (true, false, true));
    assert_eq!((a, b, c, d), (true, false, true, true));
}
```

在仓库根目录运行以下命令，`$d` 指向放置 `probe.rs` 的临时目录。这里使用前面集成测试构建的同一份库。如果同目录中另有旧产物，应先确认选中的是本次构建的文件。

```powershell
$rlib = Get-ChildItem .\target\debug\deps\libcuda_async-*.rlib | Sort-Object LastWriteTime -Descending | Select-Object -First 1
rustc --edition=2021 -L dependency=target/debug/deps --extern "cuda_async=$($rlib.FullName)" "$d\probe.rs" -o "$d\probe.exe"
if($LASTEXITCODE -ne 0) {exit $LASTEXITCODE}
foreach($i in 1..3) { & "$d\probe.exe"; if($LASTEXITCODE -ne 0) {exit $LASTEXITCODE} }
```

</details>

<a id="multicast-probe"></a>

## 单独检查多播构建探测

用根工作区的 `rustc --edition=2021 cuda-core/build.rs -o <临时目录>/header-probe.exe` 编译[探测脚本](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/build.rs#L53-L67)，在 Windows 上为子进程设置 `CARGO_CFG_TARGET_OS=linux` 和 `CARGO_CFG_TARGET_ARCH=aarch64`，模拟 Cargo 提供的目标信息。每个候选目录只放一份文本 `cuda.h`，读取脚本打印的 `rerun-if-changed` 路径以及是否发出 `cargo:rustc-cfg=cuda_has_multicast`。下表中的根均由 `CUDA_TOOLKIT_PATH` 显式指定，目标名由 `CUDA_TOOLKIT_TARGET_DIR` 指定。`CUDA_HOME` 始终指向另一棵包含目标名字的目录。

| 输入 | 选中的头文件 | 发出 cfg |
| --- | --- | --- |
| 指定的根不存在 | 无，也不再尝试 `CUDA_HOME` | 否 |
| 根下只有版本行，目标树中有目标名字，覆盖变量分别设为空串和两个空格 | 两次都选根下 `include/cuda.h` | 两次都否 |
| 指定 `sbsa-linux`，目标名字只出现在注释中 | `targets/sbsa-linux/include/cuda.h` | 是 |
| 指定不存在的目标，根下另有头文件 | 无 | 否 |
| 指定 `aarch64-linux`，该处有函数声明 | `targets/aarch64-linux/include/cuda.h` | 是 |
| 根下无头文件，两棵目标树都有，只有 `sbsa-linux` 的注释含目标名字 | `targets/sbsa-linux/include/cuda.h` | 是 |
| 显式根的头声明 `CUDA_VERSION 12000` 并含目标名字 | 根下 `include/cuda.h` | 是 |

八次运行只检查脚本如何选文件与匹配文本。最后一行故意把版本与声明混搭，验证显式根在本脚本里没有走默认候选的版本过滤。没有用这些文本构建绑定，也没有对实际设备做 NVLink 多播实验。结合[真正使用该条件的测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/tests/nvlink_multicast.rs#L20-L23)和[设备能力查询](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/vmm.rs#L319-L341)再判断作用范围。
