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
