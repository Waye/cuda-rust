# 同一份 DLL，为什么有三种“空结果”？

[回到 Rust 跨库调用](tilelib-lab.md#i5) · [逐段看 FFI](packages/oxide-tile-provider/1507-ffi.rs.md) · [对照结构体](packages/oxide-tile-provider-sys/1500-bindings.rs.md) · [实验源码包](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/walk/provider-sources.zip)

拿一次 `relu` 调用问三个问题。你认识这个声明吗？现在有哪些候选值得留下？如果选中了你，能交付这批调用的设备代码吗？同一个空指针在这三步里，可能分别表示允许继续找、出错后忽略输出、没有活要干。

**实测范围**　前一个实验实际跑通 Rust 写的生产端和消费端。这一节把汇编器换成约 300 行 Rust 驱动，直接加载上次自行构建的 `tilelib_relu_provider.dll`，在 CPU 上调用导出的函数表，成功的非空批次实际执行 libNVVM 编译。没有为这些合成输入启动 GPU。所有原始类型都来自同一提交的 sys 包。[版本提示](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1-L17) 明确这是预发布接口。

## 先判断谁有资格参与

| 调用 | 直接观察 | 上层能从中得出的结论 |
| --- | --- | --- |
| 创建 0.0.0 → 0.0.1 | 状态 3 → 0 | 先核对版本，再读句柄和名字 |
| 1 处 relu → 2 处 relu | 两次目录均 286 B，逐字节相同 | 两处可以共享一种实现描述 |
| 换成 gelu | 0，空指针，0 B | 本提供者没有候选，可以继续查其他来源 |
| 保留 relu，信封标签改成 2 | 2，空指针，0 B，错误对象 | 目录请求失败，调用者必须读状态 |
| 评分时保留 3 个候选，结果槽只给 2 个 | 2，错误对象 | 整组结果都应丢弃 |
| 实例化 0 项 | 0，空模块，无错误对象 | 此提供者没有被选中，可以正常收尾 |

`provide_impls` 的问题更接近“你愿意解释哪类名字”。[早期查询](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L246-L306) 用声明名去重后，[目录生成](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/payload.rs#L156-L169) 只发实现条目。[接口说明](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1340-L1349) 规定链接顺序中首次支持该调用的提供者获得解析权，前端实现仍可参与后续选择。先公布描述能推迟真正的代码生成。代价是兼容性检查与选择策略需要分别跟踪。把相同的 286 B 解释成两个调用点的最终代码，会错过中间所有决策。

## 为什么 500 分的候选也可能排到后面

[仓库测试](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L1020-L1051) 覆盖空输入、输出数量错误。这里给同一调用组造三条记录，按前端 A、前端 B、提供者的顺序指定序号 0、1、2。所有记录都带真实布局的 128 个 f32 输入、输出和权限。三个结果槽预填 `INVALID` 和 12345，确保能检测到没写的槽。

| 记录 | 来源 | 原始分 | 实际返回 | 按 ABI 规则的同分顺序 |
| --- | --- | ---: | --- | ---: |
| frontend_a | 前端 | −50 | SCORED，0 | 1 |
| frontend_b | 前端 | 0 | SCORED，0 | 2 |
| relu_impl | 提供者 | 500 | SCORED，0 | 3 |

**观察**　[评分函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L308-L368) 将三个槽都重写了。把请求信封标签改成 2，仍得到同一组值。目录回调显式检查了标签，这里只检查句柄、请求和槽。实验只改动 v1 结构中的一个整数，没有传入任何未知布局，也不能据此推断将来支持 v2。

**推导**　[排序约定](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1350-L1359) 明确返回值就是最终分，越大越先，同分遵循 `stable_ordinal`。套用该规则，A 在前。如果想表达没有额外偏好却希望保留编译器原始偏好，按这些规则应该逐项写回 `baseline_score`。统一写 0 会消去原始差异。

**证据边界**　在上次独立复现的 Windows 13.5.79 汇编日志中，能看到 2 次创建、6 条发现记录、6 条实例化记录和 2 次销毁，没有出现 `filter_and_rank:` 日志。直接调 DLL 时确实能看到它。三条候选和排名顺序是这里构造的输入与协议推导。没有证据表明那两次实际编译发生了三选一，不能把协议上的 A 胜出当作实机汇编器选择记录。

## 为什么要维护两张表

`instantiate` 不接受排名阶段的所有候选。它接收上层已经分派给当前提供者的那一批调用。每次调用回调都构造一个独立场景，在测试驱动里刻意重复调用同一实例。真实编译器的约定是每个已加载的提供者接到一次实例化请求，可能为空。见 [批次约定](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/src/bindings.rs#L1360-L1369)。

```text
调用 0 ──→ relu_impl ─┐
                     ├──→ LTOIR 缓冲 0，3,536 B
调用 1 ──→ relu_impl ─┘
         两条调用映射        一条符号记录
```

两个相同请求的 `call_index` 分别为 0 和 1，导出符号表只列一项。它给出本次对外公布的符号，不能据此断言 LTOIR 内只定义了一个函数。[代码生成](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L506-L624) 在整批去重后才编译，[模块构造](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L42-L120) 把全部调用索引再逐一投回相应符号。重复调用会增加映射条数，不必把整份设备代码再复制一遍。

| 输入 | 返回状态 | 模块 | 可定位的失败 |
| --- | ---: | --- | --- |
| relu_impl、relu_impl，均为 sm_120a | 0 | 1 缓冲、1 符号、2 映射 | 无 |
| 有效、未知 A、未知 B | 6 | 空 | 索引 1、2，各自带名字 |
| 两条有效调用，分别为 sm_120a 与 sm_120 | 1 | 空 | 两个架构字符串 |
| 上述未知项与架构冲突同时存在 | 6 | 空 | 先返回索引 1、2 |

这是一个提交边界。[检查先后](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L530-L572) 让前几项即使能编译也不会先交出去。失败可以给足多个原因，模块必须整体为空。对同批目标使用完整字符串去重，与现成 LTOIR 分支才会调用的 [去后缀比较](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L626-L633) 有不同适用范围。本实验 DLL 含 NVVM 文本，不能用后一条规则预测本次混合批次。

## 指针跨过 DLL 后谁负责释放

| 值 | 谁保活 | 在哪一刻归还 | 这次执行次数 |
| --- | --- | --- | ---: |
| 输入、嵌套 shape 数组、评分槽 | 驱动里的局部变量 | 回调结束，不向 DLL 移交 | 不走 DLL 释放 |
| 序列化目录 | [带长度前缀的分配](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L175-L200) | [free_impls](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L667-L678) 反查原长度 | 2 |
| 模块、符号表、嵌套缓冲 | [ModuleStorage](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L30-L52) | [free_module 对应的回收](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/module.rs#L122-L133) | 1 |
| 错误及它引用的原因列表 | [ErrorStorage 相关代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/error.rs#L1-L96) | [free_error](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L685-L688) | 5 |
| 实例及供日志使用的名字 | [Provider](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L39-L60) | [destroy](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider/src/ffi.rs#L690-L697)，再卸载 DLL | 1 |

目录之所以自己存长度，是因为归还函数只收到一个地址。模块可以把 C 记录放在拥有者的第一个字段，回收时恢复整块 Box。两者都让申请内存的一端使用原先的分配方式释放。上表是在断言全部通过的路径上由调用者计数，不能替代宿主堆泄漏检测。错误路径故意使用已初始化且活着的记录，只在语义或数量上制造冲突。

## 复现与原始输出

1. 依照 [Rust 互调实验](tilelib-lab.md) 的准备步骤，在与 `cuda-rust` 同级的实验目录里构建动态库，保留 `interop/dynamic13/tilelib_relu_provider.dll`。只加载自己从同一固定源码构建的受信任 DLL。
2. 把本节[三个文本文件](provider-sources.zip)解压到该实验目录。以下命令放在单独 Windows x64 PowerShell 会话中运行，`$Cuda135` 指向本机解压的 CUDA 13.5 目录，含 libNVVM。需要 Rust 1.99.1 MSVC。路径依赖使用仓库内的绑定，不额外索取头文件。
3. 解压的实验本身没有任何编译好的动态库。这里未修改上游源码和全局环境。在两处实验目录各构建一次，并再用脚本跑一次，以下 15 行完全相同。实际尺寸可能随版本和编译选项改变。

```powershell
.\lab-k.ps1 -Cuda135 $Cuda135
```

```text
create 0.0.0=3 0.0.1=0 name=tilelib_relu
catalog one status=0 bytes=286
catalog two status=0 bytes=286
catalog unknown status=0 bytes=0
catalog tag2 status=2 bytes=0
rank tag=1 slots=3 status=0 results=[(2, 0), (2, 0), (2, 0)]
rank tag=2 slots=3 status=0 results=[(2, 0), (2, 0), (2, 0)]
rank tag=1 slots=2 status=2 discard
instantiate empty status=0 module=false
instantiate shared status=0 module=true buffers=1 symbols=1 mappings=2 bytes=3536
instantiate unknown status=6 module=false unresolved=[1, 2]
instantiate targets status=1 module=false targets=2
instantiate both status=6 module=false unresolved=[1, 2]
free_impls=2 free_module=1 free_error=5
destroy=1
```

下面三个源文件与独立重建时逐个核对，结果按原顺序列出。实验驱动将失败批次的结果槽整体丢弃，再读取有效的错误和原因字符串。

<details>
<summary>lab-k.ps1</summary>

```powershell
param([Parameter(Mandatory)][string]$Cuda135)
$ErrorActionPreference = 'Stop'
$env:CUDA_PATH = (Resolve-Path -LiteralPath $Cuda135).Path
$env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH
$env:PATH = "$Cuda135/bin;$Cuda135/nvvm/bin/x64;$Cuda135/bin/x64;" + $env:PATH
$env:OXIDE_TILE_PROVIDER_LOG = '1'
$env:TILEIR_LINKAGE_PROVIDER_INCLUDE_DIR = $null
$env:CARGO_TARGET_DIR = $null
$env:CARGO_BUILD_JOBS = '4'
$env:RUSTC_BOOTSTRAP = $null
Push-Location "$PSScriptRoot/prov-check"
try {
  if (!(Test-Path -LiteralPath '../interop/dynamic13/tilelib_relu_provider.dll' -PathType Leaf)) {
    throw 'Build the provider DLL from this revision first. See tilelib-lab.md.'
  }
  cargo +1.99.1 run
  if ($LASTEXITCODE) { throw "exit $LASTEXITCODE" }
} finally { Pop-Location }
```

</details>

<details>
<summary>prov-check/Cargo.toml</summary>

```toml
[workspace]

[package]
name = "provider-callback-study"
version = "0.1.0"
edition = "2021"
publish = false

[dependencies]
libloading = "=0.8.9"
oxide-tile-provider-sys = { path = "../../cuda-rust/cuda-oxide/crates/oxide-tile-provider-sys" }
```

</details>

<details>
<summary>prov-check/src/main.rs</summary>

```rust
// Windows x64. Only load the DLL built from the pinned source for this experiment.
use oxide_tile_provider_sys::*;
use std::ptr::{null, null_mut};

fn view(s: &'static str) -> TileIRStringView {
    TileIRStringView {
        data: s.as_ptr().cast(),
        len: s.len(),
    }
}

// The owning provider/module/error must be live. Copy bytes before returning.
unsafe fn copy(s: TileIRStringView) -> String {
    if s.len == 0 {
        return String::new();
    }
    assert!(!s.data.is_null());
    String::from_utf8(std::slice::from_raw_parts(s.data.cast::<u8>(), s.len).to_vec()).unwrap()
}

struct Instance(TileIRLinkageProviderInstance);
impl Drop for Instance {
    fn drop(&mut self) {
        unsafe { (self.0.vtable.destroy.unwrap())(self.0.handle) }
    }
}

// The DLL must remain loaded for all calls and for Drop. Never free a foreign block
// using the executable's allocator. The successful paths all return the resources here.
unsafe fn check(i: &Instance) {
    let (v, h) = (i.0.vtable, i.0.handle);
    let shape = [TileIRDim {
        kind: TileIRDimKind::TILEIR_DIM_CONCRETE,
        __bindgen_anon_1: TileIRDim__bindgen_ty_1 { value: 128 },
    }];
    let types = [TileIRForeignType {
        kind: TileIRForeignTypeKind::TILEIR_TYPE_TILE,
        shape: shape.as_ptr(),
        num_shape: 1,
        dtype: TileIRDataType {
            kind: TileIRDataTypeKind::TILEIR_DTYPE_F32,
        },
    }; 2];
    let access = [
        TileIRLPAccessKind::TILEIR_LP_ACCESS_IN,
        TileIRLPAccessKind::TILEIR_LP_ACCESS_OUT,
    ];
    let decl = TileIRForeignDecl {
        symbol: view("relu"),
        params: types.as_ptr(),
        num_params: 2,
        results: &types[1],
        num_results: 1,
        param_access: access.as_ptr(),
        num_param_access: 2,
        ..Default::default()
    };
    let ctx = TileIRLPCompilationContext {
        target_architecture: view("sm_120a"),
        num_warps_per_cta: 4,
        num_ctas_per_cga: -1,
        ..Default::default()
    };
    let site = TileIRLPCallsite {
        id: 17,
        decl: &decl,
        arguments: types.as_ptr(),
        num_arguments: 2,
        results: &types[1],
        num_results: 1,
        ..Default::default()
    };
    let other = TileIRForeignDecl {
        symbol: view("gelu"),
        ..decl
    };
    let again = TileIRLPCallsite {
        id: 18,
        ir_preorder: 1,
        ..site
    };
    let unknown = TileIRLPCallsite {
        decl: &other,
        ..site
    };
    let mut frees = [0; 3];
    let mut catalog = Vec::new();
    let cases: &[(&str, u32, &[TileIRLPCallsite], u32)] = &[
        ("one", 1, &[site], 0),
        ("two", 1, &[site, again], 0),
        ("unknown", 1, &[unknown], 0),
        ("tag2", 2, &[site], 2),
    ];
    for &(name, tag, sites, expected) in cases {
        let req = TileIRLPProvideImplsRequest {
            format_version: tag,
            compilation_context: ctx,
            callsites: sites.as_ptr(),
            num_callsites: sites.len(),
            ..Default::default()
        };
        let (mut data, mut size, mut err) = (null(), usize::MAX, null_mut());
        let r = (v.provide_impls.unwrap())(h, &req, &mut data, &mut size, &mut err);
        assert_eq!(r.0, expected);
        assert_eq!(err.is_null(), r.0 == 0);
        assert_eq!(data.is_null(), matches!(name, "unknown" | "tag2"));
        if data.is_null() {
            assert_eq!(size, 0)
        } else {
            let buf = std::slice::from_raw_parts(data.cast::<u8>(), size);
            assert!(buf.starts_with(b"\x7fTileIR\0") && buf.windows(9).any(|w| w == b"relu_impl"));
            if name == "one" {
                catalog = buf.to_vec()
            } else {
                assert_eq!(buf, catalog)
            }
            (v.free_impls.unwrap())(data);
            frees[0] += 1;
        }
        if let Some(e) = err.as_ref() {
            assert_eq!(e.code, r);
            assert!(copy(e.message).contains("format 2"));
            (v.free_error.unwrap())(err);
            frees[2] += 1;
        }
        println!("catalog {name} status={} bytes={size}", r.0);
    }
    let exec = |s| TileIRExecutionContext {
        scope: TileIRExecutionScope::TILEIR_EXEC_SCOPE_THREAD,
        num_warps_per_cta: 4,
        num_ctas_per_cga: -1,
        architecture: view(s),
    };
    let implementation = |s| TileIRForeignImpl {
        symbol: view(s),
        decl_symbol: decl.symbol,
        execution_context_constraints: exec(""),
    };
    let relu = implementation("relu_impl");
    let f1 = implementation("frontend_a");
    let f2 = implementation("frontend_b");
    let bad1 = implementation("missing_a");
    let bad2 = implementation("missing_b");
    let call = |p: &TileIRForeignImpl, s| TileIRResolvedCall {
        decl: &decl,
        impl_: p,
        resolved_execution_context: exec(s),
        arguments: types.as_ptr(),
        num_arguments: 2,
        ..Default::default()
    };
    let good = call(&relu, "sm_120a");
    // Synthetic same-site list. Neither the two frontend entries nor the scores
    // are claimed to have been generated by tileiras.
    let candidates =
        [(&f1, -50), (&f2, 0), (&relu, 500)].map(|(p, score)| TileIRLPFilterCandidate {
            callsite_id: 0,
            stable_ordinal: match score {
                -50 => 0,
                0 => 1,
                _ => 2,
            },
            provenance: if score == 500 {
                TileIRLPCandidateProvenance::TILEIR_LP_CANDIDATE_PROVIDER
            } else {
                TileIRLPCandidateProvenance::TILEIR_LP_CANDIDATE_FRONTEND
            },
            baseline_score: score,
            resolved_call: call(p, "sm_120a"),
        });
    for (tag, n, want) in [(1, 3, 0), (2, 3, 0), (1, 2, 2)] {
        // Only the field is changed. All instances use request layout 1.
        let req = TileIRLPFilterAndRankRequest {
            format_version: tag,
            compilation_context: ctx,
            candidates: candidates.as_ptr(),
            num_candidates: candidates.len(),
        };
        let mut out = [TileIRLPRankResult {
            disposition: TileIRLPRankDisposition::TILEIR_LP_RANK_INVALID,
            score: 12345,
        }; 3];
        let mut err = null_mut();
        let r = (v.filter_and_rank.unwrap())(h, &req, out.as_mut_ptr(), n, &mut err);
        assert_eq!(r.0, want);
        assert_eq!(err.is_null(), r.0 == 0);
        if let Some(e) = err.as_ref() {
            assert_eq!(e.code, r);
            assert!(copy(e.message).contains("2 result slots for 3"));
            (v.free_error.unwrap())(err);
            frees[2] += 1;
            println!("rank tag={tag} slots={n} status={} discard", r.0);
        } else {
            let a = out.map(|x| (x.disposition.0, x.score));
            assert_eq!(a, [(2, 0); 3]);
            println!("rank tag={tag} slots={n} status={} results={a:?}", r.0);
        }
    }
    let mix = call(&relu, "sm_120");
    let x = call(&bad1, "sm_120a");
    let y = call(&bad2, "sm_120a");
    let batches: &[(&str, &[TileIRResolvedCall], u32)] = &[
        ("empty", &[], 0),
        ("shared", &[good, good], 0),
        ("unknown", &[good, x, y], 6),
        ("targets", &[good, mix], 1),
        ("both", &[good, x, y, mix], 6),
    ];
    for &(name, calls, want) in batches {
        let (mut module, mut err) = (null_mut(), null_mut());
        let r = (v.instantiate.unwrap())(
            h,
            if calls.is_empty() {
                null()
            } else {
                calls.as_ptr()
            },
            calls.len(),
            &mut module,
            &mut err,
        );
        assert_eq!(r.0, want);
        assert_eq!(err.is_null(), r.0 == 0);
        assert_eq!(module.is_null(), name != "shared");
        let mut details = String::new();
        if let Some(m) = module.as_ref() {
            assert_eq!((m.num_code_buffers, m.num_call_symbols), (1, 2));
            let b = m.code_buffers.as_ref().unwrap();
            assert_eq!(b.output_type, TileIROutputType::TILEIR_OUTPUT_LTO_IR);
            assert!(b.size > 0 && !b.data.is_null());
            assert_eq!(b.num_symbols, 1);
            assert_eq!(copy(*b.symbols), "relu_impl");
            for (j, s) in std::slice::from_raw_parts(m.call_symbols, 2)
                .iter()
                .enumerate()
            {
                assert_eq!((s.call_index, copy(s.symbol)), (j, "relu_impl".into()));
            }
            details = format!(" buffers=1 symbols=1 mappings=2 bytes={}", b.size);
            (v.free_module.unwrap())(module);
            frees[1] += 1;
        }
        if let Some(e) = err.as_ref() {
            assert_eq!(e.code, r);
            if r.0 == 6 {
                assert_eq!(
                    e.kind,
                    TileIRLPErrorKind::TILEIR_LP_ERROR_KIND_UNRESOLVED_CALLS
                );
                let u = e.__bindgen_anon_1.unresolved_calls;
                assert_eq!(u.num_calls, 2);
                let entries = std::slice::from_raw_parts(u.calls, 2);
                for (k, token) in ["missing_a", "missing_b"].iter().enumerate() {
                    assert_eq!(entries[k].call_index, k + 1);
                    assert!(copy(entries[k].reason).contains(token));
                }
                details = " unresolved=[1, 2]".into();
            } else {
                assert_eq!(e.kind, TileIRLPErrorKind::TILEIR_LP_ERROR_KIND_GENERIC);
                assert!(copy(e.message).contains("2 architectures"));
                details = " targets=2".into();
            }
            (v.free_error.unwrap())(err);
            frees[2] += 1;
        }
        println!(
            "instantiate {name} status={} module={}{details}",
            r.0,
            name == "shared"
        );
    }
    assert_eq!(frees, [2, 1, 5]);
    println!(
        "free_impls={} free_module={} free_error={}",
        frees[0], frees[1], frees[2]
    );
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let path = std::fs::canonicalize("../interop/dynamic13/tilelib_relu_provider.dll")?;
    // ABI types and the DLL must come from the same pinned tree.
    unsafe {
        let lib = libloading::Library::new(path)?;
        let create =
            (*lib.get::<TileIRCreateLinkageProviderFn>(TILEIR_PROVIDER_ENTRY_SYMBOL)?).unwrap();
        let mut slot = TileIRLinkageProviderInstance::default();
        let old = TileIRLinkageProviderAPIVersion {
            patch: 0,
            ..ABI_VERSION
        };
        assert_eq!(create(old, &mut slot).0, 3);
        assert_eq!(create(ABI_VERSION, &mut slot).0, 0);
        let p = Instance(slot);
        assert!(!p.0.handle.is_null());
        let v = p.0.vtable.api_version;
        assert_eq!((v.major, v.minor, v.patch), (0, 0, 1));
        println!("create 0.0.0=3 0.0.1=0 name={}", copy(p.0.name));
        check(&p);
        drop(p);
        println!("destroy=1");
    }
    Ok(())
}
```

</details>
