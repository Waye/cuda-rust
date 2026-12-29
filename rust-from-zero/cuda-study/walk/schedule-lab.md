# 调度实验 · 多一行注释，为什么写回不见了

[导图 H](../map/H.md) · [类型关系 H](../map/types.md#h) · [解析器](packages/ptx-parse/README.md) · [控制流](packages/dialect-ptx/1037-cfg.rs.md) · [改写器](packages/ptx-schedule/README.md) · [批量实验](packages/ptx-schedule/1531-campaign.rs.md) · [验证目录](checks.md)

**先看结果，再找原因。** 同一个屏障，同样的写回，唯一改动是把它们放到同一行。限定在下述单个线程块的受控例子里，32 对种子中有 14 对结果不同。那 14 次里，同一行版本始终缺少全局写回的机器指令。两行版本 32 次都正确。我们可以把问题缩小到一个字符边界，不必假设任何线程竞态。

测试对象是本仓快照中的单文件改写器。环境为 Windows x64、RTX 5070 Laptop、驱动 621.24，PTX 8.7、sm_120。目标是追查工具接口的前提，未改仓库的编译器、改写器或原测试。

## 一分钟读懂

1. 32 个线程各写自己的 u32，线程 i 写 `37 + i`。先把 128 字节显存清零，运行后核对**全部 32 个数**。没有线程读取其他线程的结果。原版两种排版都读到 37 至 68。
2. `--seed 7 --max-sleep-ns 512 --focus bar.sync` 的报告只有一个候选。它位于原文件字节 [270,281)，范围含分号。`before_ns=0`，`after_ns=512`。普通的 `st.global` 不带顺序限定词，不是候选。
3. 读 [插入用的两段字符串](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L224-L238)。前插的最后一个字符是换行。后插的第一个字符是换行，但结尾是行注释。观察这个实际生成的片段。

```text
bar.sync 0;
nanosleep.u32 512; // ptx_schedule after st.global.u32 [%p], %v;
```

4. [词法器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lexer.rs#L91-L96)把 `//` 到行末都当作注释。写回文字仍在文件里，解析后已无它对应的指令。[解析器自己的同行多指令测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/lib.rs#L1624-L1635)表明输入的两条语句原本能正常分开。
5. 保留相同延迟，仅在后插注释的尾部补回换行和缩进，另一份文件变成下面这样。这里直接改实验输出，没有改工具。

```text
bar.sync 0;
nanosleep.u32 512; // ptx_schedule after
st.global.u32 [%p], %v;
```

6. CUDA 13.0 与 12.8 的 ptxas 均能生成这些 cubin。用各自的 cuobjdump 看实际指令。丢写的版本是 `BAR.SYNC → NANOSLEEP → EXIT`，补换行后能看到 `STG.E`。补换行的设备结果又是 37 至 68。同一次输入的 PTX 用驱动即时编译也读到相同结果。

| 试验 | 前 / 后延迟请求（ns） | SASS 中 STG 数量 | 回读 |
| --- | ---: | ---: | --- |
| 同行原版 | 0 / 0 | 1 | 37 到 68 |
| 同行种子 7 | 512 / 0 | 1 | 37 到 68 |
| 同行种子 7，聚焦 | 0 / 512 | 0 | 全为零 |
| 分行种子 7，聚焦 | 0 / 512 | 1 | 37 到 68 |
| 同行聚焦后给注释补换行 | 0 / 512 | 1 | 37 到 68 |
| 同行聚焦，强度 0 | 0 / 0 | 1 | 37 到 68 |
| 同行种子 31 | 512 / 349 | 0 | 全为零 |

**这个推断的边界**　两套工具链在这里指两套离线汇编、反汇编工具。即时编译都来自同一台机器的同一个驱动。测试没有比较 nanoseconds 的硬件计时精度，也没有运行整套重打包和 watchdog。真实样例若还携带优先级更高的 cubin，修改了 PTX 仍可能走别的装载路径，需另查[选择机制](link-lab.md)。

## 固定种子，比较换行

取 0 至 31，不指定 focus，强度 1，单侧上限 512 ns。比较相同种子时两种排版的 before / after 请求逐项相等。每套工具取 2 个原版、64 个普通变体、2 个焦点变体、2 个零强度变体和 1 个补换行的变体，共 71 份。每份分别装入 cubin 和 PTX，每条路径同步运行三次。再在 Compute Sanitizer memcheck 下重复。两套实验都报 0 个内存错误。合规的“什么也没写”不产生越界，必须另做逐项回读。

| 位置 | 数量 | 同行写对 | 分行写对 | 种子 |
| --- | ---: | ---: | ---: | --- |
| 都不插 | 12 | 12 | 12 | 4、5、6、9、10、12、14、15、21、22、24、27 |
| 仅前插 | 6 | 6 | 6 | 3、7、11、16、18、20 |
| 仅后插 | 13 | 0 | 13 | 0、1、2、8、13、17、19、23、25、26、28、29、30 |
| 前后都插 | 1 | 0 | 1 | 31 |

<details>
<summary>全部 32 对的报告与回读</summary>

| 种子 | 前置 ns | 后置 ns | 同行 STG | 分行 STG | 同行值域 | 分行值域 |
| ---: | ---: | ---: | ---: | ---: | --- | --- |
| 0 | 0 | 235 | 0 | 1 | 全为零 | 37 到 68 |
| 1 | 0 | 442 | 0 | 1 | 全为零 | 37 到 68 |
| 2 | 0 | 512 | 0 | 1 | 全为零 | 37 到 68 |
| 3 | 407 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 4 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 5 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 6 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 7 | 512 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 8 | 0 | 512 | 0 | 1 | 全为零 | 37 到 68 |
| 9 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 10 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 11 | 512 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 12 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 13 | 0 | 356 | 0 | 1 | 全为零 | 37 到 68 |
| 14 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 15 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 16 | 512 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 17 | 0 | 95 | 0 | 1 | 全为零 | 37 到 68 |
| 18 | 512 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 19 | 0 | 479 | 0 | 1 | 全为零 | 37 到 68 |
| 20 | 416 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 21 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 22 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 23 | 0 | 512 | 0 | 1 | 全为零 | 37 到 68 |
| 24 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 25 | 0 | 54 | 0 | 1 | 全为零 | 37 到 68 |
| 26 | 0 | 263 | 0 | 1 | 全为零 | 37 到 68 |
| 27 | 0 | 0 | 1 | 1 | 37 到 68 | 37 到 68 |
| 28 | 0 | 388 | 0 | 1 | 全为零 | 37 到 68 |
| 29 | 0 | 138 | 0 | 1 | 全为零 | 37 到 68 |
| 30 | 0 | 99 | 0 | 1 | 全为零 | 37 到 68 |
| 31 | 512 | 349 | 0 | 1 | 全为零 | 37 到 68 |

</details>

种子 31 前置 512、后置 349，相加 861。上限约束单次请求。报告把它计成 1 处改写，机器里有 2 条 NANOSLEEP。种子 7 直接抽签是前插，焦点命中时变成后插。重放时必须一起留种子、PTX 原文、强度、焦点、上限与程序版本。

## 怎样让调度实验更可信

实际顺序建议为 **核对原版 → 改写 → 复查结构 → 核对实际装入的设备代码 → 启动与读回 → 分类**。批量驱动已有原版门槛、看门狗、进程日志和重放信息。`analyze_ptx` 的静态位置计数无法覆盖没有顺序限定词的普通 store。仅仅确认汇编成功或者重跑后仍有一个候选，都不足以发现这类变化。

下面用一份外置 Rust 检查器重新跑 32 个种子。`stable` 排除新增的 nanosleep，再按序比较余下的 Instruction 文本。这个轻量检查适用于这里原本没有 nanosleep 的受控输入。生产改写器还需区分原有和新插入的延迟，核对标签、指示符、作用域与控制流，并保留负例。相同指令序列不保证相同时序。分支直达同行标签时，插在该标签前的延迟甚至可能被跳过。

| 自建输入 | 原指令 | 候选 | 有注入 | 重解析完整 | 原指令发生变化 | 改写被拒 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
bar.sync 0;
nanosleep.u32 512; // ptx_schedule after
st.global.u32 [%p], %v;TURE

- `same` 与 `split` 分别为屏障后同行、分行。两边的 32 份都能完整解析，仅比较原指令序列就能提前拦住 14 份异常。
- `inline` 将两条候选放在一对内联汇编注释内。[插入位置](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L279-L294)被移到块外，两个后插请求可能落在同一个点，[编辑器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-parse/src/edit.rs#L296-L303)拒绝冲突。第一例出现在种子 19。对照 `plain` 不作外移。这里是改写失败，不能当成设备运行失败。
- `loop` 是自环，`same-label` 把标签放到跳转所在行，`forward` 只有向前的目标。`no-loop` 的入口先跳到靠后的 A，再回到先写的 B 并返回，实际无环。它也能被 [按后继编号保守筛选](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/lib.rs#L132-L161)选中。它说明“选中一处”与“动态执行很多次”是两件事。除上文的安全写回样例外，这些夹具仅作结构试验，没有执行自环。

### 现有样例有多常见

又取本轮机器上已生成的 11 份示例 PTX，各跑 32 个种子，得到 352 份输出。每份都重新解析，按同一规则未检出原指令变化。合计有 **109** 份实际插入了延迟，另外 243 份没有。6 个文件根本没有候选，名字不同的文件也可能来自同一份代码。这是圈定可观察范围的对照，不能由此估计整个仓库或其他编译器的发生率。

| 样例 PTX | 原指令 | 候选 | 有注入 | 重解析完整 | 原指令发生变化 | 改写被拒 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `async_vecadd.ptx` | 53 | 0 | 0 | 32 | 0 | 0 |
| `cross_crate_embedded.ptx` | 99 | 0 | 0 | 32 | 0 | 0 |
| `cross_crate_kernel.ptx` | 289 | 0 | 0 | 32 | 0 | 0 |
| `cross_crate_merged_symbols.ptx` | 42 | 1 | 20 | 32 | 0 | 0 |
| `merged_symbols_lib.ptx` | 42 | 1 | 20 | 32 | 0 | 0 |
| `cross_crate_recursion.ptx` | 73 | 2 | 22 | 32 | 0 | 0 |
| `cuda_module_contract.ptx` | 267 | 4 | 29 | 32 | 0 | 0 |
| `cuda_module_in_lib.ptx` | 35 | 0 | 0 | 32 | 0 | 0 |
| `module_kernels.ptx` | 98 | 0 | 0 | 32 | 0 | 0 |
| `extern_crate_closure.ptx` | 68 | 1 | 18 | 32 | 0 | 0 |
| `vecadd.ptx` | 53 | 0 | 0 | 32 | 0 | 0 |

## 一处独立的 Windows 诊断差异

在 `cuda-oxide` 工作区用 Rust 1.99.1 执行 `cargo test --locked --offline -p ptx-schedule -p ptx-parse -p dialect-ptx`。库单测分别为 23、35、43 项通过。十个 Windows 适用的 CLI 用例九个通过。[最后一个测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/tests/cli.rs#L374-L393)要求 `missing/..` 指向的输出报 `--output path has no file name`。实测收到 OS 错误 5，PermissionDenied，测试失败。四个 Unix CLI 用例与一个 Unix 管道测试未在这台机器编译。

独立对照 `paths.rs` 查到 `file_name()` 为 None，但 `canonicalize` 先成功并返回父目录。[当前检查顺序](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/ptx-schedule/src/main.rs#L97-L109)先用了规范路径，没走后面的无文件名分支，写 PTX 时遇到目录才失败。检查了原始 PTX 字节没变、无 JSON 且没有打印成功统计。若补回归测试，应分别验证输出未写入以及诊断信息是否能指出正确的选项。

## 复现

以下文件放在仓库外的 `<父目录>/study-probes/h-lab`，让 `../../cuda-rust` 指向仓库，建好 `src`，保存为 UTF-8。Python 只使用标准库。运行 `variants.py` 生成实验输入，`launch.py` 只用于这批自己生成、已检查的镜像。`CUDA_PATH_V13_0` 和 `CUDA_PATH_V12_8` 应分别指向对应工具包。命令中的额外 11 份 PTX 来自前面构建过的示例，可不提供。

```powershell
$oxide = (Resolve-Path ../../cuda-rust/cuda-oxide).Path
Push-Location $oxide
cargo +1.99.1 build --locked -p ptx-schedule --bin ptx-schedule
Pop-Location
$cli = Join-Path $oxide target/debug/ptx-schedule.exe
foreach ($t in @($env:CUDA_PATH_V13_0, $env:CUDA_PATH_V12_8)) {
    $d = "log-$((Split-Path $t -Leaf).TrimStart('v'))"
    python variants.py $cli (Join-Path $t bin) $d
    if ($LASTEXITCODE) { throw 'assembly failed' }
    python launch.py $d
    if ($LASTEXITCODE) { throw 'readback failed' }
    compute-sanitizer --tool memcheck --error-exitcode 33 python.exe launch.py $d
    if ($LASTEXITCODE) { throw 'memcheck failed' }
}
rustc +1.99.1 --edition 2024 paths.rs -o paths.exe
.\paths.exe $cli
$ptx = (Get-ChildItem "$oxide/crates/rustc-codegen-cuda/examples" -Recurse -File -Filter *.ptx).FullName
cargo +1.99.1 run -- $ptx
```

<details>
<summary>probe.ptx</summary>

```text
.version 8.7
.target sm_120
.address_size 64
.visible .entry probe(.param .u64 base)
{
    .reg .b64 %p, %off;
    .reg .b32 %i, %v;
    ld.param.u64 %p, [base];
    mov.u32 %i, %tid.x;
    mul.wide.u32 %off, %i, 4;
    add.u64 %p, %p, %off;
    add.u32 %v, %i, 37;
    bar.sync 0; st.global.u32 [%p], %v;
    ret;
}
```

</details>

<details>
<summary>variants.py</summary>

```python
import json, subprocess, sys, re
from pathlib import Path
cli = Path(sys.argv[1]).resolve()
cuda = Path(sys.argv[2]).resolve()
out = Path(sys.argv[3])
out.mkdir(exist_ok=True)
def run(*args):
    return subprocess.run(args, stdout=subprocess.PIPE, check=True).stdout.decode()
ptx = Path('probe.ptx').read_text('ascii')
def save(path, text):
    path.write_bytes(text.encode('ascii'))
same = 'bar.sync 0; st.'
split = 'bar.sync 0;\n    st.'
assert ptx.count(same) == 1
raw = {'same':ptx, 'split':ptx.replace(same,split)}
jobs = {}
for form, source in raw.items():
    original = out / (form+'.ptx')
    save(original, source)
    sites = json.loads(run(cli, original, '--list-sites'))
    assert len(sites)==1 and sites[0]['kind']=='Barrier'
    jobs[form] = [form, None, 0, 0, None]
    for i in range(32):
        tag = f'{form}-{i}'
        rewritten, report = out/(tag+'.ptx'), out/(tag+'.json')
        run(cli, original, '--seed', str(i), '--max-sleep-ns', '512',
            '-o', rewritten, '--decisions-json', report)
        record = json.loads(report.read_text('utf-8'))
        d, = record['decisions']
        assert d['site']==sites[0] and record['seed']==i
        jobs[tag] = [form, i, d['before_ns'], d['after_ns'], None]
    for mode,level in [('focus', '1'), ('zero', '0')]:
        name = f'{form}-{mode}'
        rewritten, report = out/(name+'.ptx'), out/(name+'.json')
        run(cli, original, '--seed', '7', '--focus', 'bar.sync', '--intensity',level,
            '--max-sleep-ns','512','-o',rewritten,'--decisions-json',report)
        rec = json.loads(report.read_text('utf-8'))
        d, = rec['decisions']
        assert d['site']==sites[0]
        jobs[name]=[form, 7, d['before_ns'], d['after_ns'], mode]
line = '// ptx_schedule after'
mutated = (out/'same-focus.ptx').read_text('ascii')
assert mutated.count(line)==1
save(out/'newline.ptx', mutated.replace(line, line+'\n   '))
jobs['newline']=['same', 7, 0, 512, 'newline']
stats={}
for name, entry in jobs.items():
    p, cubin = out/(name+'.ptx'), out/(name+'.cubin')
    run(cuda/'ptxas.exe', '-arch=sm_120', p, '-o', cubin)
    sass = run(cuda/'cuobjdump.exe', '-sass', cubin)
    save(out/(name+'.sass'), sass)
    ops = re.findall(r'/\*[a-fA-F0-9]+\*/\s+(?:@\S+\s+)?([A-Z][A-Z0-9]+)',sass)
    assert 'BAR' in ops
    stats[name] = entry+[ops.count('STG'),ops.count('NANOSLEEP')]
save(out/'stats.json',json.dumps(stats,indent=2))
print('assembled', len(jobs), 'stores absent', sum(row[-2]==0 for row in stats.values()))
```

</details>

<details>
<summary>launch.py</summary>

```python
import ctypes as c, sys, json, collections
from pathlib import Path
out=Path(sys.argv[1])
stats=json.loads((out/'stats.json').read_text('ascii'))
cuda=c.WinDLL('nvcuda.dll')
P=c.c_void_p
N=32
Data = c.c_uint32*N
def call(name,*args):
    rc=getattr(cuda,name)(*args)
    if rc: raise RuntimeError(name,rc)
def run(image, ptr):
    m, f = P(), P()
    call('cuModuleLoadData',c.byref(m),c.c_char_p(image))
    try:
        call('cuModuleGetFunction',c.byref(f),m,c.c_char_p(b'probe'))
        args=(P*1)(c.addressof(ptr))
        host=Data()
        rows=[]
        for _ in range(3):
            call('cuMemsetD32_v2',ptr,0,c.c_size_t(N))
            call('cuLaunchKernel',f,1,1,1,N,1,1,0,P(),args,P())
            call('cuCtxSynchronize')
            call('cuMemcpyDtoH_v2',host,ptr,c.c_size_t(c.sizeof(host)))
            rows.append(list(host))
        assert rows[0]==rows[1]==rows[2]
        return rows[0]
    finally:
        call('cuModuleUnload',m)
call('cuInit',0)
dev, ctx=c.c_int(),P()
call('cuDeviceGet',c.byref(dev),0)
call('cuDevicePrimaryCtxRetain',c.byref(ctx),dev)
try:
    call('cuCtxSetCurrent',ctx)
    ptr=c.c_uint64()
    call('cuMemAlloc_v2',c.byref(ptr),c.c_size_t(c.sizeof(Data)))
    try:
        answers={}
        for name,info in stats.items():
            a=run((out/(name+'.cubin')).read_bytes(),ptr)
            b=run((out/(name+'.ptx')).read_bytes(),ptr)
            assert a==b
            assert a==(list(range(37,37+N)) if info[-2]==1 else [0]*N)
            answers[name]=a
        (out/'gpu.json').write_text(json.dumps(answers,indent=1),'ascii')
        print(len(answers), collections.Counter(row[0] for row in answers.values()))
    finally:
        call('cuMemFree_v2',ptr)
finally:
    call('cuCtxSetCurrent',P())
    call('cuDevicePrimaryCtxRelease_v2',dev)
```

</details>

<details>
<summary>paths.rs</summary>

```rust
use std::{path::PathBuf, fs, process::Command};
fn main() -> std::io::Result<()> {
    let cli = fs::canonicalize(std::env::args_os().nth(1).unwrap())?;
    let parent = PathBuf::from(format!("test-{}",std::process::id()));
    fs::create_dir(&parent)?;
    let input = parent.join("input.ptx");
    let source = include_bytes!("probe.ptx");
    fs::write(&input,source)?;
    let bad = parent.join("missing").join("..");
    let json = parent.join("report.json");
    println!("file_name={:?}, canonical_is_parent={}",bad.file_name(),
        fs::canonicalize(&bad)? == fs::canonicalize(&parent)?);
    let result = Command::new(cli).arg(&input).args(["--seed","7","--output"])
        .arg(&bad).arg("--decisions-json").arg(&json).output()?;
    assert!(!result.status.success());
    assert!(result.stdout.is_empty());
    assert_eq!(fs::read(input)?,source);
    assert!(!json.exists());
    println!("original intact, no report, {}", String::from_utf8_lossy(&result.stderr));
    Ok(())
}
```

</details>

<details>
<summary>Cargo.toml</summary>

```toml
[package]
name = "check-sites"
version = "0.0.0"
edition = "2024"
publish = false
[dependencies]
ptx-parse = {path="../../cuda-rust/cuda-oxide/crates/ptx-parse"}
ptx-schedule = {path="../../cuda-rust/cuda-oxide/crates/ptx-schedule"}
```

</details>

<details>
<summary>src/main.rs</summary>

```rust
use ptx_parse::Document;
use ptx_schedule::{analyze_ptx, perturb_ptx, InjectionOptions};
fn stable(d:&Document<'_>) -> Vec<String> {
    d.instructions().iter().filter(|i| i.head()!="nanosleep.u32")
        .map(|i| i.text().to_string()).collect()
}
fn inspect(name:&str,ptx:&str) {
    let base=Document::parse(ptx).unwrap();
    let expected=stable(&base);
    let analysis=analyze_ptx(ptx).unwrap();
    let (mut complete,mut changed,mut rejected,mut injected)=(0,0,0,0);
    for seed in 0..32 {
        let opt=InjectionOptions { seed, max_sleep_ns:512, ..Default::default() };
        match perturb_ptx(ptx,&opt) {
            Ok(rewritten)=>{
                injected+=usize::from(rewritten.report.sites_injected>0);
                let result=Document::parse(&rewritten.ptx).unwrap();
                complete+=usize::from(result.coverage().is_complete());
                changed+=usize::from(stable(&result)!=expected);
            }
            Err(e)=>{
                if rejected==0 { eprintln!("{name} {seed} {e}") }
                rejected+=1;
            }
        }
    }
    println!("{name} {} {} {} {injected} {complete} {changed} {rejected}",
        expected.len(),base.coverage().is_complete(),analysis.sites().len());
}
fn main() {
    let ptx=include_str!("../probe.ptx");
    inspect("same",ptx);
    inspect("split",&ptx.replace("; st.", ";\n    st."));
    for (name,body) in [
        ("inline","// begin inline asm\n{\nbar.sync 0;\nmembar.gl;\n}\n// end inline asm"),
        ("plain","bar.sync 0;\nmembar.gl;"),
        ("loop","L0:\n@%p0 bra L0;"),
        ("no-loop","bra A;\nB:\nret;\nA:\nbra B;"),
        ("forward","bra B;\nB:\nret;"),
        ("same-label","L: @%p0 bra L;"),
    ] {
        let src=format!(".version 8.7\n.target sm_120\n.address_size 64\n.visible .entry f() {{\n.reg .pred %p0;\n{body}\nret;\n}}\n");
        inspect(name,&src);
    }
    for item in std::env::args_os().skip(1) {
        let path=std::path::Path::new(&item);
        inspect(path.file_name().unwrap().to_str().unwrap(),&std::fs::read_to_string(path).unwrap());
    }
}
```

</details>
