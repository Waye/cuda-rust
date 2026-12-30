<a id="top"></a>

# 跨层判断的独立实验

[决策实验](../map/decisions.md) · [笔记目录](README.md) · [逐批测试](checks.md#decisions)

设备实验使用 Windows、RTX 5070 Laptop GPU 和 CUDA Toolkit 13.0。每次只改变表中列出的条件。手写输入单独验证一段行为，源码路径的其余部分查每题的测试记录。

[01 线程块形状](#case-01) · [02 调优复测](#case-02) · [03 张量与指针](#case-03) · [04 字段与填充](#case-04)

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
