# 在 Windows 上重现五个边界用例

这个小工程独立于上游 Cargo 工作区。把实验目录 `cuda-rust-lab` 和源码检出 `cuda-rust` 并排放置。以下每个代码块上方标明了保存路径。运行方法见[实验讲义第九节](README.md)。这些材料记录了本机实验，其他平台的库路径、MSVC 环境和固定工具链仍需按各自安装情况配置。

```text
<工作区>/
  cuda-rust/                 学习分支
  cuda-rust-lab/
    Run-Lab.ps1
    bounds/
      Cargo.toml
      Cargo.lock
      src/main.rs
```

## manifest

`cuda-rust-lab/bounds/Cargo.toml`

```toml
[package]
name = "bounds_lab"
version = "0.1.0"
edition = "2024"
publish = false

[workspace]

[dependencies]
cuda-core = { path = "../../cuda-rust/cuda-core" }
cuda-host = { path = "../../cuda-rust/cuda-oxide/crates/cuda-host" }
cuda-device = { path = "../../cuda-rust/cuda-oxide/crates/cuda-device" }
```

从 `cuda-rust-lab/bounds` 执行 `cargo +1.99.1 generate-lockfile`。锁文件会按可用的依赖版本重新生成。版本与原实验完全一致时才适合逐行比较产物。

## kernel

`cuda-rust-lab/bounds/src/main.rs`

```rust
// SPDX-License-Identifier: Apache-2.0
//! 一个独立的 CUDA Rust 读码实验。对照 vecadd 与 safe_vecadd，未开启 Lean 验证。
//! 对输出先填 -1。这样即使正确答案是 0，也能发现漏写。
use cuda_core::{CudaContext, DeviceBuffer, LaunchConfig, LaunchConfig1D, LaunchContractError};
use cuda_device::{DisjointSlice, cuda_module, kernel, launch_contract, thread};

#[cuda_module]
mod kernels {
    use super::*;

    // 这个契约约束块大小和输入长度，没有要求网格覆盖整个输出。
    #[kernel]
    #[launch_contract(
        domain = 1,
        block = (256, 1, 1),
        requires = (a.len() >= c.len(), b.len() >= c.len()),
    )]
    pub fn sum_pairs(a: &[f32], b: &[f32], mut c: DisjointSlice<f32>) {
        let idx = thread::index_1d();
        let i = idx.get();
        if let Some(slot) = c.get_mut(idx) {
            *slot = a[i] + b[i];
        }
    }
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let ctx = CudaContext::new(0)?;
    let stream = ctx.default_stream();
    // SAFETY: 本程序只嵌入上面这个模块，主机接口和设备入口来自同一个声明。
    let module = unsafe { kernels::load(&ctx)? };
    for n in [1000usize, 1024, 1025] {
        let a = (0..n).map(|i| i as f32).collect::<Vec<_>>();
        let b = (0..n).map(|i| (2 * i) as f32).collect::<Vec<_>>();
        let x = DeviceBuffer::from_host(&stream, &a)?;
        let y = DeviceBuffer::from_host(&stream, &b)?;
        let initial = vec![-1.0f32; n];
        let mut z = DeviceBuffer::from_host(&stream, &initial)?;
        let cfg = LaunchConfig::for_num_elems(n as u32);
        let (blocks, width) = (cfg.grid_dim.0, cfg.block_dim.0);
        let prepared = module.prepare_sum_pairs(LaunchConfig1D::new(blocks, width, 0))?;
        module.sum_pairs(&stream, &prepared, &x, &y, &mut z)?;
        let got = z.to_host_vec(&stream)?;
        for i in 0..n {
            assert_eq!(got[i], a[i] + b[i], "failed at i={i}");
        }
        println!(
            "PASS N={n} grid={blocks} block={width} calculated_extra={} checked={n} last={}",
            blocks as usize * width as usize - n,
            got[n - 1]
        );
        if n != 1025 {
            continue;
        }

        // 对照 1。四块只能覆盖下标 0..1023。内存访问仍然合法。
        let partial = module.prepare_sum_pairs(LaunchConfig1D::new(blocks - 1, width, 0))?;
        let mut partial_z = DeviceBuffer::from_host(&stream, &initial)?;
        module.sum_pairs(&stream, &partial, &x, &y, &mut partial_z)?;
        let partial_result = partial_z.to_host_vec(&stream)?;
        assert_eq!(&partial_result[..1024], &got[..1024]);
        assert_eq!(partial_result[1024], -1.0);
        println!("PASS grid=4 N=1025 prefix_ok=1024 c[1024]=-1 (untouched)");

        // 对照 2。复用正确的五块配置，但换成少一个元素的输入。
        // 只调用带 requires 的检查入口。错误必须由主机在提交前返回。
        let short_y = DeviceBuffer::from_host(&stream, &b[..1024])?;
        let mut guard_z = DeviceBuffer::from_host(&stream, &initial)?;
        let err = module
            .sum_pairs(&stream, &prepared, &x, &short_y, &mut guard_z)
            .unwrap_err();
        assert!(matches!(
            err,
            LaunchContractError::SizeRequirementViolated { .. }
        ));
        assert_eq!(guard_z.to_host_vec(&stream)?, initial);
        println!("PASS N=1025 b.len=1024 host rejected, output unchanged: {err}");
    }
    Ok(())
}
```

## runner

`cuda-rust-lab/Run-Lab.ps1`

