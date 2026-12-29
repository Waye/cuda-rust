# 为什么同一个包会有两种身份

[系统设计总览](README.md) · [依赖地图](dependencies.md) · [工作区图](workspaces.svg) · [清单矩阵](matrix.svg) · [解析记录](cargo-graphs.json)

这条线索来自修改范围的问题。假如要改 `oxide-artifacts` 的读取行为，修改仓库里的那份 `lib.rs` 能不能改变 `cuda-core`？在这份快照的默认工作区中，答案是**不能直接改变**。后者读的是注册表里的发布包。反过来，独立编译的后端明确需要本地的 Windows COFF 写入实现。

## 先查使用者，再查谁是根

| 选作根的包 | 图中看到的 `oxide-artifacts 0.2.1` | 直接指向它的包 | 解释 |
| --- | --- | --- | --- |
| `cuda-core` | crates.io | cuda-core | [按版本请求 object-read](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/Cargo.toml#L26-L28) |
| `cuda-host` | crates.io | cuda-host、cuda-core | [读取方共用一份 Rust 类型](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121) |
| `mir-importer` | crates.io | mir-importer | 单独在外层工作区解析 |
| `rustc_codegen_cuda` | 本地 | rustc_codegen_cuda、mir-importer | [独立工作区及根补丁](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L11-L21) |
| `cuda-artifact-finalizer` | 本图未出现 | 无 | [它自己的清单](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-artifact-finalizer/Cargo.toml#L11-L20) |

此表使用 `-e normal` 和默认特性。在 `cargo-oxide` 的图里可以走到编译库和最终化策略，却找不到到 `rustc_codegen_cuda` 的 Rust 依赖路径。顺着 [后端路径参数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cargo-oxide/src/commands/codegen_env.rs#L419-L430) 看，加载动作在另一个进程里。跨边界交换格式与同进程传递 Rust 值的要求不同。

[补丁注释](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L21)提到 finalizer。核对这次解析后要把这个说法缩小。按包名追到 `cuda-artifact-finalizer` 时，它的子图没有 `oxide-artifacts`。真正汇合在本地来源上的两条入边来自后端与 MIR 导入器。[外层工作区注释](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121)解释的是另一个图。Cargo 只考虑工作区根清单的补丁，详见 [Cargo Book 的补丁规则](https://doc.rust-lang.org/cargo/reference/overriding-dependencies.html#the-patch-section)。

## 让编译器判断两个枚举能不能互传

实验在仓库外建一个二进制和一个库。库 `facade` 只接受来自 crates.io 依赖的 `ArtifactEntryKind`，二进制从本地路径取同名枚举的 `Kernel` 值传给它。两端都要求 0.2.1，两个对照工程的 Rust 代码完全相同。唯一的差别是第二个根清单增加 `[patch.crates-io]`，指向二进制已经在用的本地路径。

| 对照 | `cargo tree` 中的来源数 | `cargo check --locked --offline` | 结论 |
| --- | ---: | --- | --- |
| 分别从路径与注册表取得 | 2 | 101，E0308 | 两个类型不兼容 |
| 根清单增加同一条路径补丁 | 1 | 0 | 同一个值可以传给库 |

编译器诊断中出现了“多个版本”的提示。两条记录都写着 `0.2.1`，因此排查时要看完整的包身份。若把发布来源和路径来源仅按名字合成一点，反而解释不了这个错误。此实验没有比较两份包的所有行为，也没有证明它们的二进制格式相同。

## 声明的特性与编译时配置

[对象读写的清单](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-artifacts/Cargo.toml#L11-L18)分三行写。`object-read` 需要 `dep:object`、`object/read` 和 `object/std`，`object-write` 需要 `dep:object` 与 `object/write`。还有同名特性 `object` 同时列出两端。看见前两行各自写明读、写，还不能断定能单独编译其中一端。

我把仓库里的实现按字节复制到临时目录，独立写出包信息，保留原有 `[features]` 和 `[dependencies]`。对照副本只把 `object/read`、`object/std`、`object/write` 的斜线前加上 `?`，原来的 `dep:object` 仍在。每种配置有独立的构建目录。表中条目同时从 `cargo tree --format "{p}|{f}"` 与 `cargo check -vv` 发给 rustc 的 `--cfg feature=...` 核对，省略两边都有的 `default`。

| 副本 | 消费方请求 | 实际启用 | 检查 |
| --- | --- | --- | --- |
| 保留强转发 | object-read | object、object-read、object-write | 通过 |
| 保留强转发 | object-write | object、object-read、object-write | 通过 |
| 换成弱转发 | object-read | object-read | 通过 |
| 换成弱转发 | object-write | object-write | 通过 |

由 `cargo tree -e features,normal -i oxide-artifacts` 可以反查到 `object-read` 会拉起同名 `object` 特性。这又把 `object-write` 带回来。把转发改成 `object?/read` 一类的弱转发后，是否激活对象依赖改由原有的 `dep:object` 决定。语法参见 [Cargo 的依赖特性说明](https://doc.rust-lang.org/cargo/reference/features.html#dependency-features)。

这里验证到的是编译配置。没有测链接器会保留多少代码，不能据此推算最终程序大小。实验仅修改临时副本，未替项目提交功能修改。

## 同一个过程宏，为什么有时会要求主机路径

| 解析根和选项 | `cuda-macros` 的特性 | 图内是否有 `cuda-async` |
| --- | --- | --- |
| `cuda-device` 默认 | 无 | 否 |
| `cuda-host` 默认 | host | 否 |
| `cuda-host` 关闭默认 | host | 否 |
| `cuda-host` 全特性 | async、host | 是 |
| `cuda-macros` 默认 | default、host | 否 |
| `cuda-macros` 关闭默认 | 无 | 否 |
| `cuda-macros` 含开发 | async、default、host | 是 |

从 [工作区关闭宏默认特性](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L98-L102) 开始读，再看 [主机包显式请求 host](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/Cargo.toml#L15-L24)。关闭主机包自己的默认特性，不能消掉它给宏显式点名的 `host`。换成 [宏包的测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/Cargo.toml#L47-L57)，反向依赖又会打开主机包的 `async`。这就是读 `cargo metadata` 的整个工作区汇总会把一个只为设备定义内核的场景看重了的原因。宏引用的类型要在调用方解析，见 [生成的 cuda_host 路径](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/cuda_module/contract.rs#L758-L761)。

还有一个容易漏看的例子。`cutile-examples` 在只取普通依赖并全开特性时，根包具有 `experimental-tune` 和 `reference-cpu`，图中仍没有开发项 `cutile`。把边类型改成 `normal,dev` 并全开，才能在 `cutile` 本身看到 `experimental-tune`。这与 [示例目标和依赖分区](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-examples/Cargo.toml#L20-L42) 一致。

## 解析过程及统计范围

目标平台为 `x86_64-pc-windows-msvc`。主机和 cuTile 用 Cargo 1.98.0，Oxide 和独立后端用 Cargo 1.99.1。四个工作区先各取默认、关闭默认和全特性三份 metadata，共 12 份。下表最后三列统计整份 `resolve.nodes`，包括外部包和开发依赖。不同工作区会解析到同一个包，不能直接加总。

| 工作区 | 成员 | 默认成员 | 默认 metadata | 关闭默认 | 全特性 |
| --- | ---: | ---: | ---: | ---: | ---: |
| [根工作区](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/Cargo.toml) | 5 | 5 | 83 | 83 | 83 |
| [cuda-oxide](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml) | 37 | 37 | 185 | 185 | 185 |
| [cutile-rs](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/Cargo.toml) | 8 | 7 | 148 | 148 | 224 |
| [独立后端](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml) | 1 | 1 | 106 | 106 | 106 |

再按 51 个成员逐个作为根，使用同一目标平台采集下列五种树，共 255 份。保留 51 个本地包与同名注册表包，去掉其他第三方包和构建脚本依赖。`(*)` 表示已有子树，保留当前入边，同一节点的重复出现合并特性。目标包未直接接到图中的来源时，不跨过其他包补造一条边。

| 配置 | `cargo tree` 附加参数 | 51 个根各自的一跳关系总数 |
| --- | --- | ---: |
| 默认 | `-e normal` | 120 |
| 关闭默认 | `-e normal --no-default-features` | 120 |
| 全特性 | `-e normal --all-features` | 123 |
| 含开发 | `-e normal,dev` | 131 |
| 开发与全特性 | `-e normal,dev --all-features` | 134 |

每一对来源与目标只计一次。`cuda-host` 同时把发布包列在普通和开发分区，最后一行只有 134 对。表内数字是将 51 次独立查询的一跳结果相加，不能直接当作某个二进制的依赖。`cargo tree` 展示的解析信息与实际构建单元也有差异，参考 [Cargo 的 tree 命令说明](https://doc.rust-lang.org/cargo/commands/cargo-tree.html#feature-unification)。

在仓库根目录运行下列命令，可以先复查最关键的两棵树。`--offline` 需要本机已有锁文件指定的依赖。未缓存时可先用保留 `--locked` 的联网解析填充缓存。已有研究数据可在[解析记录](cargo-graphs.json)直接核对，无需安装 GPU 工具链。

```powershell
cargo +1.99.1 metadata --locked --offline --format-version 1 --filter-platform x86_64-pc-windows-msvc --manifest-path cuda-oxide/Cargo.toml
cargo +1.99.1 tree --locked --offline --target x86_64-pc-windows-msvc --manifest-path cuda-oxide/Cargo.toml -e normal --prefix depth --format '{p}|{f}' -p mir-importer
cargo +1.99.1 tree --locked --offline --target x86_64-pc-windows-msvc --manifest-path cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml -e normal --prefix depth --format '{p}|{f}' -p rustc_codegen_cuda
cargo +1.98.0 tree --locked --offline --target x86_64-pc-windows-msvc -p cuda-core -i oxide-artifacts -e normal,features
```

本地 `oxide-artifacts` 与注册表副本同名。若 `-p oxide-artifacts` 出现歧义，选择 `cargo metadata` 中对应 `manifest_path` 指向仓库的那个完整 `id`。交互导图中的“本地”和“发布”也以这个来源区分。

## 六组对照的复现程序

在仓库根目录使用 Python 3.10 以上运行。程序把两个身份试验和四个编译特性试验都放入系统临时目录。第一例应该触发 E0308。循环中的断言同时核对错误代码、来源数或传给 rustc 的特性。执行前需要 Cargo 1.98.0 对应的离线缓存。

```python
"""Run from the repository root with Python 3.10+ and Cargo 1.98.0."""
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

local = (Path.cwd() / "cuda-oxide/crates/oxide-artifacts").resolve()
assert (local / "src/lib.rs").is_file()
def put(p, data):
    p.parent.mkdir(exist_ok=True, parents=True)
    p.write_text(data.strip() + "\n", encoding="utf-8")
def run(base, *flags):
    return subprocess.run(["cargo", "+1.98.0", *flags, "--offline"],
                          cwd=base, capture_output=True, text=True, encoding="utf-8",
                          errors="replace")
def project(name):
    return f'[package]\nname="{name}"\nversion="0.0.0"\nedition="2024"\n'
def feature_test(root, crate, kind, weak):
    folder = root / ("weak" if weak else "original") / kind
    path = (root / crate).as_posix()
    put(folder / "Cargo.toml", project("reader-writer") + f'''
[workspace]
[dependencies]
oxide-artifacts = {{ path="{path}", features=["object-{kind}"] }}
''')
    put(folder / "src/main.rs", "fn main() {}")
    tree = run(folder, "tree", "-e", "normal", "--format", "{p}|{f}")
    assert tree.returncode == 0, tree.stderr
    names = next(x for x in tree.stdout.splitlines() if "oxide-artifacts v" in x)
    flags = set(names.split("|")[1].split(","))
    check = run(folder, "check", "-vv", "--locked")
    assert check.returncode == 0, check.stderr[-1200:]
    cmd = next(x for x in check.stderr.splitlines() if "--crate-name oxide_artifacts " in x)
    actual = set(re.findall(r'--cfg ["' + "'" + r']?feature="([^"]+)"', cmd.replace('\\"', '"')))
    expected = {"default", "object-" + kind} if weak else {"default", "object", "object-read", "object-write"}
    print(crate, kind, sorted(flags), "rustc", sorted(actual))
    assert flags == actual == expected
def identity_test(root, patch):
    pr = root / ("patched" if patch else "mixed")
    put(pr / "facade/Cargo.toml", project("facade") + '''
[dependencies]
oxide-artifacts = "=0.2.1"
''')
    put(pr / "facade/src/lib.rs", "pub fn consume(_: oxide_artifacts::ArtifactEntryKind) {}")
    put(pr / "src/main.rs", "fn main() { facade::consume(oxide_artifacts::ArtifactEntryKind::Kernel); }")
    entry = f'oxide-artifacts = {{ path = "{local.as_posix()}" }}\n'
    put(pr / "Cargo.toml", project("identity") + '''
[workspace]
members = ["facade"]
[dependencies]
facade = { path = "facade" }
''' + entry + ("\n[patch.crates-io]\n" + entry if patch else ""))
    tree = run(pr, "tree", "-e", "normal", "--format", "{p}")
    assert tree.returncode == 0, tree.stderr
    sources = set(x.split("oxide-artifacts v")[1] for x in tree.stdout.splitlines()
                  if "oxide-artifacts v" in x)
    check = run(pr, "check", "--locked")
    print(pr.name, len(sources), check.returncode, "E0308" in check.stderr)
    if patch:
        assert check.returncode == 0 and len(sources) == 1
    else:
        assert len(sources) == 2 and check.returncode == 101 and "error[E0308]" in check.stderr

with TemporaryDirectory(prefix="artifact-identity-") as work:
    root = Path(work)
    for patch in (False, True):
        identity_test(root, patch)
    # Use identical source in two independent crates. Only feature forwarding differs.
    manifest = (local / "Cargo.toml").read_text(encoding="utf-8").split("[features]")[1]
    for weak in (False, True):
        crate = "weak-copy" if weak else "control"
        tail = manifest.replace('"object/', '"object?/') if weak else manifest
        put(root / crate / "Cargo.toml", project("oxide-artifacts").replace("0.0.0", "0.2.1")
            + "\n[workspace]\n[features]" + tail)
        (root / crate / "src").mkdir()
        (root / crate / "src/lib.rs").write_bytes((local / "src/lib.rs").read_bytes())
        for kind in ("read", "write"):
            feature_test(root, crate, kind, weak)
```
