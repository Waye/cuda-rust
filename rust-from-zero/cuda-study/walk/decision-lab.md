<a id="top"></a>

# 跨层判断的独立实验

[决策实验](../map/decisions.md) · [笔记目录](README.md) · [逐批测试](checks.md#decisions)

设备实验使用 Windows、RTX 5070 Laptop GPU 和 CUDA Toolkit 13.0。每次只改变表中列出的条件。手写输入单独验证一段行为，源码路径的其余部分查每题的测试记录。

[01 线程块形状](#case-01) · [02 调优复测](#case-02)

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
