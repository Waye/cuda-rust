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
