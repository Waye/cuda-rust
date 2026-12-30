<a id="top"></a>

# 跨层判断的独立实验

[决策实验](../map/decisions.md) · [笔记目录](README.md) · [逐批测试](checks.md#decisions) · [第 15 周 · 跨块验收](../../roadmap/README.md#week-15)

设备实验使用 Windows 和 RTX 5070 Laptop GPU。主机工具包为 CUDA 13.0。cuTile 另用 tileiras 13.5.79，环境设置见[第 03 题](#case-03)。手写输入单独验证一段行为，源码路径的其余部分查每题的测试记录。

[01 线程块形状](#case-01) · [02 调优复测](#case-02) · [03 张量与指针](#case-03) · [04 字段与填充](#case-04) · [05 共享指针宽度](#case-05) · [06 局部数组代价](#case-06) · [08 乘加舍入](#case-08) · [09 访存顺序](#case-09) · [10 共享内存](#case-10) · [11 缓存发布](#case-11) · [12 注意力合并](#case-12) · [13 工作线程束](#case-13) · [14 图重放](#case-14) · [15 量化尺度](#case-15) · [16 点积导出](#case-16) · [17 指针重定位](#case-17) · [18 专家分组](#case-18) · [19 异步补零](#case-19) · [20 片段顺序](#case-20) · [21 预填充时序](#case-21)

<a id="case-01"></a>

## 01　线程数相同，驱动为什么拒绝

用 `ptxas` 分别汇编两个只有 `ret` 的入口。每次发一个块，块内没有内存访问、同步或参数。唯一差异是几何声明。第三份程序故意把两种声明写在同一入口，汇编器明确报冲突。

| 块形状 | 总计 | `.reqntid 8,8,1` | `.maxntid 64,1,1` |
| --- | ---: | ---: | ---: |
| 8 × 8 × 1 | 64 | 0 | 0 |
| 16 × 4 × 1 | 64 | 1 | 0 |
| 8 × 4 × 1 | 32 | 1 | 0 |
| 8 × 8 × 2 | 128 | 1 | 1 |
| 再发 8 × 8 × 1 | 64 | 0 | 0 |

数字是本机 `cuLaunchKernel` 返回值。0 后还核对上下文同步成功。第二行固定乘积只改分解方式，第四行同时违反两个条件，第五行确认此前的拒绝没有使后续正确提交也失败。两份合法程序都写了 `.minnctapersm 2`。空内核不适合测量有效吞吐或实际驻留数。

<details>
<summary>复验程序 · Windows x64、Python 3.11、CUDA 13.0、SM120</summary>

在能从命令行找到 `ptxas` 的环境里，把下面内容保存为 `geometry.py` 并执行 `python geometry.py`。使用设备 0。首条汇编冲突是预先安排的对照。

```python
# Windows x64, CUDA 13.0, SM120. Empty entry, one block, zero arguments.
import ctypes as ct
import subprocess as sp
import tempfile
from pathlib import Path
cu = ct.WinDLL("nvcuda.dll")
def check(rc):
    if rc:
        raise RuntimeError("CUDA result", rc)

def build(d, directive, valid=True):
    src, out = d/"block.ptx", d/"block.cubin"
    text = ".version 9.0\n.target sm_120\n.address_size 64\n"
    text += ".visible .entry dry()\n" + directive + "\n{ ret; }\n"
    src.write_text(text, encoding="ascii")
    run = sp.run(["ptxas", "-arch=sm_120", src, "-o", out], capture_output=True)
    if not valid:
        diagnostic = (run.stderr + run.stdout).decode(errors="replace")
        assert run.returncode != 0 and "reqntid" in diagnostic and "maxntid" in diagnostic, diagnostic
        print(diagnostic.strip())
        return
    if run.returncode:
        raise RuntimeError(run.stderr)
    return out.read_bytes()

check(cu.cuInit(0))
dev = ct.c_int()
check(cu.cuDeviceGet(ct.byref(dev), 0))
ctx = ct.c_void_p()
check(cu.cuDevicePrimaryCtxRetain(ct.byref(ctx), dev))
try:
    check(cu.cuCtxSetCurrent(ctx))
    with tempfile.TemporaryDirectory() as work:
        d = Path(work)
        exact, limit = ".reqntid 8,8,1", ".maxntid 64,1,1"
        build(d, exact + "\n" + limit, valid=False)
        for directive in (exact, limit):
            image = build(d, directive + "\n.minnctapersm 2")
            mod, fn = ct.c_void_p(), ct.c_void_p()
            check(cu.cuModuleLoadData(ct.byref(mod), ct.c_char_p(image)))
            try:
                check(cu.cuModuleGetFunction(ct.byref(fn), mod, b"dry"))
                for dims in ((8,8,1), (16,4,1), (8,4,1), (8,8,2), (8,8,1)):
                    rc = cu.cuLaunchKernel(fn, 1,1,1, *dims, 0, None, None, None)
                    if rc == 0:
                        check(cu.cuCtxSynchronize())
                    print(directive, dims, rc)
                    wanted = dims == (8,8,1) if directive == exact else dims[0]*dims[1]*dims[2] <= 64
                    assert (rc == 0) == wanted
            finally:
                check(cu.cuModuleUnload(mod))
finally:
    check(cu.cuCtxSetCurrent(None))
    check(cu.cuDevicePrimaryCtxRelease_v2(dev))
```

</details>

[回到源码路径](../map/decisions.md#step-01) · [回到实验目录](#top)

<a id="case-02"></a>

## 02　初筛第一名为什么在确认阶段落选

[仓库用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tune/pipeline/confirmation.rs#L518-L564)给出两个候选。初筛分别报 0.1 和 0.5 毫秒。重新测量时把每个候选的时间除以同对基线时间，再从 1 减去这个比值。基线会随轮次改变。下表是用例的合成输入，不能用来预测某个实际内核的加速比。

| 候选 | 四次配对的候选耗时 / 基线耗时 | 改善率从小到大 | 第 25 百分位 | 是否超过 2% |
| --- | --- | --- | ---: | --- |
| A | 0.1、1.1、1.1、1.1 | −10%、−10%、−10%、90% | −10% | 否 |
| B | 0.8、0.8、0.8、0.8 | 20%、20%、20%、20% | 20% | 是 |

四个样本的下四分位位置是 `0.25 × (4 − 1) = 0.75`，在最小和次小值之间插值。仓库测试将最少重复次数从默认 20 降为 4，轮数设为 3。比较顺序是 A、B，B、A，A、B。最终初筛记录仍然指向 A，生效配置指向 B。

另做一组手算。若各轮内的改善率恒定，C 三轮为 10%、5%、3%，D 都为 5%，两者都过线，D 最差的一轮也有 5%。E 只跑两轮，F 有一轮恰好为 2%，都不入选。

<details>
<summary>复算下四分位、顺序、共同漂移和最差轮次</summary>

在 Python 3.11 运行。下面刻意让同一轮四个基线也不同，核对 3 种共同缩放下 2 个候选的 24 种成对排列，合计 144 种。只有一对内部一起缩放时比值才保持不变。最后一组直接传入改善率，单独核对等号边界，绕开浮点比值误差。

```python
from statistics import median
from math import isclose
from itertools import permutations

def evidence(pairs):
    gains = sorted(1 - b/a for a,b in pairs)
    pos = 0.25*(len(gains)-1)
    i = int(pos)
    q1 = gains[i] + (pos-i)*(gains[i+1]-gains[i])
    return q1, median(gains), q1 > .02

for label, ratios in (("A", [.1,1.1,1.1,1.1]), ("B",[.8]*4)):
    for drift in (1, 1.7, 4):
        a = [drift*t for t in [1,1.13,.93,1.25]]
        pairs = [(x,x*r) for x,r in zip(a,ratios)]
        q,m,passed = evidence(pairs)
        print(label, drift, round(q,5), round(m,5), passed)
        for p in permutations(pairs):
            assert evidence(p) == (q,m,passed)
        assert isclose(q, -.1 if label=="A" else .2)
        assert passed == (label == "B")

rounds = {"C":[.10,.05,.03], "D":[.05,.05,.05], "E":[.12,.09], "F":[.08,.08,.02]}
eligible = {k:min(r) for k,r in rounds.items() if len(r)==3 and all(v>.02 for v in r)}
print(eligible)
assert max(eligible,key=eligible.get) == "D"
```

</details>

[回到源码路径](../map/decisions.md#step-02) · [回到实验目录](#top)

<a id="case-03"></a>

## 03　同一个四元素加法，对照入口、字节码和 GPU 回读

**复验环境**　原安装的 CUDA 13.0 提供主机绑定所需的头文件和库。编译 Tile IR 时，单独使用已解压的 Windows x64 工具包，`tileiras --version` 报 13.5.79。测试运行在设备 0，RTX 5070 Laptop GPU。三个用例均选 32 个 f32，按每片 4 个元素分为 8 片。

| 运行的用例 | 在 Tile IR 入口数出的参数 | 算术与结果检查 |
| --- | --- | --- |
| [张量](../walk/others/5388-add_basic.rs.md) | 输出 5、输入各 3，共 11 | 对应位置的两个 1 相加，逐项核对接近 2。 |
| [直接传指针](../walk/others/5389-add_ptr.rs.md) | 三个指针和一个公用长度，共 4 | 输入为序号和 1，逐项用读回的两份输入核对求和结果。 |
| [借用张量](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/tests/gpu/add_refs.rs#L17-L55) | 同样是 11 | 在同一流上两次使用原来的张量，两次都读回并核对接近 2。 |

**从哪里数**　在 `my_module` 的 `ir` 段找 `entry @add_entry` 和 `entry @add_ptr_entry`，在 `bytecode` 段再核对解码签名。两种形式都能看到四元素 f32 片的 `addf`。张量版按 5 + 3 + 3 展开，其中输出带有分区维度和分区步长。该次特化的视图步长已经是常量 1，入口中仍有相应的参数位置。这些数描述 Tile IR 入口，不能据此推算发射后的寄存器数、设备内存事务数或执行时间。

**先排除准备阶段**　最先失败的文件经 `tileirdisasm` 反汇编，入口是 `full_entry`，对应初始化。保持字节码、`--gpu-name sm_120 --opt-level 0 --device-debug` 和汇编器不变，单独改变子进程的环境得到下表。这个对照只能说明本机工具链对环境敏感，不能推出所有版本查找组件的优先级。

| `CUDA_PATH` | `CUDA_HOME` | `CUDA_TOOLKIT_PATH` | 汇编进程退出码 |
| --- | --- | --- | ---: |
| 13.0 | 未设置 | 未设置 | 5 |
| 13.5 | 未设置 | 未设置 | 0 |
| 13.5 | 13.0 | 13.5 | 5 |
| 13.5 | 13.5 | 13.0 | 0 |

命令路径正确且能解码，仍可能在生成 cubin 时失败。把三个变量全指到本机那份精简包又会在构建主机绑定时缺 `curand.h`。因此分开指定编译主机绑定和运行汇编器所需的目录。该次验证没有重装工具链。

<details>
<summary>复验步骤 · 在 cutile-rs 工作区用新的 PowerShell 进程执行</summary>

`CUDA_PATH` 初始值为带完整头文件的 CUDA 13.0，`LIBCLANG_PATH` 指向有 `libclang.dll` 的目录。把 `$tools` 换成本机 13.5 工具目录，其中需有汇编器和配套的 NVVM。Cargo 依赖已在本机缓存。命令仅在该进程里改环境。检查默认统计时可去掉 `--nocapture`。

```powershell
$tools = 'D:\PC Playground\cuda-rust-review\redist-13.5.1'
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:CUDA_HOME = $tools
$env:CUDA_PATH = $tools
$env:CUTILE_TILEIRAS_PATH = "$tools\bin\tileiras.exe"
$env:PATH = "$tools\bin;$tools\bin\x64;$tools\nvvm\bin\x64;$tools\nvvm\bin;$env:PATH"
$env:CUTILE_DUMP = 'ir,bytecode'
$env:CUTILE_SETUP_DIAGNOSTICS = '1'
$env:RUST_MIN_STACK = '8388608'
cargo test --offline --locked -j 1 -p cutile --test gpu -- --test-threads=1 --nocapture smoke_add_basic smoke_add_ptr smoke_add_refs
```

这里运行的是仓库测试，不修改内核。首次失败时从错误报告找到保留的 `.bc`，再用同目录下的 `tileirdisasm.exe 文件.bc` 确定失败的是哪个入口。成功时以运行命令的退出码和各项结果断言为准。

</details>

[回到源码路径](../map/decisions.md#step-03) · [回到实验目录](#top)

<a id="case-04"></a>

## 04　字段编号、物理槽和字节偏移

在本机 Rust 目标上测量一份 `u8` 后接 `u32` 的结构。下面每格一字节，`t` 是标签，`v` 是值，点为填充。这里选择显式表示，不能外推到允许重排的默认 Rust 表示。

```text
字节下标       0 1 2 3 4 5 6 7
C              t . . . v v v v     步长 8
C, packed      t v v v v           步长 5
C, packed(2)   t . v v v v         步长 6
```

以最后一行为例，按源码从零计数，`value` 是字段 1。在[该用例的 LLVM 槽表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/types/struct_layout.rs#L405-L433)中，标签、填充、值依次占槽 0、1、2。第二个元素的 `value` 地址相对数组头为 `1 × 6 + 2 = 8`。第一个元素相对数组头只有 2 字节。若数组头有 16 字节对齐，一次访问正好落在 8 的倍数，不能证明其他下标也都能按 8 对齐读取。

<details>
<summary>用 Rust 独立核对三个布局</summary>

另存为 `offset.rs`，在 `cuda-oxide` 目录选定的 Rust 工具链中运行 `rustc --edition=2021 offset.rs` 和 `.\offset.exe`。输出三元组依次为值字段起点、总大小和类型对齐。这里只做主机布局实验，LLVM 投影和对齐由另列的降低测试检查。

```rust
use std::mem::{align_of, offset_of, size_of};
#[repr(C)]
struct Natural { tag: u8, value: u32 }
#[repr(C, packed)]
struct Tight { tag: u8, value: u32 }
#[repr(C, packed(2))]
struct Pair { tag: u8, value: u32 }
macro_rules! check {
    ($t:ty, $want:expr) => {{
        let got = (offset_of!($t, value), size_of::<$t>(), align_of::<$t>());
        println!("{}: {:?}", stringify!($t), got);
        assert_eq!(got, $want);
    }};
}
fn main() {
    check!(Natural, (4, 8, 4));
    check!(Tight, (1, 5, 1));
    check!(Pair, (2, 6, 2));
    let offsets = [0usize, 1, 2, 3].map(|i| i * size_of::<Pair>() + offset_of!(Pair, value));
    println!("{offsets:?}");
    assert_eq!(offsets, [2, 8, 14, 20]);
}
```

</details>

[回到源码路径](../map/decisions.md#step-04) · [回到实验目录](#top)

<a id="case-05"></a>

## 05　只改一个指针类型，为什么两个结构的步长相差 4 字节？

编译一份显式声明 `p:64:64:64-p3:32:32:32` 的 NVVM IR。在同一个内核内分别求两种紧凑结构向前走一个元素的字节数。计算位移时使用没有 `inbounds` 的 GEP，以零为起点，只转整数，不读写这些地址。实际写入的只有主机提供的两个 u64 输出槽。

| 字段 | 指针宽度 | 从设备读回的步长 |
| --- | ---: | ---: |
| i8、`ptr addrspace(3)` | 32 位 | 5 |
| i8、`ptr` | 64 位 | 9 |

主机把输出初始化为两个零，经 libNVVM 编译和 nvJitLink 链接后，启动一个线程，读回 `[5, 9]`。这里验证的是编译器对给定布局的计算，常数可在编译期算出。没有测量指针转换耗时，没有通过通用指针去访问共享数据，也没有启动旧版后端。仓库的形状筛选、地址用途和投影由单元测试覆盖。

<details>
<summary>展开 SM120 复验命令与 Rust 程序</summary>

在 `cuda-oxide` 目录把下面的 Rust 代码另存为 `footprint.rs`，或放在临时目录并将命令中的源文件路径改到该处。沿用[双模块实验](checks.md#two-modules)的工具环境，主机绑定和链接器分别构建。PowerShell 中的 `CUDA_PATH` 指向 13.0，`LIBCLANG_PATH` 指向含 `libclang.dll` 的目录。

```powershell
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo build --offline --locked -j 1 -p cuda-artifact-finalizer
if ($LASTEXITCODE) { throw "Finalizer build failed" }
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "Cargo build failed" }
rustc --edition=2021 footprint.rs -L dependency=target/debug/deps --extern cuda_artifact_finalizer=target/debug/libcuda_artifact_finalizer.rlib --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\footprint-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\footprint-$PID.exe"
if ($LASTEXITCODE) { throw "Unexpected device result" }
```

```rust
use cuda_artifact_finalizer::{FinalizationOptions, Finalizer, FinalizerOutput, NamedInput};
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let ir = br#"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"
@llvm.used = appending global [1 x ptr] [ptr @spans], section "llvm.metadata"
define void @spans(ptr %out) {
  %a = getelementptr <{i8, ptr addrspace(3)}>, ptr null, i64 1
  %b = getelementptr <{i8, ptr}>, ptr null, i64 1
  %sa = ptrtoint ptr %a to i64
  %sb = ptrtoint ptr %b to i64
  %next = getelementptr i64, ptr %out, i64 1
  store i64 %sa, ptr %out, align 8
  store i64 %sb, ptr %next, align 8
  ret void
}
!nvvmir.version = !{!0}
!0 = !{i32 2, i32 0, i32 3, i32 2}
!nvvm.annotations = !{!1}
!1 = !{ptr @spans, !"kernel", i32 1}
"#;
    let f = Finalizer::discover()?;
    let opts = FinalizationOptions::new("sm_120".parse()?);
    let a = f.compiler().compile_nvvm_ir_to_ltoir("spans.ll", ir, &opts)?;
    let cubin = f.link_ltoir(&[NamedInput::new("spans.ltoir", &a)], &opts,
        FinalizerOutput::Cubin, &["spans"])?;
    let ctx = cuda_core::Context::new(0)?;
    let stream = ctx.new_stream()?;
    let module = ctx.load_module_from_image(&cubin)?;
    let fun = module.load_function("spans")?;
    let output = cuda_core::DeviceBuffer::from_host(&stream, &[0u64; 2])?;
    let mut address = output.cu_deviceptr();
    let mut args = [std::ptr::from_mut(&mut address).cast()];
    // SAFETY: One thread writes two u64s into live, aligned storage on this stream.
    unsafe {
        cuda_core::launch_kernel_on_stream(&fun, (1,1,1), (1,1,1), 0, &stream, &mut args)?;
    }
    stream.synchronize()?;
    let sizes = output.to_host_vec(&stream)?;
    println!("packed strides = {sizes:?}");
    assert_eq!(sizes, [5,9]);
    Ok(())
}
```

</details>

[回到源码路径](../map/decisions.md#step-05) · [回到实验目录](#top)

<a id="case-06"></a>

## 06　看见 alloca，就一定用了局部内存吗

三份手写 NVVM IR 共用同一输入 `x[i] = 3i + 1`。固定版和动态版都在 IR 中逐个填入长度 N 的 i32 局部数组，区别只在读回固定第 17 项还是读 `index & (N−1)`。直接版用同样的动态下标访问输入，省掉中间数组。N 都是二次幂。下表由[装载后查询驱动属性](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/module.rs#L277-L297)得到，每格为**每线程寄存器数 / 每线程局部字节数**。

| N | 数组固定下标 | 数组动态下标 | 直接动态读取 | 后两者实际输出 |
| ---: | ---: | ---: | ---: | --- |
| 32 | 8 / 0 | 38 / 0 | 8 / 0 | 1、52、94、52 |
| 64 | 8 / 0 | 38 / 0 | 8 / 0 | 1、52、190、52 |
| 128 | 8 / 0 | 40 / 512 | 8 / 0 | 1、52、382、52 |
| 256 | 8 / 0 | 48 / 1,024 | 8 / 0 | 1、52、766、52 |

每行使用下标 0、17、N−1、N+17，固定版总是输出 52。共 12 个编译结果、48 次单线程写回，并用主机预期值逐项核对。固定下标只用于隔离编译选择，不能替代要求动态选择的程序。后两版语义相同，能比较资源占用。

**能推出什么**　出现局部数组乃至动态下标，最终都可能没有局部帧。帧大小为零也可能伴随明显增多的寄存器。只测了这四种 N，无法定位确切变化点。局部帧大小不能换算成溢出次数或实际吞吐。这些结果来自直接提交给 libNVVM 的 IR，未经过 Rust 的 16 候选改写。因此两组数字不能互相解释。

<details>
<summary>展开 SM120 复验命令与 Rust 程序</summary>

在 `cuda-oxide` 目录把下面的 Rust 代码另存为 `scratch.rs`，或放在临时目录并将命令中的源文件路径改到该处。沿用[双模块实验](checks.md#two-modules)的工具环境，主机绑定和链接器分别构建。PowerShell 中的 `CUDA_PATH` 指向 13.0，`LIBCLANG_PATH` 指向含 `libclang.dll` 的目录。

```powershell
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo build --offline --locked -j 1 -p cuda-artifact-finalizer
if ($LASTEXITCODE) { throw "Finalizer build failed" }
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "Cargo build failed" }
rustc --edition=2021 scratch.rs -L dependency=target/debug/deps --extern cuda_artifact_finalizer=target/debug/libcuda_artifact_finalizer.rlib --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\scratch-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\scratch-$PID.exe"
if ($LASTEXITCODE) { throw "Unexpected device result" }
```

```rust
use cuda_artifact_finalizer::{FinalizationOptions, Finalizer, FinalizerOutput, NamedInput};
use std::fmt::Write;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let f = Finalizer::discover()?;
    let opts = FinalizationOptions::new("sm_120".parse()?);
    let ctx = cuda_core::Context::new(0)?;
    let s = ctx.new_stream()?;
    for len in [32usize, 64, 128, 256] {
        let values = (0..len as i32).map(|i| i * 3 + 1).collect::<Vec<i32>>();
        let input = cuda_core::DeviceBuffer::from_host(&s, &values)?;
        for mode in ["fixed", "dynamic", "direct"] {
            let mut ir = String::from(
                r#"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"
@llvm.used = appending global [1 x ptr] [ptr @lookup], section "llvm.metadata"
define void @lookup(ptr %out, ptr %in, i32 %idx) {
  %slot = and i32 %idx, 31
"#,
            );
            if mode == "direct" {
                writeln!(ir, "%p = getelementptr i32, ptr %in, i32 %slot")?;
            } else {
                writeln!(ir, "%a = alloca [32 x i32], align 16")?;
                for i in 0..len {
                    writeln!(
                        ir,
                        "%r{i} = getelementptr i32, ptr %in, i32 {i}
 %v{i} = load i32, ptr %r{i}, align 4
 %w{i} = getelementptr [32 x i32], ptr %a, i32 0, i32 {i}
 store i32 %v{i}, ptr %w{i}, align 4"
                    )?;
                }
                let index = if mode == "fixed" { "17" } else { "%slot" };
                writeln!(
                    ir,
                    "%p = getelementptr [32 x i32], ptr %a, i32 0, i32 {index}"
                )?;
            }
            ir.push_str(
                r#"
  %outval = load i32, ptr %p, align 4
  store i32 %outval, ptr %out, align 4
  ret void
}
!nvvmir.version = !{!0}
!0 = !{i32 2, i32 0, i32 3, i32 2}
!nvvm.annotations = !{!1}
!1 = !{ptr @lookup, !"kernel", i32 1}
"#,
            );
            let ir = ir
                .replace("[32 x i32]", &format!("[{len} x i32]"))
                .replace("%idx, 31", &format!("%idx, {}", len - 1));
            let a = f
                .compiler()
                .compile_nvvm_ir_to_ltoir("lookup.ll", ir.as_bytes(), &opts)?;
            let image = f.link_ltoir(
                &[NamedInput::new("lookup.ltoir", &a)],
                &opts,
                FinalizerOutput::Cubin,
                &["lookup"],
            )?;
            let module = ctx.load_module_from_image(&image)?;
            let fun = module.load_function("lookup")?;
            let mut answers = vec![];
            for mut index in [0_i32, 17, len as i32 - 1, len as i32 + 17] {
                let output = cuda_core::DeviceBuffer::from_host(&s, &[-777_i32])?;
                let mut x = input.cu_deviceptr();
                let mut y = output.cu_deviceptr();
                let mut args = [
                    std::ptr::from_mut(&mut y).cast(),
                    std::ptr::from_mut(&mut x).cast(),
                    std::ptr::from_mut(&mut index).cast(),
                ];
                // SAFETY: One thread, len initialized inputs, masked index and one live output.
                unsafe {
                    cuda_core::launch_kernel_on_stream(
                        &fun,
                        (1, 1, 1),
                        (1, 1, 1),
                        0,
                        &s,
                        &mut args,
                    )?
                }
                s.synchronize()?;
                let result = output.to_host_vec(&s)?[0];
                assert_eq!(
                    result,
                    values[if mode == "fixed" {
                        17
                    } else {
                        index as usize & (len - 1)
                    }]
                );
                answers.push(result);
            }
            println!(
                "{len} {mode}: {} regs, {} local bytes, {answers:?}",
                fun.num_registers()?,
                fun.local_size_bytes()?
            );
        }
    }
    Ok(())
}
```

</details>

[回到源码路径](../map/decisions.md#step-06) · [回到实验目录](#top)

<a id="case-08"></a>

## 08　一个能用十六进制看清的舍入差异

在 RTX 5070 Laptop GPU 上以同一段 NVVM IR 分别启用和禁用自动融合。三项输出依次用普通乘加、显式 FMA、显式带 FTZ 的 FMA 计算。每组都从运行时参数取值。表中每个数都是 32 位原始位型。

| 输入 `x × y + z` | 普通，关 | 普通，开 | 显式，两种策略一致 | 显式 FTZ，两种策略一致 |
| --- | --- | --- | --- | --- |
| `(1 + 2⁻²³) × (1 − 2⁻²³) − 1` | `00000000` | `a8800000` | `a8800000` | `a8800000` |
| `2⁻¹²⁶ × 0.5 + 0` | `00400000` | `00400000` | `00400000` | `00000000` |
| `2⁻¹²⁷ × 2 + 0` | `00800000` | `00800000` | `00800000` | `00000000` |

第一行的精确乘积是 `1 − 2⁻⁴⁶`，先舍入到 f32 就回到 1。减法提前进入同一次舍入时，结果是 `−2⁻⁴⁶`。第二行把次正规数放在输出，第三行放在输入，正常情况下第三行的结果恰好够到正规数下界。

同份 LTO IR 分开请求 PTX 和 cubin。关闭时 PTX 同时有 `mul.rn.f32`、`add.rn.f32`、两种 FMA，开启时只看到后两种浮点运算。程序用 cubin 真正回读了 18 个值。PTX 来自旁路导出，不能据此统计最终机器指令数。这里从 NVVM IR 起跑，前端选项和 MIR 属性另靠源码与单元测试验证，未执行 CUTLASS。

<details>
<summary>展开 SM120 复验命令与 Rust 程序</summary>

在 `cuda-oxide` 目录把下面的 Rust 代码另存为 `rounding.rs`，或放在临时目录并将命令中的源文件路径改到该处。沿用[双模块实验](checks.md#two-modules)的工具环境，主机绑定和链接器分别构建。PowerShell 中的 `CUDA_PATH` 指向 13.0，`LIBCLANG_PATH` 指向含 `libclang.dll` 的目录。

```powershell
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo build --offline --locked -j 1 -p cuda-artifact-finalizer
if ($LASTEXITCODE) { throw "Finalizer build failed" }
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "Cargo build failed" }
rustc --edition=2021 rounding.rs -L dependency=target/debug/deps --extern cuda_artifact_finalizer=target/debug/libcuda_artifact_finalizer.rlib --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\rounding-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\rounding-$PID.exe"
if ($LASTEXITCODE) { throw "Unexpected device result" }
```

```rust
use cuda_artifact_finalizer::{FinalizationOptions, Finalizer, FinalizerOutput, NamedInput};
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let f = Finalizer::discover()?;
    let ctx = cuda_core::Context::new(0)?;
    let s = ctx.new_stream()?;
    let ir = r#"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"
@llvm.used = appending global [1 x ptr] [ptr @probe], section "llvm.metadata"
declare float @llvm.nvvm.fma.rn.f(float, float, float)
declare float @llvm.nvvm.fma.rn.ftz.f(float, float, float)
define void @probe(ptr %out, float %x, float %y, float %z) {
  %m = fmul float %x, %y
  %v0 = fadd float %m, %z
  %v1 = call float @llvm.nvvm.fma.rn.f(float %x, float %y, float %z)
  %v2 = call float @llvm.nvvm.fma.rn.ftz.f(float %x, float %y, float %z)
  %p1 = getelementptr float, ptr %out, i32 1
  %p2 = getelementptr float, ptr %out, i32 2
  store float %v0, ptr %out, align 4
  store float %v1, ptr %p1, align 4
  store float %v2, ptr %p2, align 4
  ret void
}
!nvvmir.version = !{!0}
!0 = !{i32 2, i32 0, i32 3, i32 2}
!nvvm.annotations = !{!1}
!1 = !{ptr @probe, !"kernel", i32 1}
"#;
    for allow in [false, true] {
        let opts = FinalizationOptions::new("sm_120".parse()?).with_fma_contraction(allow);
        let a = f
            .compiler()
            .compile_nvvm_ir_to_ltoir("probe.ll", ir.as_bytes(), &opts)?;
        let inputs = [NamedInput::new("probe.ltoir", &a)];
        let ptx = f.link_ltoir(&inputs, &opts, FinalizerOutput::Ptx, &["probe"])?;
        for l in String::from_utf8_lossy(&ptx)
            .lines()
            .map(str::trim_start)
            .filter(|l| ["mul.", "add.", "fma."].iter().any(|p| l.starts_with(p)))
        {
            println!("{l}");
        }
        let image = f.link_ltoir(&inputs, &opts, FinalizerOutput::Cubin, &["probe"])?;
        let module = ctx.load_module_from_image(&image)?;
        let fun = module.load_function("probe")?;
        for (mut x, mut y, mut z) in [
            (1.0 + f32::EPSILON, 1.0 - f32::EPSILON, -1.0_f32),
            (f32::MIN_POSITIVE, 0.5, 0.0),
            (f32::from_bits(0x0040_0000), 2.0, 0.0),
        ] {
            let output = cuda_core::DeviceBuffer::from_host(&s, &[u32::MAX; 3])?;
            let mut out = output.cu_deviceptr();
            let mut args = [
                std::ptr::from_mut(&mut out).cast(),
                std::ptr::from_mut(&mut x).cast(),
                std::ptr::from_mut(&mut y).cast(),
                std::ptr::from_mut(&mut z).cast(),
            ];
            // SAFETY: One lane writes three aligned words. All four arguments live through launch.
            unsafe {
                cuda_core::launch_kernel_on_stream(&fun, (1, 1, 1), (1, 1, 1), 0, &s, &mut args)?;
            }
            s.synchronize()?;
            let got = output.to_host_vec(&s)?;
            let fused = x.mul_add(y, z);
            let separate = std::hint::black_box(x * y) + z;
            println!(
                "allow {allow}: {got:08x?}, fma {:08x}, separate {:08x}",
                fused.to_bits(),
                separate.to_bits()
            );
            let flush = |t: f32| {
                if t.is_subnormal() {
                    t.signum() * 0.0
                } else {
                    t
                }
            };
            let ftz = flush(flush(x).mul_add(flush(y), flush(z)));
            assert_eq!(
                got,
                [
                    (if allow { fused } else { separate }).to_bits(),
                    fused.to_bits(),
                    ftz.to_bits()
                ]
            );
        }
    }
    Ok(())
}
```

</details>

[回到源码路径](../map/decisions.md#step-08) · [回到实验目录](#top)

<a id="case-09"></a>

## 09　复用同一份机器码，只换线程和地址的对应关系

读写各 8 MiB，全部是 4 字节整数。把每 1024 个元素想成 32 × 32 小方阵，行列各占 5 位。掩码指定哪些对应位互换，交换两次还原。线程 `i` 从 `j` 读再往另一缓冲区的 `j` 写。不同模式保持总字节数和最终数组一致，连地址算术也相同。计时前每种模式单独用零填充的新目标核对 2,097,152 个非零值，避免上一轮的输出掩盖漏写。

| 掩码 | 第一个 warp 所触及的 128 B 行 | 第一次 μs | 第二次 μs | 第三次 μs | 同轮慢于连续的次数 |
| --- | ---: | ---: | ---: | ---: | ---: |
| 0 | 1 | 16.573 | 16.692 | 17.383 | 基准 |
| 3 | 4 | 17.497 | 17.863 | 17.937 | 49 / 72 |
| 15 | 16 | 28.995 | 29.311 | 29.477 | 60 / 72 |
| 31 | 32 | 66.376 | 66.821 | 66.307 | 64 / 72 |

每次独立启动程序，预热后 24 轮，每轮四种模式各测一次，顺序轮换使每种模式同样多次排在各位置。每次同流计时事件包住 12 次启动，换算为单次微秒后取中位数。第三次掩码 3 的第 6 和第 19 个有序观测是 17.245 和 90.040 μs，说明尾部噪声很大。事件可见流中的等待，无法消除其他活动或主机提交间隙。

**从数据能得到什么**　最分散一组的中位耗时约为连续组的 3.8 至 4.0 倍。每 warp 的行数来自地址模型。别的 warp 还会访问这些行，重复拷贝也可能享受缓存。程序打印的 GB/s 只按读写的有效字节计算，不代表显存总线实测带宽。没有硬件计数器证据，不能把慢下来的全部时间归给某一级存储。这里用独立的 NVVM 程序隔离访问顺序，未计时仓库中的向量化示例。

<details>
<summary>展开 SM120 复验命令与 Rust 程序</summary>

在 `cuda-oxide` 目录把下面的 Rust 代码另存为 `patterns.rs`，或放在临时目录并将命令中的源文件路径改到该处。沿用[双模块实验](checks.md#two-modules)的工具环境，主机绑定和链接器分别构建。PowerShell 中的 `CUDA_PATH` 指向 13.0，`LIBCLANG_PATH` 指向含 `libclang.dll` 的目录。

```powershell
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo build --offline --locked -j 1 -p cuda-artifact-finalizer
if ($LASTEXITCODE) { throw "Finalizer build failed" }
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "Cargo build failed" }
rustc --edition=2021 patterns.rs -L dependency=target/debug/deps --extern cuda_artifact_finalizer=target/debug/libcuda_artifact_finalizer.rlib --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\patterns-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\patterns-$PID.exe"
if ($LASTEXITCODE) { throw "Unexpected device result" }
```

```rust
use cuda_artifact_finalizer::{FinalizationOptions, Finalizer, FinalizerOutput, NamedInput};
type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;
fn main() -> Result<()> {
    const N: usize = 1 << 21;
    const REPEAT: usize = 12;
    const MODES: [u32; 4] = [0, 3, 15, 31];
    let f = Finalizer::discover()?;
    let ctx = cuda_core::Context::new(0)?;
    let s = ctx.new_stream()?;
    let opts = FinalizationOptions::new("sm_120".parse()?);
    let ir = r#"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"
@llvm.used = appending global [1 x ptr] [ptr @copy], section "llvm.metadata"
declare i32 @llvm.nvvm.read.ptx.sreg.tid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.ctaid.x()
define void @copy(ptr noalias %out, ptr noalias readonly %in, i32 %mask) {
  %tid = call i32 @llvm.nvvm.read.ptx.sreg.tid.x()
  %block = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x()
  %base = shl i32 %block, 8
  %i = add i32 %base, %tid
  %r = lshr i32 %i, 5
  %both = xor i32 %r, %i
  %s = and i32 %both, %mask
  %s5 = shl i32 %s, 5
  %low = xor i32 %i, %s
  %j = xor i32 %low, %s5
  %src = getelementptr i32, ptr %in, i32 %j
  %v = load i32, ptr %src, align 4
  %dst = getelementptr i32, ptr %out, i32 %j
  store i32 %v, ptr %dst, align 4
  ret void
}
!nvvmir.version = !{!0}
!0 = !{i32 2, i32 0, i32 3, i32 2}
!nvvm.annotations = !{!1}
!1 = !{ptr @copy, !"kernel", i32 1}
"#;
    let a = f
        .compiler()
        .compile_nvvm_ir_to_ltoir("copy.ll", ir.as_bytes(), &opts)?;
    let img = f.link_ltoir(
        &[NamedInput::new("copy.ltoir", &a)],
        &opts,
        FinalizerOutput::Cubin,
        &["copy"],
    )?;
    let module = ctx.load_module_from_image(&img)?;
    let fun = module.load_function("copy")?;
    let values = (1..=N as u32).collect::<Vec<_>>();
    let input = cuda_core::DeviceBuffer::from_host(&s, &values)?;
    let output = cuda_core::DeviceBuffer::<u32>::zeroed(&s, N)?;
    let run = |mut mode: u32, dest: &cuda_core::DeviceBuffer<u32>| -> Result<()> {
        let mut x = input.cu_deviceptr();
        let mut y = dest.cu_deviceptr();
        let mut args = [
            std::ptr::from_mut(&mut y).cast(),
            std::ptr::from_mut(&mut x).cast(),
            std::ptr::from_mut(&mut mode).cast(),
        ];
        // SAFETY: Inputs and outputs are separate N-word allocations. A mask in 0..32
        // permutes the low 10 index bits, and N is a multiple of 1024.
        unsafe {
            cuda_core::launch_kernel_on_stream(
                &fun,
                ((N / 256) as u32, 1, 1),
                (256, 1, 1),
                0,
                &s,
                &mut args,
            )?;
        }
        Ok(())
    };
    for mode in MODES {
        let check = cuda_core::DeviceBuffer::<u32>::zeroed(&s, N)?;
        run(mode, &check)?;
        s.synchronize()?;
        assert_eq!(check.to_host_vec(&s)?, values);
    }
    for _ in 0..10 {
        for m in MODES {
            run(m, &output)?;
        }
    }
    s.synchronize()?;
    let start = ctx.new_event_with_flags(Some(0))?;
    let stop = ctx.new_event_with_flags(Some(0))?;
    let mut obs = [[0_f32; 24]; 4];
    let orders = [[0, 1, 3, 2], [1, 2, 0, 3], [2, 3, 1, 0], [3, 0, 2, 1]];
    for trial in 0..24 {
        for k in orders[trial % 4] {
            start.record(&s)?;
            for _ in 0..REPEAT {
                run(MODES[k], &output)?;
            }
            stop.record(&s)?;
            obs[k][trial] = start.elapsed_ms(&stop)? * 1000.0 / REPEAT as f32;
        }
    }
    assert_eq!(output.to_host_vec(&s)?, values);
    for (mode, mut row) in MODES.into_iter().zip(obs) {
        let slower = (0..24).filter(|&j| row[j] > obs[0][j]).count();
        row.sort_by(f32::total_cmp);
        let med = (row[11] + row[12]) / 2.0;
        println!(
            "mode {mode} us: {:.3} [{:.3}, {:.3}], {:.1} GB/s, slower {slower}/24",
            med,
            row[5],
            row[18],
            (N * 8) as f32 / (med * 1000.0)
        );
    }
    Ok(())
}
```

</details>

[回到源码路径](../map/decisions.md#step-09) · [回到实验目录](#top)

<a id="case-10"></a>

## 10　同一份转置内核，四种物理布局

每块 1024 个线程按行写入共享内存，在全块屏障后按列取出，再连续写回。两端均使用 `r × pitch + (c XOR (r AND mask))`，读取时交换逻辑行列。固定分配 1056 个 32 位字，保证同一份机器码能跑四种配置。各模式均从全零目标开始，按 CPU 的转置下标核对 2,097,152 个非零元素。四种布局的全局读写顺序完全相同。

下表保留启动程序的顺序。每行的四个数都是同流 CUDA 事件测得的单次转置微秒数中位数。每次启动程序先预热，再做 24 轮，四种布局轮换测量次序。前四次每个计时窗口含 12 次启动，观察到逆转后追加三次长窗口。程序的首个命令行参数可改为 `64` 复验长窗口。

| 每窗口启动数 | 原布局 | XOR 三位 | XOR 五位 | 补一列 |
| --- | ---: | ---: | ---: | ---: |
| 12 | 45.399 | 27.085 | 25.967 | 26.037 |
| 12 | 101.275 | 43.548 | 65.543 | 43.908 |
| 12 | 53.692 | 27.484 | 91.515 | 43.319 |
| 12 | 139.791 | 36.652 | 26.429 | 34.292 |
| 64 | 100.255 | 63.800 | 62.738 | 61.219 |
| 64 | 105.128 | 63.529 | 58.580 | 64.488 |
| 64 | 100.788 | 63.947 | 62.354 | 61.507 |

长窗口 72 对里，后三种分别有 67、68、71 对快于原布局。短窗口第三次的五位 XOR 中位数却慢于原布局。用长窗口降低个别停顿的权重，仍不能控制频率、后台负载或主机提交间隔。这里没有单独测 bank 冲突计数，也没有测试减小静态分配对驻留数的影响。**可复用的判断是先排除列访问集中，再按容量和计算指令实测两种修正方案。** SM100 的 TMA 和矩阵描述符另作源码对照，本实验在 SM120 上运行普通标量转置。

<details>
<summary>展开 SM120 复验命令与 Rust 程序</summary>

在 `cuda-oxide` 目录把下面的 Rust 代码另存为 `banks.rs`，或放在临时目录并将命令中的源文件路径改到该处。沿用[双模块实验](checks.md#two-modules)的工具环境，主机绑定和链接器分别构建。PowerShell 中的 `CUDA_PATH` 指向 13.0，`LIBCLANG_PATH` 指向含 `libclang.dll` 的目录。

```powershell
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo build --offline --locked -j 1 -p cuda-artifact-finalizer
if ($LASTEXITCODE) { throw "Finalizer build failed" }
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "Cargo build failed" }
rustc --edition=2021 banks.rs -L dependency=target/debug/deps --extern cuda_artifact_finalizer=target/debug/libcuda_artifact_finalizer.rlib --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\banks-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\banks-$PID.exe"
if ($LASTEXITCODE) { throw "Unexpected device result" }
```

```rust
use cuda_artifact_finalizer::{FinalizationOptions, Finalizer, FinalizerOutput, NamedInput};
type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;
fn main() -> Result<()> {
    const N: usize = 1 << 21;
    let repeat = std::env::args()
        .nth(1)
        .unwrap_or("12".into())
        .parse::<usize>()?;
    assert!((1..=128).contains(&repeat));
    const MODES: [u32; 4] = [0, 7, 31, 32];
    let f = Finalizer::discover()?;
    let ctx = cuda_core::Context::new(0)?;
    let s = ctx.new_stream()?;
    let opts = FinalizationOptions::new("sm_120".parse()?);
    let ir = r#"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"
@llvm.used = appending global [1 x ptr] [ptr @copy], section "llvm.metadata"
declare i32 @llvm.nvvm.read.ptx.sreg.tid.x()
declare i32 @llvm.nvvm.read.ptx.sreg.ctaid.x()
@stage = internal addrspace(3) global [1056 x i32] undef, align 16
declare void @llvm.nvvm.barrier0()
define void @copy(ptr noalias %out, ptr noalias readonly %in, i32 %mask) {
  %tid = call i32 @llvm.nvvm.read.ptx.sreg.tid.x()
  %block = call i32 @llvm.nvvm.read.ptx.sreg.ctaid.x()
  %base = shl i32 %block, 10
  %i = add i32 %base, %tid
  %r = lshr i32 %tid, 5
  %c = and i32 %tid, 31
  %pad = lshr i32 %mask, 5
  %bits = and i32 %mask, 31
  %pitch = add i32 32, %pad
  %wr = mul i32 %r, %pitch
  %wx = and i32 %r, %bits
  %wc = xor i32 %c, %wx
  %w = add i32 %wr, %wc
  %a = getelementptr [1056 x i32], ptr addrspace(3) @stage, i32 0, i32 %w
  %src = getelementptr i32, ptr %in, i32 %i
  %v = load i32, ptr %src, align 4
  store i32 %v, ptr addrspace(3) %a, align 4
  call void @llvm.nvvm.barrier0()
  %rr = mul i32 %c, %pitch
  %rx = and i32 %c, %bits
  %rc = xor i32 %r, %rx
  %read = add i32 %rr, %rc
  %b = getelementptr [1056 x i32], ptr addrspace(3) @stage, i32 0, i32 %read
  %z = load i32, ptr addrspace(3) %b, align 4
  %dst = getelementptr i32, ptr %out, i32 %i
  store i32 %z, ptr %dst, align 4
  ret void
}
!nvvmir.version = !{!0}
!0 = !{i32 2, i32 0, i32 3, i32 2}
!nvvm.annotations = !{!1}
!1 = !{ptr @copy, !"kernel", i32 1}
"#;
    let a = f
        .compiler()
        .compile_nvvm_ir_to_ltoir("copy.ll", ir.as_bytes(), &opts)?;
    let img = f.link_ltoir(
        &[NamedInput::new("copy.ltoir", &a)],
        &opts,
        FinalizerOutput::Cubin,
        &["copy"],
    )?;
    let module = ctx.load_module_from_image(&img)?;
    let fun = module.load_function("copy")?;
    let values = (1..=N as u32).collect::<Vec<_>>();
    let input = cuda_core::DeviceBuffer::from_host(&s, &values)?;
    let output = cuda_core::DeviceBuffer::<u32>::zeroed(&s, N)?;
    let check_result = |out: Vec<u32>| {
        for (i, v) in out.iter().enumerate() {
            let j = (i & !1023) + ((i & 31) << 5) + ((i >> 5) & 31);
            assert_eq!(*v, values[j]);
        }
    };
    let run = |mut mode: u32, dest: &cuda_core::DeviceBuffer<u32>| -> Result<()> {
        let mut x = input.cu_deviceptr();
        let mut y = dest.cu_deviceptr();
        let mut args = [
            std::ptr::from_mut(&mut y).cast(),
            std::ptr::from_mut(&mut x).cast(),
            std::ptr::from_mut(&mut mode).cast(),
        ];
        // SAFETY: Inputs and outputs are separate N-word allocations. Each block handles 1024 words.
        // The four modes use pitch 32 or 33, a bijective column XOR and a full-block barrier.
        assert!(MODES.contains(&mode));
        unsafe {
            cuda_core::launch_kernel_on_stream(
                &fun,
                ((N / 1024) as u32, 1, 1),
                (1024, 1, 1),
                0,
                &s,
                &mut args,
            )?;
        }
        Ok(())
    };
    for mode in MODES {
        let check = cuda_core::DeviceBuffer::<u32>::zeroed(&s, N)?;
        run(mode, &check)?;
        s.synchronize()?;
        check_result(check.to_host_vec(&s)?);
    }
    for _ in 0..10 {
        for m in MODES {
            run(m, &output)?;
        }
    }
    s.synchronize()?;
    let start = ctx.new_event_with_flags(Some(0))?;
    let stop = ctx.new_event_with_flags(Some(0))?;
    let mut obs = [[0_f32; 24]; 4];
    let orders = [[0, 1, 3, 2], [1, 2, 0, 3], [2, 3, 1, 0], [3, 0, 2, 1]];
    for trial in 0..24 {
        for k in orders[trial % 4] {
            start.record(&s)?;
            for _ in 0..repeat {
                run(MODES[k], &output)?;
            }
            stop.record(&s)?;
            obs[k][trial] = start.elapsed_ms(&stop)? * 1000.0 / repeat as f32;
        }
    }
    check_result(output.to_host_vec(&s)?);
    for (mode, mut row) in MODES.into_iter().zip(obs) {
        let faster = (0..24).filter(|&j| row[j] < obs[0][j]).count();
        row.sort_by(f32::total_cmp);
        let med = (row[11] + row[12]) / 2.0;
        println!(
            "mode {mode} us: {:.3} [{:.3}, {:.3}], {:.1} GB/s, faster {faster}/24",
            med,
            row[5],
            row[18],
            (N * 8) as f32 / (med * 1000.0)
        );
    }
    Ok(())
}
```

</details>

[回到源码路径](../map/decisions.md#step-10) · [回到实验目录](#top)

<a id="case-11"></a>

## 11　在 Windows 上只复验解码器的主机测试

`qwen_decoder_cute` 是单独的工作区。[编解码校验](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/models/qwen_decoder_cute/src/codec_ops.rs#L629-L633)通过名为 `m` 的库引用 `erf`，当前 MSVC 默认没找到 `m.lib`，初次链接报 LNK1181。这里给已安装的 Windows SDK x64 通用 C 运行库导入文件一份仅在临时目录中使用的副本，供本次链接查找。没有修改被测源文件。

在 `cuda-oxide/cute-rs-preview/models/qwen_decoder_cute` 目录中使用 PowerShell。沿用 CUDA 13.0 头文件与 libclang 环境。首次构建若本地还没有 Cargo.lock 指定的依赖，先运行 `cargo fetch --locked --target x86_64-pc-windows-msvc`。本机仅补齐了缺少的 `safetensors 0.7.0`。下列环境改动仅限此 PowerShell 进程，其他模型主机测试可在同一环境复用。

```powershell
$sdk = 'C:\Program Files (x86)\Windows Kits\10\Lib\10.0.26100.0\ucrt\x64\ucrt.lib'
$dir = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ([guid]::NewGuid().ToString()))
Copy-Item -LiteralPath $sdk -Destination (Join-Path $dir.FullName 'm.lib')
$env:LIB = "$($dir.FullName);$env:LIB"
$env:RAYON_NUM_THREADS = '1'
$env:RUST_MIN_STACK = '8388608'
$env:PATH = "$(rustc --print sysroot)\bin;$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo test --offline --locked -j 1 -p qwen_decoder_cute -- --test-threads=1 cache_step_rejects execution_transfer_requires execution_publication_rejects attention_geometry_
```

本批实际运行 5 项测试。它们验证游标、跨层一致性、发布约束与注意力分片几何。未测试 `erf` 的数值行为，未加载模型权重，未用 CUTLASS 编译或运行整个解码器。

[回到源码路径](../map/decisions.md#step-11) · [回到实验目录](#top)

<a id="case-12"></a>

## 12　不同分片存不同中间值，为什么能得到同一个答案

让分数已转换成以 2 为底的指数。第一片的分数为 `[0, 0]`，值为 `[1, 3]`，第二片分数为 `[2]`，值为 `[10]`，第三片为空。

- 直接算的权重比是 1、1、4，结果为 `(1 + 3 + 40) / 6 = 22/3`。
- 第一片与第二片的局部答案分别为 2 和 10，直接平均得到 6。这时局部归一化已经抹掉两片的总权重。
- 保留最大值、分母和加权和时，三元组是 `(0, 2, 4)` 与 `(2, 1, 10)`。把第一片的分子和分母都乘以四分之一，合并得到 `(1 + 10) / (0.5 + 1)`。
- 保留局部答案和权重和的以 2 为底对数时，两片对数是 1 和 2。减去 2 再取幂，权重比是 0.5 比 1，同样得到 `22/3`。

下面的 Python 3.11+ 脚本在主机做了 6000 次对照。枚举 125 组分数、4 个切分点、含空片的 6 个排列和 2 种合并法。这里只验证有限分数的合并恒等式，直接跳过空片。程序没有模拟 f16 中间舍入、BF16 写回、硬件指数近似和具体掩码哨兵。

<details>
<summary>展开无依赖的标量对照</summary>

```python
from itertools import product, permutations
from math import exp2, log2, fsum, isclose, inf

def combine(data, use_lse):
    # Scores already include the conversion to base 2.
    pieces = []
    for part in data:
        if not part:
            continue
        m = max(s for s, _ in part)
        d = fsum(exp2(s - m) for s, _ in part)
        a = fsum(exp2(s - m) * v for s, v in part)
        pieces.append((m + log2(d), 1.0, a / d) if use_lse else (m, d, a))
    if not pieces:
        raise ValueError("At least one visible key is required")
    m = max(x[0] for x in pieces)
    return (fsum(a * exp2(t - m) for t, d, a in pieces)
            / fsum(d * exp2(t - m) for t, d, a in pieces))

n = 0
for scores in product((-1000, -1, 0, 2, 1000), repeat=3):
    full = list(zip(scores, (1, 3, 10)))
    top = max(scores)
    target = (fsum(v * exp2(s - top) for s, v in full)
              / fsum(exp2(s - top) for s in scores))
    for split in (0, 1, 2, 3):
        for order in permutations((full[:split], full[split:], [])):
            for use_lse in (True, False):
                assert isclose(combine(order, use_lse), target, rel_tol=2e-13)
                n += 1
print("checks", n)
print("example", combine([[(0, 1), (0, 3)], [(2, 10)], []], False))
```

</details>

[回到源码路径](../map/decisions.md#step-12) · [回到实验目录](#top)

<a id="case-13"></a>

## 13　同一个提示，空内核和实际写入的块尺寸不同

设备目标相同，`sm_120`。先用 `cutile-ir` 构造无输入、立即返回的入口，分别调用能力校验器和独立写入器。只要写出字节，就用 `tileirdisasm` 核对原值，再交给同一个 `tileiras 13.5.79`。第二组从 `KernelCompiler` 编译写入 4096 个 f32 的内核，走包括校验在内的正常路径。在 CUDA 13.0 的 `cuobjdump -elf` 输出中读取 `EIATTR_REQNTID` 的 x 分量，另两维均为 1。

| 字节码版本 | 提示的工作 warp | 能力校验 | 独立写入 | 空入口 cubin | 写 4096 项的 cubin |
| --- | ---: | --- | --- | ---: | ---: |
| 13.2 | 4 或 16 | 拒绝 | 拒绝 | 无输入 | 未试 |
| 13.3 | 4 | 通过 | 通过 | 32 | 128 |
| 13.3 | 16 | 通过 | 通过 | 32 | 512 |
| 13.4 | 4 | 通过 | 通过 | 32 | 128 |
| 13.4 | 16 | 拒绝 | 通过 | 32 | 编译阶段拒绝 |
| 13.5 | 4 | 通过 | 通过 | 32 | 128 |
| 13.5 | 16 | 通过 | 通过 | 32 | 512 |

最值得注意的是 13.4 的 16。独立写入器保留了这个值，反汇编可见，当前工具也接受这个**空**入口。正常编译填充入口时，仓库在编译阶段报告 `invalid optimization hint`。这不能证明旧版汇编器会接受同一输入，也不能从空内核推出有实际工作的 13.4 内核行为。11 份 cubin 都只检查了产物，没有借此测占用率、速度或结果。

<details>
<summary>展开两组 Rust 代码和复验命令</summary>

沿用[第 3 批环境](#case-03)。在 `cutile-rs` 目录启动命令，`PATH` 能找到 13.5 的 `tileiras` 和 `tileirdisasm`，以及 13.0 的 `cuobjdump`。将两段代码分别存为 `workers.rs`、`worker_fill.rs`，放在 `$dir` 指定的新临时目录内。输出与源码放在一起。

```powershell
$dir = New-Item -ItemType Directory -Path (Join-Path $env:TEMP ([guid]::NewGuid().ToString()))
# 将下方两个 Rust 文件存入 $dir 后再继续。
cargo build --offline --locked -j 1 -p cutile -p cutile-compiler -p cutile-ir
if ($LASTEXITCODE) { throw "build failed" }
rustc --edition 2021 "$dir\workers.rs" -L dependency=target/debug/deps --extern cutile_ir=target/debug/libcutile_ir.rlib -o "$dir\workers.exe"
if ($LASTEXITCODE) { throw "workers build failed" }
rustc --edition 2021 "$dir\worker_fill.rs" -L dependency=target/debug/deps --extern cutile=target/debug/libcutile.rlib --extern cutile_compiler=target/debug/libcutile_compiler.rlib --extern cutile_ir=target/debug/libcutile_ir.rlib -o "$dir\worker_fill.exe"
if ($LASTEXITCODE) { throw "worker_fill build failed" }
Push-Location -LiteralPath $dir.FullName
try {
    & .\workers.exe
    & .\worker_fill.exe
    Get-ChildItem -Filter '*.cubin' | ForEach-Object {
        $_.Name
        $ir = [IO.Path]::ChangeExtension($_.FullName, "tileir")
        tileirdisasm $ir | Select-String "num_worker_warps_per_cta"
        cuobjdump -elf $_.FullName | Select-String 'EIATTR_REQNTID' -Context 0,2
    }
} finally { Pop-Location }
```

`workers.rs`

```rust
use cutile_ir::builder::{append_op, build_single_block_region, OpBuilder};
use cutile_ir::bytecode::{write_bytecode_version, BytecodeVersion as V, Opcode};
use cutile_ir::capabilities::TargetCapabilities;
use cutile_ir::ir::*;
use std::process::Command;
fn main() {
    for v in [V::V13_2, V::V13_3, V::V13_4, V::V13_5] {
        for warps in [4, 16] {
            let mut m = Module::new("workers");
            let (r, b, _) = build_single_block_region(&mut m, &[]);
            let (ret, _) = OpBuilder::new(Opcode::Return, Location::Unknown).build(&mut m);
            append_op(&mut m, b, ret);
            let hints = OptimizationHints {
                entries: vec![(
                    "sm_120".into(),
                    vec![("num_worker_warps_per_cta".into(), Attribute::i32(warps))],
                )],
            };
            let (f, _) = OpBuilder::new(Opcode::Entry, Location::Unknown)
                .attr("sym_name", Attribute::String("probe".into()))
                .attr(
                    "function_type",
                    Attribute::Type(Type::Func(FuncType {
                        inputs: vec![],
                        results: vec![],
                    })),
                )
                .attr("optimization_hints", Attribute::OptimizationHints(hints))
                .region(r)
                .build(&mut m);
            m.functions.push(f);
            let valid = TargetCapabilities::new(v, "sm_120")
                .validate_module(&m)
                .is_ok();
            let data = write_bytecode_version(&m, v);
            println!("{v} workers={warps} valid={valid} writer={}", data.is_ok());
            if data.is_err() {
                continue;
            }
            let path = format!("v{v}_{warps}");
            let file = format!("{path}.tileir");
            std::fs::write(&file, data.unwrap()).unwrap();
            let status = Command::new("tileiras")
                .args([
                    "--gpu-name",
                    "sm_120",
                    "--opt-level",
                    "3",
                    &file,
                    "-o",
                    &format!("{path}.cubin"),
                ])
                .status()
                .unwrap();
            println!("tileiras {status}");
        }
    }
}
```

`worker_fill.rs`

```rust
use cutile::compile_api::KernelCompiler;
use cutile_compiler::hints::CompileOptions;
use cutile_ir::bytecode::BytecodeVersion as V;
use std::process::Command;
#[cutile::module]
mod demo {
    use cutile::core::*;
    #[cutile::entry]
    fn ones<const S: [i32; 1]>(out: &mut Tensor<f32, S>) {
        let row: Tile<f32, S> = constant(1.0f32, out.shape());
        out.store(row);
    }
}
fn main() {
    std::thread::Builder::new()
        .stack_size(32 * 1024 * 1024)
        .spawn(run)
        .unwrap()
        .join()
        .unwrap();
}
fn run() {
    for v in [V::V13_3, V::V13_4, V::V13_5] {
        for n in [4, 16] {
            let artifact = KernelCompiler::new(demo::__module_ast_self, "demo", "ones")
                .target("sm_120")
                .bytecode_version(v)
                .generics(vec!["4096".to_owned()])
                .strides(&[("out", &[1])])
                .options(CompileOptions::default().num_worker_warps_per_cta(n))
                .compile();
            let a = match artifact {
                Ok(a) => a,
                Err(e) => {
                    println!("{v} {n}: {e}");
                    continue;
                }
            };
            let file = format!("fill{v}_{n}");
            std::fs::write(format!("{file}.tileir"), a.bytecode().unwrap()).unwrap();
            let status = Command::new("tileiras")
                .args([
                    "--gpu-name",
                    "sm_120",
                    "--opt-level",
                    "3",
                    &format!("{file}.tileir"),
                    "-o",
                    &format!("{file}.cubin"),
                ])
                .status()
                .unwrap();
            println!("{v} {n}: {status}");
        }
    }
}
```

</details>

[回到源码路径](../map/decisions.md#step-13) · [回到实验目录](#top)

<a id="case-14"></a>

## 14　捕获的是工作安排和地址，地址里的值可以换

一个块 256 个线程，每个线程给自己的 32 位整数加一。同一流上连续提交 15 次，分别用逐次调用和图重放执行。捕获后、首次重放前先确认设备数组全零。之后向同一个地址依次填 0、7、0，重放得到三份独立的 256 元素快照，全部分别为 15、22、15。最后才重新核对三份，避免检查刚写出的结果却没发现上一份被覆盖。

| 独立启动程序 | 逐次提交 μs | 图重放 μs | 同轮重放耗时更短 |
| --- | ---: | ---: | ---: |
| 1 | 129.010 | 13.510 | 20 / 20 |
| 2 | 168.609 | 17.435 | 20 / 20 |
| 3 | 157.090 | 16.930 | 20 / 20 |

每次 20 轮，交换先后。每个同流事件区间包含 64 组，每组 15 次加一，报告单组中位数。区间外重置输入，并检查每个值都等于 960。没有计入编译、捕获、实例化、输入复制和主机回读。设备事件仍可见流等待主机提交的空隙，驱动批处理和主机包装层也会影响这些微秒数。

**比较边界**　这段辅助程序用 1 KiB 数据放大逐次发射短任务的开销，使用独立的 NVVM 内核。只有被比较的两条路径完成的操作相同。Qwen 的一次预测有投影、注意力、选择、反馈和保护检查等不同工作，模型的输入输出复制与同步仍要单算。没有加载模型权重或测整帧延迟。

<details>
<summary>展开 SM120 复验命令与 Rust 程序</summary>

在 `cuda-oxide` 目录把下面的 Rust 代码另存为 `replay.rs`，或放在临时目录并将命令中的源文件路径改到该处。沿用[双模块实验](checks.md#two-modules)的工具环境，主机绑定和链接器分别构建。PowerShell 中的 `CUDA_PATH` 指向 13.0，`LIBCLANG_PATH` 指向含 `libclang.dll` 的目录。

```powershell
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo build --offline --locked -j 1 -p cuda-artifact-finalizer
if ($LASTEXITCODE) { throw "Finalizer build failed" }
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "Cargo build failed" }
rustc --edition=2021 replay.rs -L dependency=target/debug/deps --extern cuda_artifact_finalizer=target/debug/libcuda_artifact_finalizer.rlib --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\replay-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\replay-$PID.exe"
if ($LASTEXITCODE) { throw "Unexpected device result" }
```

```rust
use cuda_artifact_finalizer::{FinalizationOptions, Finalizer, FinalizerOutput, NamedInput};
use cuda_core::{sys, DriverError};
type R<T> = Result<T, Box<dyn std::error::Error>>;
fn check(e: sys::CUresult) -> R<()> {
    if e == sys::cudaError_enum_CUDA_SUCCESS {
        Ok(())
    } else {
        Err(DriverError(e).into())
    }
}
fn main() -> R<()> {
    let ir = r#"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"
@llvm.used = appending global [1 x ptr] [ptr @inc], section "llvm.metadata"
declare i32 @llvm.nvvm.read.ptx.sreg.tid.x()
define void @inc(ptr %buf) {
  %i = call i32 @llvm.nvvm.read.ptx.sreg.tid.x()
  %p = getelementptr i32, ptr %buf, i32 %i
  %x = load i32, ptr %p, align 4
  %y = add i32 %x, 1
  store i32 %y, ptr %p, align 4
  ret void
}
!nvvmir.version = !{!0}
!0 = !{i32 2, i32 0, i32 3, i32 2}
!nvvm.annotations = !{!1}
!1 = !{ptr @inc, !"kernel", i32 1}
"#;
    let ctx = cuda_core::Context::new(0)?;
    let s = ctx.new_stream()?;
    let f = Finalizer::discover()?;
    let opts = FinalizationOptions::new("sm_120".parse()?);
    let a = f
        .compiler()
        .compile_nvvm_ir_to_ltoir("inc.ll", ir.as_bytes(), &opts)?;
    let image = f.link_ltoir(
        &[NamedInput::new("inc.ltoir", &a)],
        &opts,
        FinalizerOutput::Cubin,
        &["inc"],
    )?;
    let m = ctx.load_module_from_image(&image)?;
    let fun = m.load_function("inc")?;
    let mut fixed = cuda_core::DeviceBuffer::from_host(&s, &[0u32; 256])?;
    let base = fixed.cu_deviceptr();
    let eager = || -> R<()> {
        let mut p = base;
        let mut args = [std::ptr::from_mut(&mut p).cast()];
        for _ in 0..15 {
            // SAFETY: Exactly 256 words, one distinct word per lane, a fixed live allocation.
            unsafe {
                cuda_core::launch_kernel_on_stream(&fun, (1, 1, 1), (256, 1, 1), 0, &s, &mut args)?;
            }
        }
        Ok(())
    };
    eager()?;
    s.synchronize()?;
    fixed.copy_from_host(&s, &[0; 256])?;
    let mut graph = std::ptr::null_mut();
    let mut exec = std::ptr::null_mut();
    // SAFETY: Single-threaded test. Capture only on the private, nondefault stream.
    // Module, stream, context and fixed allocation remain alive through graph destruction.
    unsafe {
        check(sys::cuStreamBeginCapture_v2(
            s.cu_stream(),
            sys::CUstreamCaptureMode_enum_CU_STREAM_CAPTURE_MODE_THREAD_LOCAL,
        ))?;
        let pending = eager();
        check(sys::cuStreamEndCapture(s.cu_stream(), &mut graph))?;
        pending?;
        check(sys::cuGraphInstantiateWithFlags(&mut exec, graph, 0))?;
    }
    assert_eq!(fixed.to_host_vec(&s)?, vec![0; 256]);
    let replay = || unsafe { check(sys::cuGraphLaunch(exec, s.cu_stream())) };
    let mut saved = Vec::new();
    for x in [0u32, 7, 0] {
        fixed.copy_from_host(&s, &[x; 256])?;
        assert_eq!(fixed.cu_deviceptr(), base);
        replay()?;
        s.synchronize()?;
        saved.push(fixed.to_host_vec(&s)?);
    }
    for (y, buf) in [15, 22, 15].into_iter().zip(&saved) {
        assert_eq!(buf, &vec![y; 256]);
    }
    println!(
        "saved: {:?}",
        saved.iter().map(|v| v[0]).collect::<Vec<_>>()
    );
    let start = ctx.new_event_with_flags(Some(0))?;
    let end = ctx.new_event_with_flags(Some(0))?;
    let mut obs = [[0_f32; 20]; 2];
    for j in 0..20 {
        for k in [j % 2, 1 - j % 2] {
            fixed.copy_from_host(&s, &[0; 256])?;
            start.record(&s)?;
            for _ in 0..64 {
                if k == 0 {
                    eager()?
                } else {
                    replay()?
                }
            }
            end.record(&s)?;
            obs[k][j] = start.elapsed_ms(&end)? * 1000.0 / 64.0;
            assert_eq!(fixed.to_host_vec(&s)?, vec![960; 256]);
        }
    }
    let wins = (0..20).filter(|&j| obs[0][j] > obs[1][j]).count();
    for row in &mut obs {
        row.sort_by(f32::total_cmp);
    }
    for row in obs {
        println!(
            "us {:.3}, [{:.3}, {:.3}], wins {wins}/20",
            (row[9] + row[10]) * 0.5,
            row[4],
            row[15]
        );
    }
    // SAFETY: All launches completed before this point. Destroy both owned handles once.
    unsafe {
        check(sys::cuGraphExecDestroy(exec))?;
        check(sys::cuGraphDestroy(graph))?;
    }
    Ok(())
}
```

</details>

[回到源码路径](../map/decisions.md#step-14) · [回到实验目录](#top)

<a id="case-15"></a>

## 15　单独检查幅值，别只看余弦

用模型自己的 `quantize_matrix_nvfp4`、`dequantize_nvfp4_row` 与 `cosine_similarity_bf16` 做主机实验。先看负载最小的一行，再看跨越尺度布局的 128 行边界。K 均为 64，每行有 4 个有效尺度。

| 行数 | BF16 字节 | 打包值字节 | 尺度分配字节 | 实际使用的尺度字节 | 总计 NVFP4 字节 |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 128 | 32 | 512 | 4 | 544 |
| 128 | 16,384 | 4,096 | 512 | 512 | 4,608 |
| 129 | 16,512 | 4,128 | 1,024 | 516 | 5,152 |

**再测同样布局下的单位差异。** 取 64 个值全为 6 的一行。为模拟编码后的放大因子，在主机把一行分别乘以 1、16、64 后送给同一函数。这里每个目标值和比例都能精确表示。三种情况下数据字节都是 `0x77`，首个尺度字节依次为 `0x38`、`0x58`、`0x68`。这些结果是主机实测，下面按源码的末端系数做代数对照。

| 权重尺度倍率 | 输入尺度倍率 | 末端除数 | 一行点积 |
| ---: | ---: | ---: | ---: |
| 64 | 16 | 1024 | 2,304 |
| 1 | 16 | 1024 | 36 |

两个值相差 64 倍，将它们分别重复 8 次送进仓库的余弦函数，返回值仍为 1。对相同 BF16 数据比较两条构造路径时，建议同时记录输出范数之比、最大绝对误差和尺度原始字节。可选 1 行和 16 行分别覆盖解码及矩阵乘分支。

**证据范围**　已证实主机编码结果与公式差异。放大主机输入是专为这组可精确表示的数构造的对照，不能代替实际设备转换、近似倒数、分组归约或饱和路径。这里没有调用真实 GPU 投影或导入 8B 权重。仓库基准明确走 GPU 量化权重，风险出在把未放大的主机尺度直接交给同样的投影末端。尚未实测该组合在整条设备链上的输出。

<details>
<summary>展开仅运行主机函数的复验程序</summary>

在 `cuda-oxide/cute-rs-preview/models/qwen3_8b_cute` 下，沿用[主机测试环境](#case-11)与已锁定依赖。纯主机 Cargo 构建不提供设备产物锚点，直接链接曾报 LNK2001。下面在单独的 PowerShell 进程把设备包所有者限定为测试名，让模型按[宏的选择规则](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/mod.rs#L931-L955)省去设备锚点引用。这个设置只用于此主机实验，不可拿它验证设备模块装载。

```powershell
$env:CUDA_OXIDE_DEVICE_CODEGEN_CRATE='scale_check'
$target='../qwen_decoder_cute/target'
cargo build --offline --locked -j 1 --lib -p qwen3_8b_cute -p cute-rs --target-dir $target
if ($LASTEXITCODE) { throw "build failed" }
rustc --edition 2024 scale_check.rs -L "dependency=$target/debug/deps" --extern "cute_rs=$target/debug/libcute_rs.rlib" --extern "qwen3_8b_cute=$target/debug/libqwen3_8b_cute.rlib" -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\scale_check-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\scale_check-$PID.exe"
```

```rust
use cute_rs::BFloat16 as B;
use qwen3_8b_cute::benchmark::cosine_similarity_bf16 as cosine;
use qwen3_8b_cute::nvfp4::{
    canonical_scale_offset as off, dequantize_nvfp4_row as unpack, quantize_matrix_nvfp4 as pack,
};
fn row(boost: f32) -> Vec<f32> {
    let input = vec![B::from_f32(6.0 * boost); 64];
    let (v, s) = pack(&input, 1, 64).unwrap();
    assert!(v.iter().all(|&b| b == 0x77));
    let decoded = unpack(&v, &s, 0, 64);
    assert!(decoded.iter().all(|&x| x == 6.0 * boost));
    println!(
        "factor={boost}, value={:02x}, scale={:02x}",
        v[0],
        s[off(1, 0, 0)]
    );
    decoded
}
fn main() {
    for rows in [1usize, 128, 129] {
        let k = 64;
        let input = (0..rows * k)
            .map(|i| B::from_f32(6.0 * (1u32 << ((i / 16) % 7)) as f32))
            .collect::<Vec<_>>();
        let (v, s) = pack(&input, rows, k).unwrap();
        let mut visited = std::collections::BTreeSet::new();
        for r in 0..rows {
            for g in 0..k / 16 {
                assert!(visited.insert(off(k / 64, r, g)));
            }
            for (c, x) in unpack(&v, &s, r, k).into_iter().enumerate() {
                assert_eq!(x, input[r * k + c].to_f32());
            }
        }
        println!(
            "rows={rows}: BF16={} values={} scales={} used={}",
            input.len() * 2,
            v.len(),
            s.len(),
            visited.len()
        );
    }
    let host = row(1.0);
    let x = row(16.0);
    let w = row(64.0);
    let project = |a: &[f32]| a.iter().zip(&x).map(|(a, b)| a * b).sum::<f32>() / 1024.0;
    let small = project(&host);
    let reference = project(&w);
    let cos = cosine(&[B::from_f32(small); 8], &[B::from_f32(reference); 8]);
    println!("host={small} boosted={reference} cosine={cos}");
    assert_eq!((small, reference), (36.0, 2304.0));
    assert!((cos - 1.0).abs() < 1.0e-12);
}
```

</details>

[回到源码路径](../map/decisions.md#step-15) · [回到实验目录](#top)

<a id="case-16"></a>

## 16　检查每个乘法的真实输入

[原始 GEMV 测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs#L89-L119)为两个尺度输入都构造了 UE8M0。虽然测试说明里写着 NVFP4，直接拿通过结果给 Qwen 的 E4M3 路径作证会漏掉格式选择。第二次在临时测试中把两次构造和相应文本断言一起替换为 E4M3。两次都运行原有导出断言，再沿着导出文本中每一个标量定义回溯操作数。

| 尺度类型 | 尺度第一次扩展 | 整个点积的向量加载 | 浮点乘法 | 浮点加法 | 顺序与来源逐项符合 |
| --- | --- | ---: | ---: | ---: | ---: |
| UE8M0 | bf16 | 6 | 192 | 64 | 64 / 64 |
| E4M3 | f16 | 6 | 192 | 64 | 64 / 64 |

第 `i` 项拿每边的第 `i / 32` 段、第 `i % 32` 个数，对应尺度是同一边第三个向量的第 `i / 16` 项，下标从 0 开始且除法取整。按 `((a × scale_a) × b) × scale_b` 计算，再加到前一项的累积值上。两条导出链都没有为某个权重构造器额外加乘数。这个检查只覆盖交给 CUTLASS 的文本，和[主机倍率对照](#case-15)互补，不能替代最终设备测量。

<details>
<summary>展开复验脚本</summary>

在 `cuda-oxide` 下沿用 Rust 工作区工具链、libclang 与 CUDA 头文件环境。把下面的脚本存到仓库外，使用 Python 3 运行。依赖路径由 Cargo 逐条提供，临时源码与输出写到系统临时目录。测试从固定快照提取，未修改工作树内的集成测试。

```python
from pathlib import Path
import json, subprocess, tempfile, re

env_dir = Path(tempfile.mkdtemp(prefix="cute-shape-"))
deps = {"cuda_oxide_mlir_export", "dialect_cute", "dialect_mir", "pliron"}
args = {}
p = subprocess.Popen(["cargo","test","--offline","--locked","-j","1","-p",
    "cuda-oxide-mlir-export","--test","cute_gemv","--no-run","--message-format=json"],
    stdout=subprocess.PIPE, text=True, encoding="utf-8")
for line in p.stdout:
    event=json.loads(line)
    if event["reason"]!="compiler-artifact":
        continue
    name=event["target"]["name"]
    if name in deps:
        for file in event["filenames"]:
            if file.endswith(".rlib"):
                args[name]=file
assert p.wait()==0 and set(args)==deps
original=subprocess.check_output(["git","show",
    "b6464743ab49bf4fc058e22fd180bc52c0556fcd:cuda-oxide/crates/cuda-oxide-mlir-export/tests/cute_gemv.rs"
    ],encoding="utf-8")
assert original.count("::new_ue8m0(")==2
for label,src in [("ue",original),("e4",original.replace("::new_ue8m0(","::new_e4m3(")
                    .replace("f8E8M0FNU","f8E4M3FN"))]:
    src=src.replace("let text = translate_gemv(&ctx, &module);",
        'let text = translate_gemv(&ctx, &module); std::fs::write("result.mlir", &text).unwrap();')
    source=env_dir/(label+".rs")
    source.write_text(src,encoding="utf-8")
    exe=env_dir/(label+".exe")
    cmd=["rustc","--edition=2024","--test",str(source),"-L","dependency=target/debug/deps","-o",str(exe)]
    for name,file in args.items():
        cmd+=["--extern",name+"="+file]
    subprocess.run(cmd,check=True)
    run=subprocess.run([str(exe),"--test-threads=1"],cwd=env_dir,stdout=subprocess.PIPE)
    assert run.returncode==0,run.stdout[:440]
    text=(env_dir/"result.mlir").read_text("utf-8")
    print(label,[(k,text.count('"'+k+'"')) for k in ["cute.memref.load_vec","nvgpu.cvt_fpext","arith.mulf","arith.addf","arith.divf"]])
    # Match definitions and follow the actual operands. Do not rely on SSA numbering.
    extracts={}
    for out,op,source,index in re.findall(
            r'(%\w+) = "(llvm.extractvalue|vector.extract)"\((%\w+)\).*?array<i64: (\d+)>',text):
        extracts[out]=(source,int(index))
    arithmetic=re.findall(r'(%\w+) = "arith.(mulf|addf)"\((%\w+), (%\w+)\)',text)
    assert len(arithmetic)==256
    previous=left=right=None
    for i in range(64):
        a,b,c,d=arithmetic[i*4:(i+1)*4]
        assert [x[1] for x in [a,b,c,d]]==["mulf","mulf","mulf","addf"]
        assert (b[2],c[2],d[3])==(a[0],b[0],c[0])
        assert previous is None or d[2]==previous
        previous=d[0]
        for side,value,scale in [(0,a[2],a[3]),(1,b[3],c[3])]:
            chunk,lane=extracts[value]
            factors,group=extracts[scale]
            origin,half=extracts[chunk]
            assert extracts[factors]==(origin,2)
            assert (half,lane,group)==(i//32,i%32,i//16)
            if i==0:
                if side==0: left=origin
                else: right=origin
            assert origin==(left if side==0 else right)
    assert left!=right and '"arith.divf"' not in text
    print("ordered terms checked",len(arithmetic)//4)
```

</details>

[回到源码路径](../map/decisions.md#step-16) · [回到实验目录](#top)

<a id="case-17"></a>

## 17　在设备上读一张没有对齐填充的表

最小实验将四个指针和两个标签排成 34 字节。目标 A 存 3、13、23、33，目标 B 存 5、15、25、35。四个指针槽的起点分别是 1、9、17、25。先预测结果，再看 PTX 中 `table[34]` 的初始化式。

| 来源 | 符号表达式 | 设备检查 | 本次读数 |
| --- | --- | --- | ---: |
| 开头 | 字节 0 | 标签 | 7 |
| 槽 1 | A | 读首元素 | 3 |
| 槽 2 | B | 读首元素 | 5 |
| 槽 3 | A + 8 字节 | 读下标 2 | 23 |
| 槽 4 | A + 16 字节 | 只减去槽 1 的地址 | 16 |
| 结尾 | 字节 33 | 标签 | 9 |

SM120 本次输出的 PTX 使用 `.align 1 .u8 table[34]`，每个指针分成八个字节掩码表达式，依次作用于 `generic(a)`、`generic(b)`、`generic(a)+8`、`generic(a)+16`。随后从同一份 LTO 输入生成 cubin 并加载，核对六项。源槽未对齐，指向的三个可读整数仍按 4 字节对齐。

这里直接输入现代 LLVM 文本，隔离验证后端能否兑现这种表示。配套仓库测试检查 Rust 常量来源、存储类型和导出文本。没有将整个 Rust 示例编译到设备，不能把这两组证据相加当成一次端到端运行。

<details>
<summary>展开 SM120 复验命令与 Rust 程序</summary>

在 `cuda-oxide` 目录把下面的 Rust 代码另存为 `addr.rs`，或放在临时目录并将命令中的源文件路径改到该处。沿用[双模块实验](checks.md#two-modules)的工具环境，主机绑定和链接器分别构建。PowerShell 中的 `CUDA_PATH` 指向 13.0，`LIBCLANG_PATH` 指向含 `libclang.dll` 的目录。

```powershell
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo build --offline --locked -j 1 -p cuda-artifact-finalizer
if ($LASTEXITCODE) { throw "Finalizer build failed" }
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "Cargo build failed" }
rustc --edition=2021 addr.rs -L dependency=target/debug/deps --extern cuda_artifact_finalizer=target/debug/libcuda_artifact_finalizer.rlib --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\addr-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\addr-$PID.exe"
if ($LASTEXITCODE) { throw "Unexpected device result" }
```

```rust
use cuda_artifact_finalizer::{FinalizationOptions, Finalizer, FinalizerOutput, NamedInput};
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let f = Finalizer::discover()?;
    let ctx = cuda_core::Context::new(0)?;
    let s = ctx.new_stream()?;
    let ir = r#"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"
@llvm.used = appending global [1 x ptr] [ptr @lookup], section "llvm.metadata"
@a = addrspace(1) global [4 x i32] [i32 3, i32 13, i32 23, i32 33], align 4
@b = addrspace(1) global [4 x i32] [i32 5, i32 15, i32 25, i32 35], align 4
@table = addrspace(1) global <{ i8, i64, i64, i64, i64, i8 }> <{
  i8 7,
  i64 ptrtoint (ptr addrspacecast (ptr addrspace(1) @a to ptr) to i64),
  i64 ptrtoint (ptr addrspacecast (ptr addrspace(1) @b to ptr) to i64),
  i64 ptrtoint (ptr addrspacecast (ptr addrspace(1) getelementptr (i8, ptr addrspace(1) @a, i64 8) to ptr) to i64),
  i64 ptrtoint (ptr addrspacecast (ptr addrspace(1) getelementptr (i8, ptr addrspace(1) @a, i64 16) to ptr) to i64),
  i8 9
}>, align 1
define void @lookup(ptr %out) {
  %tag = load volatile i8, ptr addrspace(1) @table, align 1
  %t = zext i8 %tag to i32
  store i32 %t, ptr %out, align 4
  %slot1 = getelementptr i8, ptr addrspace(1) @table, i64 1
  %p1 = load volatile ptr, ptr addrspace(1) %slot1, align 1
  %out1 = getelementptr i32, ptr %out, i64 1
  %v1 = load volatile i32, ptr %p1, align 4
  store i32 %v1, ptr %out1, align 4
  %slot2 = getelementptr i8, ptr addrspace(1) @table, i64 9
  %p2 = load volatile ptr, ptr addrspace(1) %slot2, align 1
  %out2 = getelementptr i32, ptr %out, i64 2
  %v2 = load volatile i32, ptr %p2, align 4
  store i32 %v2, ptr %out2, align 4
  %slot3 = getelementptr i8, ptr addrspace(1) @table, i64 17
  %p3 = load volatile ptr, ptr addrspace(1) %slot3, align 1
  %out3 = getelementptr i32, ptr %out, i64 3
  %v3 = load volatile i32, ptr %p3, align 4
  store i32 %v3, ptr %out3, align 4
  %slot4 = getelementptr i8, ptr addrspace(1) @table, i64 25
  %p4 = load volatile ptr, ptr addrspace(1) %slot4, align 1
  %out4 = getelementptr i32, ptr %out, i64 4
  %lo = ptrtoint ptr %p1 to i64
  %hi = ptrtoint ptr %p4 to i64
  %dist = sub i64 %hi, %lo
  %v4 = trunc i64 %dist to i32
  store i32 %v4, ptr %out4, align 4
  %last = getelementptr i8, ptr addrspace(1) @table, i64 33
  %tail = load volatile i8, ptr addrspace(1) %last, align 1
  %u = zext i8 %tail to i32
  %out5 = getelementptr i32, ptr %out, i64 5
  store i32 %u, ptr %out5, align 4
  ret void
}
!nvvmir.version = !{!0}
!0 = !{i32 2, i32 0, i32 3, i32 2}
!nvvm.annotations = !{!1}
!1 = !{ptr @lookup, !"kernel", i32 1}
"#;
    let opts = FinalizationOptions::new("sm_120".parse()?);
    let a = f
        .compiler()
        .compile_nvvm_ir_to_ltoir("lookup.ll", ir.as_bytes(), &opts)?;
    let inputs = [NamedInput::new("lookup.ltoir", &a)];
    let ptx = f.link_ltoir(&inputs, &opts, FinalizerOutput::Ptx, &["lookup"])?;
    for l in String::from_utf8_lossy(&ptx)
        .lines()
        .filter(|l| l.contains("table") && l.contains("="))
    {
        println!("{l}");
    }
    let image = f.link_ltoir(&inputs, &opts, FinalizerOutput::Cubin, &["lookup"])?;
    let module = ctx.load_module_from_image(&image)?;
    let fun = module.load_function("lookup")?;
    let output = cuda_core::DeviceBuffer::from_host(&s, &[u32::MAX; 6])?;
    let mut out = output.cu_deviceptr();
    let mut args = [std::ptr::from_mut(&mut out).cast()];
    // SAFETY: Only one lane writes the six allocated words. Slot four is never dereferenced.
    unsafe {
        cuda_core::launch_kernel_on_stream(&fun, (1, 1, 1), (1, 1, 1), 0, &s, &mut args)?;
    }
    s.synchronize()?;
    let got = output.to_host_vec(&s)?;
    println!("{got:?}");
    assert_eq!(got, [7, 3, 5, 23, 16, 9]);
    Ok(())
}
```

</details>

[回到源码路径](../map/decisions.md#step-17) · [回到实验目录](#top)

<a id="case-18"></a>

## 18　固定词元数，改变每个专家拿到的行数

**先复核原例。** 在 [cuTile 环境](#case-03)用默认小配置，H 与 I 都为 1024，共 8 个专家，每个词元走 4 条路由。先批量 4，再批量 8，刚好分别落在两两比较、直方图两侧。直接启动和图重放的 4 次检查都通过，程序显示最大绝对误差 0.000000。每次都在计时关闭时核对。

```powershell
cargo run --offline --locked -j 1 -p cutile-examples --example nvfp4_moe -- --shape small --batch 4 --check-only
cargo run --offline --locked -j 1 -p cutile-examples --example nvfp4_moe -- --shape small --batch 8 --check-only
```

**再单独测路由。** 专家数设为 192，每组固定 16 行。只分配路由表，跳过完整模型的权重。CPU 按专家逐个分桶，GPU 使用原内核，逐条比对词元、目标专家、有效行范围和槽位唯一性。直方图另核对每个计数、前缀和末端。原子更新可以打乱同一专家内部的顺序，因此只有两两比较路径额外校验原序名次。

| 输入 | 实际组数 / 预留 | 有效行 / 实际组容量 |
| --- | ---: | ---: |
| 4 个词元，两两比较 | 4 / 16 | 16 / 64 |
| 同一输入，强制用直方图 | 4 / 16 | 16 / 64 |
| 5 个词元，直方图 | 4 / 20 | 20 / 64 |
| 256 个词元，只选前四个 | 64 / 244 | 1024 / 1024 |
| 同批量，轮转 192 个 | 192 / 244 | 1024 / 3072 |
| 同批量，固定第一位，其他三位轮转 | 207 / 244 | 1024 / 3312 |
| 同批量，52 个各 17 行，140 个各 1 行 | 244 / 244 | 1024 / 3904 |

七次合计 4148 条路由。最后一组构造先按专家把编号写成一维序列，再让词元 t 取下标 `t + 256 × slot`。这样既达到预留上界，又不会让同一个词元重复选专家。5 个词元的输入也从独立程序调用，原例的命令行只接受二次幂批量。

<details>
<summary>在 cutile-rs 下复验路由元数据</summary>

沿用第 03 题环境，主机使用 CUDA 13.0，汇编器为 13.5.79。把下方 Rust 程序另存为临时目录里的 `route_probe.rs`，运行以下 PowerShell 命令。

```powershell
cargo build --offline --locked -j 1 -p cutile -p cutile-kernels
if ($LASTEXITCODE) { throw "cargo build failed" }
rustc --edition=2024 "$env:TEMP\route_probe.rs" -L dependency=target/debug/deps --extern cutile=target/debug/libcutile.rlib --extern cutile_kernels=target/debug/libcutile_kernels.rlib -L "native=$env:CUDA_TOOLKIT_PATH\lib\x64" -o "$env:TEMP\route_probe-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\route_probe-$PID.exe"
if ($LASTEXITCODE) { throw "route check failed" }
```

```rust
use cutile::api;
use cutile::cuda_core::Context;
use cutile::prelude::*;
use cutile_kernels::tileir::nvfp4_moe::{
    routing_group_histogram_kernel, routing_group_pairwise_kernel,
};
use std::sync::Arc;
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let ctx = Context::new(0)?;
    let stream = ctx.new_stream()?;
    let s = &stream;
    const E: usize = 192;
    const T: usize = 16;
    let mut checked = 0;
    for (n, kind, pair) in [
        (4usize, 0, true),
        (4, 0, false),
        (5, 0, false),
        (256, 0, false),
        (256, 1, false),
        (256, 2, false),
        (256, 3, false),
    ] {
        let r = 4 * n;
        let filled = E.min(r);
        let cap = filled + (r - filled) / T;
        let ids: Vec<i32> = (0..r)
            .map(|i| {
                let (t, k) = (i / 4, i % 4);
                let e = match kind {
                    0 => (t + k) % 4,
                    1 => i % E,
                    2 => {
                        if k == 0 {
                            0
                        } else {
                            1 + (3 * t + k - 1) % (E - 1)
                        }
                    }
                    _ => {
                        let j = t + k * n;
                        if j < 52 * 17 {
                            j / 17
                        } else {
                            52 + j - 52 * 17
                        }
                    }
                };
                e as i32
            })
            .collect();
        assert!(r <= 1024 && (!pair || r <= 16));
        for v in ids.chunks_exact(4) {
            for (k, &e) in v.iter().enumerate() {
                assert!((0..E as i32).contains(&e) && !v[..k].contains(&e));
            }
        }
        let mut counts = vec![0usize; E];
        for &e in &ids {
            counts[e as usize] += 1;
        }
        let mut exps = vec![];
        let mut limits = vec![];
        let mut off = vec![];
        for (e, &c) in counts.iter().enumerate() {
            off.push((exps.len() * T) as i32);
            for start in (0..c).step_by(T) {
                exps.push(e as i32);
                limits.push((c - start).min(T) as i32);
            }
        }
        let g = exps.len();
        assert!(g <= cap);
        off.push((g * T) as i32);
        let ids_dev: Arc<Tensor<i32>> = api::copy_host_vec_to_device(&Arc::new(ids.clone()))
            .reshape(&[n, 4])
            .sync_on(s)?
            .into();
        macro_rules! alloc{($($dim:expr),*)=>{{let z:Arc<Tensor<i32>>=api::full(-1i32,&[$($dim),*]).sync_on(s)?.into(); z}}}
        let rows = alloc!(cap, T);
        let experts = alloc!(cap);
        let lens = alloc!(cap);
        let map = alloc!(n, 4);
        let cnt = alloc!(E);
        let offsets = alloc!(E + 1);
        let groups = alloc!(1);
        // SAFETY: one block, four valid distinct experts per token, 16-row tiles,
        // checked route bounds, distinct output buffers sized for the worst grouping.
        if pair {
            let op = unsafe {
                routing_group_pairwise_kernel(
                    rows.clone(),
                    experts.clone(),
                    lens.clone(),
                    map.clone(),
                    groups.clone(),
                    ids_dev,
                    4,
                    r as i32,
                    16,
                    4,
                )
            }
            .grid((1, 1, 1));
            let _ = op.sync_on(s)?;
        } else {
            let op = unsafe {
                routing_group_histogram_kernel(
                    rows.clone(),
                    experts.clone(),
                    lens.clone(),
                    map.clone(),
                    cnt.clone(),
                    offsets.clone(),
                    groups.clone(),
                    ids_dev,
                    4,
                    E as i32,
                    r as i32,
                    16,
                    4,
                )
            }
            .generics(vec!["1024".into(), "256".into()])
            .grid((1, 1, 1));
            let _ = op.sync_on(s)?;
        }
        macro_rules! host {
            ($v:ident) => {
                $v.clone().to_host_vec().sync_on(s)?
            };
        }
        assert_eq!(host!(groups)[0], g as i32);
        assert_eq!(host!(experts)[..g], exps);
        assert_eq!(host!(lens)[..g], limits);
        if !pair {
            assert_eq!(
                host!(cnt),
                counts.iter().map(|&c| c as i32).collect::<Vec<_>>()
            );
            assert_eq!(host!(offsets), off);
        }
        let p = host!(map);
        let got = host!(rows);
        let mut used = vec![false; g * T];
        let mut ranks = vec![0; E];
        for (i, &e) in ids.iter().enumerate() {
            let j = p[i] as usize;
            assert!(j < g * T && !used[j] && j % T < (limits[j / T] as usize));
            used[j] = true;
            assert_eq!(exps[j / T], e);
            assert_eq!(got[j], (i / 4) as i32);
            if pair {
                assert_eq!(p[i], off[e as usize] + ranks[e as usize]);
                ranks[e as usize] += 1;
            }
        }
        assert_eq!(used.iter().filter(|&&v| v).count(), r);
        checked += r;
        println!(
            "n={n} kind={kind} pair={pair} active={} groups={g}/{cap}, valid={r}/{}",
            counts.iter().filter(|&&c| c != 0).count(),
            g * T
        );
    }
    assert_eq!(checked, 4148);
    Ok(())
}
```

</details>

**最后比较整段图。** 固定小配置、批量 64、每词元四位、每组 16 行。每次重放有 256 条路由，预留 23 组。给第 5 至 8 个专家沿用示例已有的单位系数，在临时主机程序同步扩展参考答案。每个条件分别核对直接启动、首次重放和计时后的输出，9 次最大绝对误差均显示为 0.000000。三个条件的设备内核代码相同。

| 分布 | 各活跃专家的行数 | 实际组数 | 单次重放耗时中位数 | 轮次范围 |
| --- | --- | ---: | ---: | ---: |
| A　原例 | 4 个各 64 | 16 | 1758 μs | 852 至 1996 μs |
| B　均分 | 8 个各 32 | 16 | 1737 μs | 830 至 1915 μs |
| C　移 7 行 | 7 个各 33，另 1 个 25 | 23 | 2564 μs | 1521 至 2674 μs |

B 与 C 只差每个专家的分配边界。前七个专家各多一行，都要多开一组，最后一个从 32 减到 25 仍需两组。18 轮里有 17 轮 C 更慢，逐轮 C/B 的中位数是 1.42，接近组数比 23/16，但只凭这个结果不能认定两者成正比。各条件分别分配缓冲区、录制图。路由争用、访存和时钟状态都可能改变。这里使用调试构建和合成数据，未测 B200 的 CuTe 内核或真实模型吞吐。

<details>
<summary>18 轮原始记录与复验脚本</summary>

轮换三种条件的六种顺序，每种顺序重复三次。单元格为同一流预热 20 次后，用 CUDA 事件包住 100 次重放所得的平均微秒数。第 5 轮的比值小于 1。先看同轮比值，再比较中位数可以保留这类波动信息。

| 轮次 | A | B | C | C/B |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 893.299 | 830.229 | 2040.329 | 2.458 |
| 2 | 1847.616 | 1914.987 | 2622.515 | 1.369 |
| 3 | 1751.684 | 1819.574 | 2622.613 | 1.441 |
| 4 | 1549.384 | 1715.927 | 2552.040 | 1.487 |
| 5 | 851.722 | 1535.245 | 1521.270 | 0.991 |
| 6 | 1764.192 | 1349.754 | 2674.442 | 1.981 |
| 7 | 1996.447 | 1838.500 | 2550.844 | 1.387 |
| 8 | 1918.116 | 1757.148 | 2565.891 | 1.460 |
| 9 | 1865.538 | 1469.915 | 2577.705 | 1.754 |
| 10 | 1649.221 | 1841.607 | 2561.279 | 1.391 |
| 11 | 1672.188 | 886.611 | 2308.837 | 2.604 |
| 12 | 1603.701 | 843.590 | 2226.519 | 2.639 |
| 13 | 1787.654 | 1871.059 | 2572.893 | 1.375 |
| 14 | 1897.330 | 1883.770 | 2636.022 | 1.399 |
| 15 | 1386.001 | 1695.108 | 2560.168 | 1.510 |
| 16 | 1858.336 | 1857.670 | 2580.120 | 1.389 |
| 17 | 1859.447 | 1873.229 | 2609.163 | 1.393 |
| 18 | 854.398 | 1605.728 | 1858.510 | 1.157 |

在 `cutile-rs` 下用 Python 3 运行以下脚本。它从固定快照提取示例，在临时目录替换主机侧输入、参考函数和采样循环，复用原来的设备图和事件计时函数。复验时以新测量为准。

```python
import os, subprocess as sp, tempfile
from pathlib import Path
from statistics import median

# Run inside cutile-rs. Keep the fixture and benchmark machinery at the snapshot.
rev = 'b6464743ab49bf4fc058e22fd180bc52c0556fcd'
path = 'cutile-rs/cutile-examples/examples/nvfp4_moe.rs'
src = sp.check_output(['git','show',rev+':'+path]).decode()
src = src[:src.index('fn main() ->')]
start, end = src.index('fn expert_id('),src.index('fn routing_weight(')
src = src[:start]+r'''
use std::sync::atomic::{AtomicUsize,Ordering};
static KIND: AtomicUsize=AtomicUsize::new(0);
fn expert_id(t:usize,k:usize)->usize{
    match KIND.load(Ordering::Relaxed) {
        0 => (t+k)%4,
        1 => (t+64*k)/32,
        _ => ((t+64*k)/33).min(7),
    }
}
'''+src[end:]
for old,new in [('TIMING_WARMUPS: usize = 50','TIMING_WARMUPS: usize = 20'),
                ('TIMING_REPLAYS: usize = 1000','TIMING_REPLAYS: usize = 100'),
                ('hidden * UP_FACTORS[expert]','hidden * UP_FACTORS.get(expert).copied().unwrap_or(1.0)'),
                ('activated * DOWN_FACTORS[expert]','activated * DOWN_FACTORS.get(expert).copied().unwrap_or(1.0)')]:
    assert src.count(old)==1
    src=src.replace(old,new)
src += r'''
fn main()->Result<(),Box<dyn std::error::Error>>{
    let ctx=Context::new(0)?;
    let stream=ctx.new_stream()?;
    let cfg=Config::parse(&[])?.unwrap();
    let mut resources=Vec::new();
    for k in 0..3{
        KIND.store(k,Ordering::Relaxed);
        let v=allocate_tensors(64,&cfg,&stream)?;
        assert_eq!(v.schedule.tile_n,16);
        run_pipeline(LaunchTarget::Stream(&stream),&v)?;
        check_output(&v,&stream)?;
        let graph=CudaGraph::scope(&stream,|scope|run_pipeline(LaunchTarget::Graph(scope),&v))?;
        graph.launch().sync_on(&stream)?;
        check_output(&v,&stream)?;
        let g=v.num_groups.clone().to_host_vec().sync_on(&stream)?[0];
        assert_eq!(g,[16,16,23][k]);
        println!("kind {k} groups {g}");
        resources.push((graph,v));
    }
    for r in 0..18{
        let order=[[0,1,2],[2,1,0],[1,2,0],[0,2,1],[2,0,1],[1,0,2]][r%6];
        for k in order{
            let us=time_graph(&resources[k].0,&stream)?;
            println!("event,{r},{k},{us:.6}");
        }
    }
    for (k,(_,v)) in resources.iter().enumerate(){
        KIND.store(k,Ordering::Relaxed);
        check_output(v,&stream)?;
    }
    Ok(())
}
'''
libs=['cutile','cutile-examples','cutile-kernels','cuda-core','cuda-async']
sp.run(['cargo','build','--offline','--locked','-j','1','--lib',*[s for p in libs for s in ['-p',p]]],check=True)
with tempfile.TemporaryDirectory() as folder:
    f=Path(folder)/'compare.rs'
    exe=f.with_suffix('.exe')
    f.write_text(src,'utf-8')
    names=[p.replace('-','_') for p in libs]
    flags=[s for p in names for s in ['--extern',f'{p}=target/debug/lib{p}.rlib']]
    native=Path(os.environ['CUDA_TOOLKIT_PATH'])/'lib'/'x64'
    sp.run(['rustc','--edition=2024','-Adead_code',str(f),'-L','dependency=target/debug/deps',
            *flags,'-L','native='+str(native),'-o',str(exe)],check=True)
    result=sp.check_output([str(exe)],text=True)
print(result)
a=[[None]*3 for _ in range(18)]
for line in result.splitlines():
    if line.startswith('event,'):
        _,i,k,t=line.split(',')
        a[int(i)][int(k)]=float(t)
assert all(t and t>0 for row in a for t in row)
for k,y in enumerate(zip(*a)):
    print('kind, min, median, max',k,min(y),median(y),max(y))
print('median of C/B, C>B count',median(c/b for _,b,c in a),sum(c>b for _,b,c in a))
```

</details>

[回到源码路径](../map/decisions.md#step-18) · [回到实验目录](#top)

<a id="case-19"></a>

## 19　异步复制只读前缀，写满整个目标吗

直接使用[内联降级模板](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/mir-lower/src/convert/intrinsics/cp_async.rs#L292-L316)构造 LLVM 文本。每线程有 16 字节对齐的输入、48 字节的独立共享区与 48 字节的输出。源字节均非零。共享区预置为 `0xCD`，输出预置为 `0xFF`。从共享区偏移 16 开始复制，等待组数降到零后再作块同步，最后搬出全部 48 字节。

| 形式 | 固定宽度 W | 逐线程传入 n | 逐字节对照 |
| --- | ---: | --- | ---: |
| ca | 4 | 0 至 4 | 1536 / 1536 |
| ca | 8 | 0 至 8 | 1536 / 1536 |
| ca | 16 | 0 至 16 | 1536 / 1536 |
| cg | 16 | 0 至 16 | 1536 / 1536 |

令 `n = lane % (W + 1)`，每种形式启动 32 个线程。预期 `[16, 16+n)` 与源前缀相同，`[16+n, 16+W)` 全零，两端其余部分保持 `0xCD`。四个设备内核共核验 6144 字节，覆盖每一种合法长度，包括 0 和 W。没有传入越界长度或无效源地址。

[原例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/cp_async_zfill/src/main.rs#L53-L59)先提交再等全部，此处先提交再用 `wait_group 0` 等已提交的组。每线程仅提交一组，读取自己的槽。该结果不能证明跨线程可见性或多组重叠调度，也没有在设备上测试另一条类型化 LLVM 路径。

<details>
<summary>展开 SM120 复验命令与 Rust 程序</summary>

在 `cuda-oxide` 目录把下面的 Rust 代码另存为 `zfill.rs`，或放在临时目录并将命令中的源文件路径改到该处。沿用[双模块实验](checks.md#two-modules)的工具环境，主机绑定和链接器分别构建。PowerShell 中的 `CUDA_PATH` 指向 13.0，`LIBCLANG_PATH` 指向含 `libclang.dll` 的目录。

```powershell
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;$env:PATH"
cargo build --offline --locked -j 1 -p cuda-artifact-finalizer
if ($LASTEXITCODE) { throw "Finalizer build failed" }
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "Cargo build failed" }
rustc --edition=2021 zfill.rs -L dependency=target/debug/deps --extern cuda_artifact_finalizer=target/debug/libcuda_artifact_finalizer.rlib --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\zfill-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\zfill-$PID.exe"
if ($LASTEXITCODE) { throw "Unexpected device result" }
```

```rust
use cuda_artifact_finalizer::{FinalizationOptions, Finalizer, FinalizerOutput, NamedInput};
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let f = Finalizer::discover()?;
    let opts = FinalizationOptions::new("sm_120".parse()?);
    let ctx = cuda_core::Context::new(0)?;
    let s = ctx.new_stream()?;
    let bytes: Vec<u8> = (0..512).map(|i| (i % 191 + 1) as u8).collect();
    let input = cuda_core::DeviceBuffer::from_host(&s, &bytes)?;
    for (policy, width) in [("ca", 4usize), ("ca", 8), ("ca", 16), ("cg", 16)] {
        let ir=r#"
target datalayout = "e-p:64:64:64-p3:32:32:32-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-i128:128:128-f32:32:32-f64:64:64-f128:128:128-v16:16:16-v32:32:32-v64:64:64-v128:128:128-n16:32:64-a:8:8"
target triple = "nvptx64-nvidia-cuda"
@llvm.used = appending global [1 x ptr] [ptr @ztest], section "llvm.metadata"
@arena = internal addrspace(3) global [1536 x i8] undef, align 16
declare i32 @llvm.nvvm.read.ptx.sreg.tid.x()
declare void @llvm.nvvm.barrier0()
define void @ztest(ptr %in, ptr %out) {
 %lane = call i32 @llvm.nvvm.read.ptx.sreg.tid.x()
 %n = urem i32 %lane, DIVISOR
 %offset = mul i32 %lane, 48
 %base = getelementptr i8, ptr addrspace(3) @arena, i32 %offset
 %dest = getelementptr i8, ptr addrspace(3) %base, i32 16
 %generic = addrspacecast ptr addrspace(3) %dest to ptr
 %idx = mul i32 %lane, 16
 %src = getelementptr i8, ptr %in, i32 %idx
 br label %paint
paint:
 %j = phi i32 [0, %0], [%next, %paint]
 %slot = getelementptr i8, ptr addrspace(3) %base, i32 %j
 store volatile i8 -51, ptr addrspace(3) %slot, align 1
 %next = add i32 %j, 1
 %more = icmp ult i32 %next, 48
 br i1 %more, label %paint, label %transfer
transfer:
 call void @llvm.nvvm.barrier0()
 call void asm sideeffect "{ .reg .u64 %smem64; .reg .u32 %smem32; .reg .u64 %gmem64; cvta.to.shared.u64 %smem64, $0; cvt.u32.u64 %smem32, %smem64; cvta.to.global.u64 %gmem64, $1; cp.async.POLICY.shared.global [%smem32], [%gmem64], WIDTH, $2; }", "l,l,r,~{memory}"(ptr %generic, ptr %src, i32 %n)
 call void asm sideeffect "cp.async.commit_group;", "~{memory}"()
 call void asm sideeffect "cp.async.wait_group $0;", "n,~{memory}"(i32 0)
 call void @llvm.nvvm.barrier0()
 %dst = getelementptr i8, ptr %out, i32 %offset
 br label %read
read:
 %k = phi i32 [0, %transfer], [%inc, %read]
 %p = getelementptr i8, ptr addrspace(3) %base, i32 %k
 %v = load volatile i8, ptr addrspace(3) %p, align 1
 %q = getelementptr i8, ptr %dst, i32 %k
 store i8 %v, ptr %q, align 1
 %inc = add i32 %k, 1
 %again = icmp ult i32 %inc, 48
 br i1 %again, label %read, label %done
done:
 ret void
}
!nvvmir.version = !{!0}
!0 = !{i32 2, i32 0, i32 3, i32 2}
!nvvm.annotations = !{!1}
!1 = !{ptr @ztest, !"kernel", i32 1}
"#.replace("POLICY",policy).replace("WIDTH",&width.to_string()).replace("DIVISOR",&(width+1).to_string());
        let a = f
            .compiler()
            .compile_nvvm_ir_to_ltoir("ztest.ll", ir.as_bytes(), &opts)?;
        let inputs = [NamedInput::new("ztest.ltoir", &a)];
        let image = f.link_ltoir(&inputs, &opts, FinalizerOutput::Cubin, &["ztest"])?;
        let module = ctx.load_module_from_image(&image)?;
        let fun = module.load_function("ztest")?;
        let output = cuda_core::DeviceBuffer::from_host(&s, &[0xffu8; 1536])?;
        let mut src = input.cu_deviceptr();
        let mut dst = output.cu_deviceptr();
        assert_eq!(src % 16, 0);
        let mut args = [
            std::ptr::from_mut(&mut src).cast(),
            std::ptr::from_mut(&mut dst).cast(),
        ];
        // SAFETY: 32 lanes have 16 aligned input bytes and 48 distinct shared/output bytes each.
        unsafe {
            cuda_core::launch_kernel_on_stream(&fun, (1, 1, 1), (32, 1, 1), 0, &s, &mut args)?;
        }
        s.synchronize()?;
        let got = output.to_host_vec(&s)?;
        for lane in 0..32 {
            let n = lane % (width + 1);
            let mut want = [0xcdu8; 48];
            want[16..16 + width].fill(0);
            want[16..16 + n].copy_from_slice(&bytes[lane * 16..lane * 16 + n]);
            assert_eq!(
                got[lane * 48..(lane + 1) * 48],
                want,
                "{policy} {width} {lane} {n}"
            );
        }
        println!("{policy} width={width} OK (32 lanes, n=0..={width}, 1536 bytes)");
    }
    Ok(())
}
```

</details>

[回到源码路径](../map/decisions.md#step-19) · [回到实验目录](#top)

<a id="case-20"></a>

## 20　从行地址核对到每个寄存器

给 64×64 的每个元素写入唯一编号 `row × 64 + column + 1`，用 b16 搬运原始位。按[导出验证的布局](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/tests/cooperative.rs#L1080-L1105)处理相对字节偏移 `x`，物理偏移是 `x ^ ((x & 0x380) >> 3)`。再做一份逻辑转置的输入。16 个线程块分别处理一个 16×16 窗口，每块恰好一个完整 warp。

以左上窗口的线程 0 为例，下表是设备写回的十六进制 32 位字。低十六位是每对中的第一项。

| 读法 | 字 0 | 字 1 | 字 2 | 字 3 |
| --- | --- | --- | --- | --- |
| 原始 A 布局读取，未重排 | 00020001 | 02020201 | 000a0009 | 020a0209 |
| 同一次读取，交换中间两项 | 00020001 | 000a0009 | 02020201 | 020a0209 |
| K 主序，换子矩阵供址顺序 | 00020001 | 000a0009 | 02020201 | 020a0209 |
| 逻辑转置的输入，交换窗口坐标并用 trans | 00020001 | 000a0009 | 02020201 | 020a0209 |

**独立期望怎么算。** 在每个窗口里，结果字 `j` 的行是 `8 × (j / 2) + lane / 4`，起始列是 `8 × (j % 2) + 2 × (lane % 4)`，整数除法向下取整。连续两列合成一字。与[八线程一组的供址公式](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-oxide-mlir-export/src/cute/mma/ldmatrix.rs#L204-L225)对比，接收字的位置由四线程一组决定。不能把发出行地址和接收数据混成一个编号。

三条正确路线各自对照独立期望，均通过 2048 个字。直接 K 主序结果还覆盖 4096 个逻辑元素各一次。保留原始 A 顺序与目标对照则有 1024 个字不匹配。真实内核的 K 与 V 数据可以完全不同。这里只为检验寄存器排列，才生成逻辑转置副本。

<details>
<summary>展开直接加载 PTX 的 SM120 实验</summary>

在 `cuda-oxide` 下使用 CUDA 13.0 主机环境和工作区工具链。将 Rust 代码另存为临时目录的 `matrix_words.rs`。程序用驱动从 PTX 创建模块，**没有经过 CUTLASS 编译**。CuTe 前端与导出地址的测试另见[第 20 题](../map/decisions.md#step-20)。

```powershell
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "cargo build failed" }
rustc --edition=2021 "$env:TEMP\matrix_words.rs" -L dependency=target/debug/deps --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$env:TEMP\matrix_words-$PID.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
& "$env:TEMP\matrix_words-$PID.exe"
if ($LASTEXITCODE) { throw "register comparison failed" }
```

```rust
use cuda_core::{launch_kernel_on_stream, Context, DeviceBuffer};
fn code(r: usize, c: usize) -> u16 {
    (64 * r + c + 1) as u16
}
fn addr(r: usize, c: usize) -> usize {
    let x = 2 * (r * 64 + c);
    x ^ ((x & 0x380) >> 3)
}
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let ptx = r#"
.version 8.8
.target sm_120
.address_size 64
.visible .entry gather(.param .u64 src,.param .u64 offsets,.param .u64 dst){
 .reg .b32 %r<32>;
 .reg .b64 %d<12>;
 .reg .pred %p;
 .shared .align 16 .b8 buf[16384];
 ld.param.u64 %d0,[src];
 ld.param.u64 %d1,[offsets];
 ld.param.u64 %d2,[dst];
 mov.u32 %r0,%tid.x;
 mov.u32 %r1,%ctaid.x;
 mov.u32 %r2,buf;
 mul.lo.u32 %r3,%r0,4;
FILL:
 cvt.u64.u32 %d3,%r3;
 add.u64 %d4,%d0,%d3;
 add.u32 %r4,%r2,%r3;
 ld.global.u32 %r5,[%d4];
 st.shared.u32 [%r4],%r5;
 add.u32 %r3,%r3,128;
 setp.lt.u32 %p,%r3,16384;
 @%p bra FILL;
 bar.sync 0;
 mad.lo.u32 %r6,%r1,32,%r0;
 mul.wide.u32 %d5,%r6,12;
 add.u64 %d6,%d1,%d5;
 ld.global.u32 %r7,[%d6];
 ld.global.u32 %r8,[%d6+4];
 ld.global.u32 %r9,[%d6+8];
 add.u32 %r7,%r2,%r7;
 add.u32 %r8,%r2,%r8;
 add.u32 %r9,%r2,%r9;
 ldmatrix.sync.aligned.m8n8.x4.shared.b16 {%r10,%r11,%r12,%r13},[%r7];
 ldmatrix.sync.aligned.m8n8.x4.shared.b16 {%r14,%r15,%r16,%r17},[%r8];
 ldmatrix.sync.aligned.m8n8.x4.trans.shared.b16 {%r18,%r19,%r20,%r21},[%r9];
 mul.wide.u32 %d7,%r6,48;
 add.u64 %d8,%d2,%d7;
 st.global.v4.u32 [%d8],{%r10,%r11,%r12,%r13};
 st.global.v4.u32 [%d8+16],{%r14,%r15,%r16,%r17};
 st.global.v4.u32 [%d8+32],{%r18,%r19,%r20,%r21};
 ret;
}"#;
    let mut words = vec![0u16; 8192];
    let mut offsets = vec![];
    for r in 0..64 {
        for c in 0..64 {
            words[addr(r, c) / 2] = code(r, c);
            words[4096 + addr(c, r) / 2] = code(r, c);
        }
    }
    for w in 0..16 {
        let (r, c) = (16 * (w / 4), 16 * (w % 4));
        for l in 0..32 {
            let a = addr(r + l % 16, c + l / 16 * 8);
            let b = addr(r + l % 8 + l / 16 * 8, c + l / 8 % 2 * 8);
            let t = 8192 + addr(c + l % 16, r + l / 16 * 8);
            for x in [a, b, t] {
                assert!(x % 16 == 0 && x + 16 <= 16384);
                offsets.push(x as u32);
            }
        }
    }
    let ctx = Context::new(0)?;
    let s = ctx.new_stream()?;
    let module = ctx.load_module_from_ptx_src(ptx)?;
    let fun = module.load_function("gather")?;
    let src = DeviceBuffer::from_host(&s, &words)?;
    let off = DeviceBuffer::from_host(&s, &offsets)?;
    let dst = DeviceBuffer::from_host(&s, &[u32::MAX; 16 * 32 * 12])?;
    let mut a = src.cu_deviceptr();
    let mut b = off.cu_deviceptr();
    let mut c = dst.cu_deviceptr();
    let mut args = [
        std::ptr::from_mut(&mut a).cast(),
        std::ptr::from_mut(&mut b).cast(),
        std::ptr::from_mut(&mut c).cast(),
    ];
    // SAFETY: One full warp per window, distinct output slices, all addresses checked.
    unsafe {
        launch_kernel_on_stream(&fun, (16, 1, 1), (32, 1, 1), 0, &s, &mut args)?;
    }
    s.synchronize()?;
    let result = dst.to_host_vec(&s)?;
    let mut wrong = 0;
    let mut covered = vec![0u16; 4096];
    for w in 0..16 {
        for l in 0..32 {
            let start = (w * 32 + l) * 12;
            let z = &result[start..start + 12];
            for j in 0..4 {
                let r = 16 * (w / 4) + j / 2 * 8 + l / 4;
                let c = 16 * (w % 4) + j % 2 * 8 + l % 4 * 2;
                let expected = code(r, c) as u32 | ((code(r, c + 1) as u32) << 16);
                assert_eq!(z[[0, 2, 1, 3][j]], expected);
                assert_eq!(z[4 + j], expected);
                assert_eq!(z[8 + j], expected);
                if z[j] != expected {
                    wrong += 1;
                }
                for v in [z[j + 4] & 65535, z[j + 4] >> 16] {
                    covered[v as usize - 1] += 1;
                }
            }
            if w == 0 && l == 0 {
                println!("first lane {z:08x?}");
            }
        }
    }
    assert!(covered.iter().all(|&x| x == 1));
    assert_eq!(wrong, 1024);
    println!("3 x 2048 registers OK; skipped permutation mismatches: {wrong}");
    Ok(())
}
```

</details>

[回到源码路径](../map/decisions.md#step-20) · [回到实验目录](#top)

<a id="case-21"></a>

## 21　哪些错误要等到第二个键块才看得见

**先做手算。** 每块 64 行，行列从零计。因果查询第 64 行先访问键块 1，只能保留下标 64。再访问键块 0 时，全部 64 项都有效。如果第二轮重复使用对角块的局部三角掩码，就只剩下标 0 和 64。所有读写地址都可以合法，注意力却只在两个键之间分配权重。

| 时机 | 发出的复制 | 同时可做的工作 | 下一个同步点要确认什么 |
| --- | --- | --- | --- |
| 开始 | Q 与最晚可见的 K | 准备累积器 | Q、K 都已写好 |
| 本轮前半 | 当前 V | 用 Q 和当前 K 算分数 | V 可读，全部线程读完旧 K |
| 本轮后半 | 若有更早的块，预取它的 K | 掩码、重标度、概率乘 V | 下一轮可读新 K，也可覆盖旧 V |
| 最后一轮结束 | 不再预取 | 把输出片段写入 Q 的存储区 | 全块会合后按另一套线程布局写回 |

**证据范围。** [原例循环](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/kernel.rs#L298-L328)来自固定快照。仓库的官方 CUTLASS 编译器安装项只提供[两种 Linux 平台](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/cutlass_toolchain.rs#L89-L102)。在这台 Windows 机器上运行的是原例的 Rust 主机测试和下面的**独立 GPU 对照**。对照用 NVRTC 13.0 将随附的 CUDA C++ 编译成 PTX，Rust 使用 cuda-core 发射，直接复用仓库的 [FP64 参考与逐项检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs#L124-L212)。没有运行原版 CuTe 的 CUTLASS 编译产物或 CuTeDSL 对比基准。

独立内核每块 128 线程，使用三块 8192 字节的共享存储，沿用 16 字节异步复制、共享重排、两种矩阵加载、FP16 乘法输入与 FP32 累加。主机切换同一设备函数的等待位置。提前版在提交 V 和下一块 K 后立即等待，延后版把等待移到使用它们之前。两版都保留块屏障。独立实现以静态共享数组代替原例的动态共享分配，形状和因果开关均为运行时参数，指令调度也可能不同。

#### 输出检查

每组以 NaN 初始化输出和末尾 32 个保护字，按延后、提前、延后、提前执行四遍。每遍都检查尾部、每个 FP16 结果和整份输出的逐位重复性。十组一共 987392 个输出位置，四遍共 3949568 次数值对照。下表记录每组第一遍的最大绝对误差与最大容限比。上限按 `0.0002 + 0.002 × |参考值|` 逐项计算，容限比不超过 1 才能通过。

| Sq × Sk | 头数 | 掩码 | Q、K 放大倍数 | 最大绝对误差 | 最大容限比 |
| --- | ---: | --- | --- | ---: | ---: |
| 1 × 128 | 2 | 无 | 1，Q 全零 | 0 | 0 |
| 1 × 192 | 2 | 无 | 4 | 0.000011152 | 0.0472 |
| 64 × 64 | 1 | 因果 | 1 | 0.000082578 | 0.1623 |
| 128 × 128 | 2 | 因果 | 4 | 0.000076159 | 0.1694 |
| 192 × 192 | 2 | 因果 | 16 | 0.000084721 | 0.1674 |
| 64 × 192 | 2 | 无 | 4 | 0.000022858 | 0.0853 |
| 128 × 128 | 2 | 无 | 1 | 0.000017739 | 0.0668 |
| 256 × 256 | 8 | 无 | 1 | 0.000011829 | 0.0511 |
| 512 × 512 | 8 | 无 | 1 | 0.000010442 | 0.0445 |
| 1024 × 1024 | 8 | 无 | 1 | 0.000008959 | 0.0387 |

**故意改错一次。** 在独立实验的临时副本只改一处，再从头运行。两种写法都通过了前三组，随后在 128 × 128 的下标 8192 首次失败。按 BSHD 换算，正好是查询第 64 行、头 0、通道 0。该位置参考值约为 0.02914324，允许误差约为 0.00025829。

| 独立变体 | 实际值 | 绝对误差 |
| --- | ---: | ---: |
| 从掩码条件中去掉 `b==first`，所有块都套三角掩码 | −0.02279663 | 0.05193987 |
| 只把历史输出乘数 `factor` 换成 1，分母仍重标度 | 0.02812195 | 0.00102129 |

#### 等待放在哪里

在 RTX 5070 Laptop GPU 上测非因果、8 头、单头宽 64。每轮交替发射次序，每个条件用同流事件包住 16 次发射，平均到一次。每次运行预热 20 次，再取 40 对。重复三次，共 120 对，所有输出误差在三次运行中一致。下表先算每一对提前版耗时除以延后版耗时，再取中位数。比值大于 1 表示延后等待较快。

| 序列长度 | 三次运行各自的比值中位数 | 合并 120 对的中位数 | 延后版更快 | 按延后先跑、提前先跑拆开看 |
| ---: | --- | ---: | ---: | --- |
| 256 | 1.062、0.586、0.783 | 0.979 | 59 / 120 | 1.045、0.895 |
| 512 | 1.105、1.117、1.108 | 1.107 | 84 / 120 | 1.108、1.106 |
| 1024 | 1.112、1.124、1.439 | 1.148 | 90 / 120 | 1.256、1.124 |

长度 256 时换顺序就能改变中位数方向，暂时无法判断哪个等待位置更好。512 和 1024 的六次分开测量都偏向延后等待。这个观察符合复制可与运算交错的设计，但没有采集硬件指令时间线。事件区间包含可能的调度空隙，不能据此给出原例的加速比或实际重叠百分比。

<details>
<summary>复验独立内核和两种等待位置</summary>

在 `cuda-oxide` 工作区启动新的 PowerShell 7 进程，CUDA Toolkit 13.0 需包含 NVRTC，沿用仓库的 Rust 工具链与 libclang。把下方两段代码分别另存为临时目录里的 `attend.cu` 和 `attend.rs`。命令将原样提取仓库的主机参考函数。程序逐行打印 `pair`、长度、轮次、延后和提前的单次平均微秒数。

```powershell
$d = Join-Path $env:TEMP ("attend-check-" + [guid]::NewGuid().ToString("N"))
New-Item -Path $d -ItemType Directory | Out-Null
Copy-Item -LiteralPath "$env:TEMP\attend.rs","$env:TEMP\attend.cu" -Destination $d
python -c "import sys,subprocess,pathlib; pathlib.Path(sys.argv[1]).write_bytes(subprocess.check_output(['git','show','b6464743:cuda-oxide/cute-rs-preview/examples/fmha_prefill_sm120a_cute/src/fixture.rs']))" "$d\fixture.rs"
if ($LASTEXITCODE) { throw "fixture missing" }
$env:RUSTC_BOOTSTRAP = "1"
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$env:CUDA_PATH\bin\x64;$env:CUDA_PATH\nvvm\bin\x64;" + $env:PATH
cargo build --offline --locked -j 1 --manifest-path ../cuda-core/Cargo.toml --target-dir ./target -p cuda-core
if ($LASTEXITCODE) { throw "cargo build failed" }
rustc --edition=2024 -O "$d\attend.rs" -L dependency=target/debug/deps --extern cuda_core=target/debug/libcuda_core.rlib -L "native=$env:CUDA_PATH\lib\x64" -o "$d\attend.exe"
if ($LASTEXITCODE) { throw "rustc failed" }
foreach ($i in 1..3) {
  & "$d\attend.exe" | Tee-Object -FilePath "$d\pass$i.log"
  if ($LASTEXITCODE) { throw "output comparison failed" }
}
```

用 `python report.py "$d"` 汇总三次运行。末两项分别按轮次奇偶分组。

```python
from pathlib import Path
import sys
from statistics import median
for n in [256,512,1024]:
    rows=[]
    for f in sorted(Path(sys.argv[1]).glob("pass*.log")):
        for s in f.read_text("utf-8-sig").splitlines():
            if s.startswith(f"pair,{n},"):
                a,b=map(float,s.split(",")[3:])
                rows.append(b/a)
    assert len(rows)==120
    print(n,median(rows),sum(x>1 for x in rows),median(rows[::2]),median(rows[1::2]))
```

```rust
#![feature(f16)]
#[allow(dead_code)]
mod fixture;
use cuda_core::{Context, DeviceBuffer, launch_kernel_on_stream};
use fixture::{Shape, make_inputs, reference, verify};
use std::{
    ffi::{CString, c_char, c_void},
    ptr,
};
type Prog = *mut c_void;
#[link(name = "nvrtc")]
unsafe extern "C" {
    fn nvrtcCreateProgram(
        p: *mut Prog,
        src: *const c_char,
        name: *const c_char,
        n: i32,
        headers: *const *const c_char,
        names: *const *const c_char,
    ) -> i32;
    fn nvrtcCompileProgram(p: Prog, n: i32, options: *const *const c_char) -> i32;
    fn nvrtcGetProgramLogSize(p: Prog, n: *mut usize) -> i32;
    fn nvrtcGetProgramLog(p: Prog, buf: *mut c_char) -> i32;
    fn nvrtcGetPTXSize(p: Prog, n: *mut usize) -> i32;
    fn nvrtcGetPTX(p: Prog, buf: *mut c_char) -> i32;
    fn nvrtcDestroyProgram(p: *mut Prog) -> i32;
}
fn compile() -> String {
    let mut p = ptr::null_mut();
    let src = CString::new(include_str!("attend.cu")).unwrap();
    let options = [
        c"--gpu-architecture=compute_120".as_ptr(),
        c"--std=c++17".as_ptr(),
    ];
    // SAFETY: program and C strings outlive the calls. All buffers use NVRTC's reported sizes.
    unsafe {
        assert_eq!(
            nvrtcCreateProgram(
                &mut p,
                src.as_ptr(),
                c"attend.cu".as_ptr(),
                0,
                ptr::null(),
                ptr::null()
            ),
            0
        );
        let result = nvrtcCompileProgram(p, 2, options.as_ptr());
        let mut n = 0;
        assert_eq!(nvrtcGetProgramLogSize(p, &mut n), 0);
        let mut b = vec![0u8; n];
        assert_eq!(nvrtcGetProgramLog(p, b.as_mut_ptr().cast()), 0);
        if n > 1 {
            println!("{}", String::from_utf8_lossy(&b[..n - 1]));
        }
        assert_eq!(result, 0);
        assert_eq!(nvrtcGetPTXSize(p, &mut n), 0);
        let mut b = vec![0u8; n];
        assert_eq!(nvrtcGetPTX(p, b.as_mut_ptr().cast()), 0);
        assert_eq!(nvrtcDestroyProgram(&mut p), 0);
        assert_eq!(b.pop(), Some(0));
        String::from_utf8(b).unwrap()
    }
}
fn median(mut y: Vec<f32>) -> f32 {
    y.sort_by(f32::total_cmp);
    let n = y.len();
    (y[n / 2 - 1] + y[n / 2]) * 0.5
}
fn main() -> Result<(), Box<dyn std::error::Error>> {
    let ptx = compile();
    for s in [
        "cp.async.ca",
        "ldmatrix.sync",
        "mma.sync",
        "bar.sync 1",
        "cp.async.wait_group",
    ] {
        println!("{s} PTX matches: {}", ptx.matches(s).count());
    }
    let ctx = Context::new(0)?;
    let stream = ctx.new_stream()?;
    let module = ctx.load_module_from_ptx_src(&ptx)?;
    let fun = module.load_function("attend")?;
    println!(
        "registers {} local {}",
        fun.num_registers()?,
        fun.local_size_bytes()?
    );
    let mut total = 0usize;
    for (seq_q, seq_k, heads, causal, boost, z) in [
        (1, 128, 2, false, 1, true),
        (1, 192, 2, false, 4, false),
        (64, 64, 1, true, 1, false),
        (128, 128, 2, true, 4, false),
        (192, 192, 2, true, 16, false),
        (64, 192, 2, false, 4, false),
        (128, 128, 2, false, 1, false),
        (256, 256, 8, false, 1, false),
        (512, 512, 8, false, 1, false),
        (1024, 1024, 8, false, 1, false),
    ] {
        let shape = Shape {
            seq_q,
            seq_k,
            heads,
            causal,
        };
        shape.validate()?;
        let (q, k, v) = make_inputs(shape, boost, z);
        let expected = reference(shape, &q, &k, &v);
        let bits = |x: &[f16]| x.iter().map(|v| v.to_bits()).collect::<Vec<u16>>();
        let aq = DeviceBuffer::from_host(&stream, &bits(&q))?;
        let ak = DeviceBuffer::from_host(&stream, &bits(&k))?;
        let av = DeviceBuffer::from_host(&stream, &bits(&v))?;
        let poison = vec![f16::NAN.to_bits(); q.len() + 32];
        let mut ao = DeviceBuffer::from_host(&stream, &poison)?;
        let mut qd = aq.cu_deviceptr();
        let mut kd = ak.cu_deviceptr();
        let mut vd = av.cu_deviceptr();
        let mut od = ao.cu_deviceptr();
        for p in [qd, kd, vd, od] {
            assert_eq!(p % 16, 0);
        }
        let (mut sq, mut sk, mut h, mut mask) =
            (seq_q as u32, seq_k as u32, heads as u32, causal as u32);
        let grid = (seq_q.div_ceil(64) * heads) as u32;
        let mut run = |mut early: u32| {
            let mut args = [
                ptr::from_mut(&mut qd).cast(),
                ptr::from_mut(&mut kd).cast(),
                ptr::from_mut(&mut vd).cast(),
                ptr::from_mut(&mut od).cast(),
                ptr::from_mut(&mut sq).cast(),
                ptr::from_mut(&mut sk).cast(),
                ptr::from_mut(&mut h).cast(),
                ptr::from_mut(&mut mask).cast(),
                ptr::from_mut(&mut early).cast(),
            ];
            // SAFETY: validated contiguous FP16 tensors, one 128-thread CTA per head/query tile.
            // The stream is synchronized before any buffer is released.
            unsafe {
                launch_kernel_on_stream(&fun, (grid, 1, 1), (128, 1, 1), 0, &stream, &mut args)
            }
        };
        let mut first = Vec::<u16>::new();
        for early in [0, 1, 0, 1] {
            ao.copy_from_host(&stream, &poison)?;
            run(early)?;
            stream.synchronize()?;
            let got = ao.to_host_vec(&stream)?;
            assert_eq!(got[q.len()..], poison[q.len()..]);
            let actual: Vec<f16> = got[..q.len()].iter().map(|&w| f16::from_bits(w)).collect();
            let stats = verify(&actual, &expected)?;
            total += stats.elements;
            if first.is_empty() {
                println!(
                    "q={seq_q} k={seq_k} h={heads} c={causal} scale={boost} zero={z} n={} err={:.9} ratio={:.6}",
                    stats.elements, stats.max_abs_error, stats.max_tolerance_ratio
                );
                first = got;
            } else {
                assert!(got == first);
            }
        }
        if seq_q >= 256 {
            for i in 0..20 {
                run(i & 1)?;
            }
            stream.synchronize()?;
            let start = ctx.new_event_with_flags(Some(0))?;
            let end = ctx.new_event_with_flags(Some(0))?;
            let mut obs = vec![[0f32; 2]; 40];
            for (j, row) in obs.iter_mut().enumerate() {
                for i in [j % 2, 1 - j % 2] {
                    start.record(&stream)?;
                    for _ in 0..16 {
                        run(i as u32)?;
                    }
                    end.record(&stream)?;
                    end.synchronize()?;
                    row[i] = start.elapsed_ms(&end)? * 1000.0 / 16.0;
                    assert!(row[i] > 0.0 && row[i].is_finite());
                }
                println!("pair,{seq_q},{j},{:.4},{:.4}", row[0], row[1]);
            }
            assert!(ao.to_host_vec(&stream)? == first);
            println!(
                "medians {:.4} {:.4} early/late {:.5} early slower {}",
                median(obs.iter().map(|x| x[0]).collect()),
                median(obs.iter().map(|x| x[1]).collect()),
                median(obs.iter().map(|x| x[1] / x[0]).collect()),
                obs.iter().filter(|x| x[1] > x[0]).count()
            );
        }
    }
    println!("checked {total} output elements");
    Ok(())
}
```

```cpp
using U=unsigned;
using H=unsigned short;
struct F{float x[4];};
struct R{U x[4];};
#define D __device__ __forceinline__
D U at(U r,U c){U i=r*64+c;return i^((i>>3)&56);}
D U pack(float x,float y){
 U v;asm("cvt.rn.f16x2.f32 %0,%1,%2;":"=r"(v):"f"(y),"f"(x));return v;
}
D float exp2ftz(float x){float f;asm("ex2.approx.ftz.f32 %0,%1;":"=f"(f):"f"(x));return f;}
D float reciprocal(float x){float f;asm("rcp.approx.ftz.f32 %0,%1;":"=f"(f):"f"(x));return f;}
D void commit(){asm volatile("cp.async.commit_group;":::"memory");}
D void waitcopy(){asm volatile("cp.async.wait_group 0;":::"memory");}
D void syncblock(){asm volatile("bar.sync 1,128;":::"memory");}
D void stage(U base,const H* src,U block,U stride,U len,U tid){
 #pragma unroll
 for(U group=0;group<4;group++){
   U r=group*16+tid/8,c=(tid%8)*8,y=block*64+r;
   const H *p=(y<len)?src+y*stride+c:src;
   U n=y<len?16:0;
   asm volatile("cp.async.ca.shared.global [%0],[%1],16,%2;"::"r"(base+2*at(r,c)),"l"(p),"r"(n):"memory");
 }
}
template<int role>
D R load4(U base,U row,U col,U l){
 U r=row*16+(role==1?l%8+l/16*8:l%16);
 U c=col*16+(role==1?(l/8%2)*8:l/16*8);
 U addr=base+2*at(r,c);R v;
 #define REGS "=r"(v.x[0]),"=r"(v.x[1]),"=r"(v.x[2]),"=r"(v.x[3])
 if(role==2)asm volatile("ldmatrix.sync.aligned.m8n8.x4.trans.shared.b16 {%0,%1,%2,%3},[%4];":REGS:"r"(addr):"memory");
 else asm volatile("ldmatrix.sync.aligned.m8n8.x4.shared.b16 {%0,%1,%2,%3},[%4];":REGS:"r"(addr):"memory");
 return v;
}
D void mma(F &z,R a,U b0,U b1){
 asm volatile("mma.sync.aligned.m16n8k16.row.col.f32.f16.f16.f32 {%0,%1,%2,%3},{%4,%5,%6,%7},{%8,%9},{%0,%1,%2,%3};"
  :"+f"(z.x[0]),"+f"(z.x[1]),"+f"(z.x[2]),"+f"(z.x[3])
  :"r"(a.x[0]),"r"(a.x[1]),"r"(a.x[2]),"r"(a.x[3]),"r"(b0),"r"(b1));
}
D float quadmax(float m){
 m=fmaxf(m,__shfl_xor_sync(0xffffffff,m,2));
 return fmaxf(m,__shfl_xor_sync(0xffffffff,m,1));
}
D float quadsum(float m){
 m+=__shfl_xor_sync(0xffffffff,m,2);
 return m+__shfl_xor_sync(0xffffffff,m,1);
}
extern "C" __global__ __launch_bounds__(128)
void attend(const H*Q,const H*K,const H*V,H*O,U sq,U sk,U heads,U causal,U early){
 __shared__ __align__(1024) H mem[3*4096];
 U q=__cvta_generic_to_shared(mem), k=q+8192, v=k+8192;
 U tid=threadIdx.x,l=tid%32,w=tid/32,nq=(sq+63)/64;
 U qb=blockIdx.x%nq,head=blockIdx.x/nq,stride=64*heads;
 U first=causal?qb:sk/64-1;
 stage(q,Q+64*head,qb,stride,sq,tid);
 stage(k,K+64*head,first,stride,sk,tid);
 commit();
 F out[8]={};float hi[2]={}, sum[2]={};
 const float neg=-__int_as_float(0x7f800000);
 const float scale=0.18033688011112042f;
 for(int b=(int)first;b>=0;b--){
   if(!early||b==first)waitcopy();
   syncblock();
   stage(v,V+64*head,b,stride,sk,tid);commit();
   if(early)waitcopy();
   F score[8]={};
   #pragma unroll
   for(U d=0;d<4;d++){
     R a=load4<0>(q,w,d,l);
     #pragma unroll
     for(U n=0;n<4;n++){
       R key=load4<1>(k,n,d,l);
       mma(score[n*2],a,key.x[0],key.x[1]);
       mma(score[n*2+1],a,key.x[2],key.x[3]);
     }
   }
   if(!early)waitcopy();
   syncblock();
   if(b){stage(k,K+64*head,b-1,stride,sk,tid);commit();if(early)waitcopy();}
   #pragma unroll
   for(U r=0;r<2;r++){
     U row=16*w+l/4+r*8;
     float m=neg;
     #pragma unroll
     for(U n=0;n<8;n++){
       #pragma unroll
       for(U t=0;t<2;t++){
         float &x=score[n].x[2*r+t];
         if(causal&&b==first&&n*8+(l%4)*2+t>row)x=neg;
         m=fmaxf(x,m);
       }
     }
     m=quadmax(m);
     if(b!=first)m=fmaxf(m,hi[r]);
     float factor=b==first?0.f:exp2ftz(hi[r]*scale-m*scale);
     float cur=0;
     #pragma unroll
     for(U n=0;n<8;n++){
       #pragma unroll
       for(U t=0;t<2;t++){
         float &x=score[n].x[2*r+t];
         x=exp2ftz(x*scale-m*scale);
         cur+=x;out[n].x[2*r+t]*=factor;
       }
     }
     sum[r]=cur+sum[r]*factor;hi[r]=m;
   }
   #pragma unroll
   for(U d=0;d<4;d++){
     F x=score[d*2], y=score[d*2+1];
     R a={{pack(x.x[0],x.x[1]),pack(x.x[2],x.x[3]),pack(y.x[0],y.x[1]),pack(y.x[2],y.x[3])}};
     #pragma unroll
     for(U n=0;n<4;n++){
       R val=load4<2>(v,d,n,l);
       mma(out[n*2],a,val.x[0],val.x[1]);
       mma(out[n*2+1],a,val.x[2],val.x[3]);
     }
   }
 }
 #pragma unroll
 for(U r=0;r<2;r++){
    float f=reciprocal(quadsum(sum[r]));
    #pragma unroll
    for(U n=0;n<8;n++){
      U i=at(w*16+l/4+r*8,n*8+l%4*2);
      U p=pack(out[n].x[r*2]*f,out[n].x[r*2+1]*f);
      asm volatile("st.shared.u32 [%0],%1;"::"r"(q+2*i),"r"(p):"memory");
    }
 }
 asm volatile("bar.sync 1,128;":::"memory");
 #pragma unroll
 for(U g=0;g<4;g++){
   U r=g*16+tid/8,c=tid%8*8,y=qb*64+r;
   if(y<sq){
     uint4 val;
     asm volatile("ld.shared.v4.u32 {%0,%1,%2,%3},[%4];"
       :"=r"(val.x),"=r"(val.y),"=r"(val.z),"=r"(val.w):"r"(q+2*at(r,c)):"memory");
     reinterpret_cast<uint4*>(O+y*stride+head*64+c)[0]=val;
   }
 }
}
```

</details>

<details>
<summary>原仓库主机测试范围和 Windows 复验条件</summary>

- 原例的 14 项 Rust 测试与 1 项工具包平台测试计入[本批记录](checks.md#decisions)。解释器优先级测试临时调用 `python3`。本机这个名字起初指向 Windows 商店占位程序，返回 9009。在临时目录把现有 Python 3.11 的 `python.exe` 复制为 `python3.exe`，仅在测试进程把目录放到 PATH 前面并设置对应的 PYTHONHOME，复跑通过。
- 在示例的 `reference` 目录中，使用已有的 CPU Torch 环境运行参考脚本测试。Windows 首次清理临时目录时 SQLite 文件尚被占用，复跑时在删除前触发 Python 垃圾回收。29 项均通过，包括 Torch 和标量参考对照。
- 在示例目录中，默认比较脚本的环境预检因缺少完整 CuTeDSL 依赖而失败。仅针对已模拟子进程的主机单测，另用 `unittest.mock` 隔离该环境预检，12 项通过。它们只证明比较报告的处理逻辑。这两组 Python 结果均不并入 Rust 计数。

```powershell
# In the example's reference directory
python -B -c "import unittest,sys,gc; sys.addaudithook(lambda event,args: gc.collect() if event=='shutil.rmtree' else None); unittest.main(module=None,argv=['host','-v','test_fixture','test_compare'])"
# In the example directory
python -B -c "import unittest,test_default_compare as t; from unittest.mock import patch; m=patch.object(t.comparison,'require_reference_environment',return_value=None); m.start(); unittest.main(module=t, verbosity=1)"
```

</details>

[回到源码路径](../map/decisions.md#step-21) · [回到实验目录](#top)