用 PowerShell 7。运行前按本机环境准备 `CUDA_TOOLKIT_PATH` 或 `CUDA_PATH`、`LIBCLANG_PATH`、`LIBFFI_LIB_DIR`、`LIBFFI_BIN_DIR`，以及根仓库指定的 Rust、MSVC 和 CUDA 工具。下面保留了五组对照、测试筛选和恢复环境的步骤。路径读取改为使用环境变量。原始实机记录在 [evidence.md](evidence.md)。

```powershell
# 使用本机已有工具。环境变量仅在此脚本运行时生效。
[CmdletBinding()]
param([ValidateSet('bounds','vecadd','runtime','all','doctor','memcheck')][string]$Case = 'bounds')

$ErrorActionPreference = 'Stop'
$repo = Join-Path (Split-Path -Parent $PSScriptRoot) 'cuda-rust'
$oxide = Join-Path $repo 'cuda-oxide'
$cli = Join-Path $oxide 'target\debug\cargo-oxide.exe'
$backend = Join-Path $oxide 'crates\rustc-codegen-cuda\target\x86_64-pc-windows-msvc\release\rustc_codegen_cuda.dll'
$vars = @('CUDA_TOOLKIT_PATH','LIBCLANG_PATH','LIBFFI_LIB_DIR','LIBFFI_BIN_DIR','CARGO_BUILD_JOBS','RUSTUP_TOOLCHAIN','CUDA_OXIDE_BACKEND','RUSTC_BOOTSTRAP','CARGO_TERM_COLOR')
$before = @{}
foreach ($name in $vars) { $before[$name] = [Environment]::GetEnvironmentVariable($name, 'Process') }
function Invoke-LabStep([string]$Program, [string[]]$Arguments) {
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Program $Arguments failed (exit $LASTEXITCODE)" }
}
Push-Location -LiteralPath $repo
try {
    if (!$env:CUDA_TOOLKIT_PATH) { $env:CUDA_TOOLKIT_PATH = $env:CUDA_PATH }
    # LIBCLANG_PATH 使用当前 PowerShell 进程已配置的值。
    # LIBFFI_LIB_DIR 使用当前 PowerShell 进程已配置的值。
    # LIBFFI_BIN_DIR 使用当前 PowerShell 进程已配置的值。
    $env:CARGO_BUILD_JOBS = '6'
    $env:CARGO_TERM_COLOR = 'never'
    $env:CUDA_OXIDE_BACKEND = $null
    $env:RUSTC_BOOTSTRAP = $null
    if ($Case -in @('runtime','all')) {
        $env:RUSTUP_TOOLCHAIN = '1.98.0-x86_64-pc-windows-msvc'
        Invoke-LabStep cargo @('test','--locked','-p','cuda-core','--test','device_buffer','--','device_buffer_from_host_roundtrip','device_buffer_zeroed_initializes_with_zeros','zeroed_is_ready_before_cross_stream_readback','owned_wrapper_roundtrip_preserves_allocation_and_stream','device_buffer_supports_empty_allocations','--test-threads=1')
        Invoke-LabStep cargo @('test','--locked','-p','cuda-core','--test','shared_allocation','--','--test-threads=1')
        Invoke-LabStep cargo @('test','--locked','-p','cuda-async','--test','drop_in_flight','--','dropping_in_flight_future_returns_promptly_and_retires_owners','dropping_unpolled_future_submits_nothing','delivered_result_is_owned_by_the_caller','--test-threads=1')
    }
    if ($Case -ne 'runtime') {
        Set-Location -LiteralPath $oxide
        $env:RUSTUP_TOOLCHAIN = '1.99.1-x86_64-pc-windows-msvc'
        Invoke-LabStep cargo @('build','--locked','-p','cargo-oxide')
        if ($Case -eq 'doctor') { Invoke-LabStep $cli @('doctor') }
        if ($Case -in @('vecadd','all','memcheck') -or ($Case -eq 'bounds' -and !(Test-Path -LiteralPath $backend))) {
            Invoke-LabStep $cli @('run','vecadd')
        }
        if ($Case -eq 'all') {
            Invoke-LabStep $cli @('run','async_vecadd')
            Invoke-LabStep $cli @('run','cuda_module_contract')
        }
        if ($Case -in @('bounds','all','memcheck')) {
            if (!(Test-Path -LiteralPath $backend)) { throw "Missing backend at $backend" }
            $env:CUDA_OXIDE_BACKEND = $backend
            $env:RUSTC_BOOTSTRAP = '1'
            Set-Location -LiteralPath (Join-Path $PSScriptRoot 'bounds')
            Invoke-LabStep $cli @('run')
        }
        if ($Case -in @('all','memcheck')) {
            $checker = Join-Path $env:CUDA_TOOLKIT_PATH 'compute-sanitizer\compute-sanitizer.exe'
            $demo = Join-Path $oxide 'crates\rustc-codegen-cuda\examples\vecadd\target\release\vecadd.exe'
            $test = Join-Path $PSScriptRoot 'bounds\target\release\bounds_lab.exe'
            Invoke-LabStep $checker @('--tool','memcheck','--error-exitcode','1',$demo)
            Invoke-LabStep $checker @('--tool','memcheck','--error-exitcode','1',$test)
        }
    }
} finally {
    Pop-Location
    foreach ($name in $vars) { [Environment]::SetEnvironmentVariable($name, $before[$name], 'Process') }
}
```
