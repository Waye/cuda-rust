<a id="top"></a>

# 跨层判断的独立实验

[决策实验](../map/decisions.md) · [笔记目录](README.md) · [逐批测试](checks.md#decisions)

设备实验使用 Windows、RTX 5070 Laptop GPU 和 CUDA Toolkit 13.0。每次只改变表中列出的条件。手写输入单独验证一段行为，源码路径的其余部分查每题的测试记录。

[01 线程块形状](#case-01)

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
