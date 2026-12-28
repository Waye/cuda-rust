# pair-layout · 每行独立打包四位编码

这个教学库只处理原始编码。输入是逐行排列、每个值介于 0 和 15 的字节数组。它不做浮点量化。每个字节先放低四位，再放高四位。奇数列单独占用一个末尾字节，未用的高位必须为 0。行对齐是本模块的设计选择。

| 函数 | 约定 |
| --- | --- |
| `bytes_per_row(cols)` | 每行向上取整所占的字节数 |
| `storage_bytes(rows, cols)` | 总字节数，乘法溢出时返回 `None` |
| `pack_rows(data, rows, cols)` | 检查输入数量与值域，按行编码 |
| `unpack_rows(data, rows, cols)` | 检查长度、行末填充，恢复原值 |

在课程目录运行 `./learn module`。也可在这个目录直接运行下面的命令。

```sh
cargo test --locked --offline
cargo run --locked --offline
```

[集成测试](tests/layout.rs) 遍历每个可能的完整字节和 594 种形状，另测长度不匹配、非法编码、非零填充和尺寸乘法溢出。`src/lib.rs` 的示例也是可运行的测试。想亲手扩展它，回到[第 10 天](../days/10/README.md)。
