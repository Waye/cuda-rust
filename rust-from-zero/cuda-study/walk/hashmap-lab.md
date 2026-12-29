# 为什么一次删除能让旧值重新出现

[思维导图](../map/README.md) · [v2 逐段读](others/hashmap_v2-2058.md) · [v3 逐段读](others/hashmap_v3-2065.md) · [验证范围](checks.md)

**先想一个可检查的要求。** 对同一个键发起一次 `try_insert`，如已经存在，应返回 false 且值不变。随后一次成功删除应该使它查不到。只做到“查一次能命中”，还允许表里有两个该键的副本。下面把这三种观察分开，进而检查 Rust 的原子包装、GPU 线程分工、数据结构和基准怎样互相制约。

Windows，RTX 5070 Laptop GPU，计算能力 12.0，Rust 1.99.1。两个示例分别通过原有 7 项库单测，程序内的 [v2 12 项](others/2059-main.rs.md)、[v3 15 项](others/2066-main.rs.md) 硬件检查也都通过。以下额外实验直接链接这两个示例构建的 release 库。仓库代码未改，结果只针对固定版本的示例和这些输入。

## 1　只靠单流顺序就能暴露的错误

每次启动只插一个键，容量为 128。键从 0 起，每次加 128。[乘法哈希](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L166-L183) 后低 7 位都是 0，探测的整块起点依次是 0、32、96、64。每个块 32 个位置，先插 32 个键，再插入键 4096、值 17。对照 v2 与 v3 时全部使用公开主机 API。

| 操作 | v2 仍然有效的 4096 | v3 仍然有效的 4096 | v3 的返回与观察 |
| --- | --- | --- | --- |
| 删掉另一个键 0 | 槽 32 存 17 | 槽 32 存 17 | 槽 0 是墓碑 |
| 尝试插入 4096 → 99 | 槽 32 存 17 | 槽 0 存 99、槽 32 存 17 | 意外报告新增，查询先读到 99 |
| 删除 4096 | 无 | 槽 32 存 17 | 报告成功，查询又得到 17 |
| 再删 4096 | 无 | 无 | 再次成功，此时才查不到 |

一次读取要把 `map.ctrl` 和 `map.slots` 的所有权交给 `peel_elem`，所以每个时刻由重新执行完全相同的前缀得到。每个前缀完成后先查值，随后同步并读取整张表。只把 FULL 且指纹吻合的槽算作有效。原来在墓碑下的过期载荷没有计入。v2 的逐线程与 warp 查询始终相同，v3 的逐线程、16 和 32 线程查询也始终相同。

**为什么 v3 新增了这个行为？** [第一遍](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L863-L892) 检查一个块内的同键，记住第一处 DELETED。[接下来](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L894-L912) 立刻尝试回收。此时只读过第一块，尚未进入存有 4096 的第二块。[回收函数](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L767-L807) 保证同一字节的独占，成功就返回。[第二遍复查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L914-L966) 在这条路径根本没有执行。[删除](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L660-L699) 只改首次命中的控制字节，后面的原槽于是重新可见。[文件开头](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L30-L39) 描述先找到 EMPTY 才回收，这与当前实现的决定点不同。

| 在目标键前先放几个键 | 目标键 | 最初所在槽 | v3 删除 0 再 try_insert 后的有效槽和值 | 删一次后的查询 |
| ---: | ---: | ---: | --- | --- |
| 15 | 1920 | 15 | 15 → 17 | MISS |
| 16 | 2048 | 16 | 16 → 17 | MISS |
| 31 | 3968 | 31 | 31 → 17 | MISS |
| 32 | 4096 | 32 | 0 → 99、32 → 17 | 17 |
| 33 | 4224 | 33 | 0 → 99、33 → 17 | 17 |
| 63 | 8064 | 63 | 0 → 99、63 → 17 | 17 |
| 64 | 8192 | 96 | 0 → 99、96 → 17 | 17 |
| 65 | 8320 | 97 | 0 → 99、97 → 17 | 17 |

两个版本 × 8 档距离 × 是否删除 0 × 4 个前缀，共 128 种状态。两次普通进程、一次 memcheck，以及下面脚本的另两次独立运行，状态逐项一致。前方不删 0 时两版均符合预期。删了 0 但目标尚在第一块时，v3 能在第一遍找到它。跨到第二块才出现副本。这个结果不需要推断 warp 调度。

**怎样设计回归测试？** 先固定“前块有墓碑，后块有活键”这个边界。期望 try_insert 返回 false、原值不变、有效槽恰有一个，删除一次后查不到。若调整算法，顺序版本要把“有可回收的位置”与“已证明没有同键”分开，在到达可靠终点前只记录候选。并发版本还要处理候选失效、其他线程正在发布与全表无 EMPTY 的进度问题。此处没有修改示例或声称给出了完整并发修复。

## 2　为什么同一槽上的 CAS 仍会漏掉重复键

每批有 4096 个键，每个键提交 8 次，输入值用原下标，以便读回时能验证来自哪个线程。每轮都新建 131072 槽的表。只计两个原始进程，各 32 轮。再用附录脚本跑出的对照单独列出，避免把样本数混在一起。

| 路径 | 输入安排 | 第一次出现副本的轮数 / 32 | 第二次 / 32 | 两次有效槽范围 | 单键最多几份 |
| --- | --- | ---: | ---: | ---: | ---: |
| v2 B | 同组相邻 | 0 | 0 | 4096 | 1 |
| v2 B | 跨组间隔 | 18 | 32 | 4096 – 11002 | 4 |
| v2 B | 分批 | 0 | 0 | 4096 | 1 |
| v2 A | 同组相邻 | 32 | 32 | 32768 | 8 |
| v2 A | 跨组间隔 | 32 | 32 | 32768 | 8 |
| v2 A | 分批 | 0 | 0 | 4096 | 1 |
| v3 | 同组相邻 | 0 | 0 | 4096 | 1 |
| v3 | 跨组间隔 | 0 | 0 | 4096 | 1 |
| v3 | 分批 | 0 | 0 | 4096 | 1 |

同组相邻表示连续 8 个相同键，共享一个 warp。跨组间隔表示先完整列出 4096 个键，再重复整段直到 8 份，同键肯定分到不同 warp。分批则将同一段分 8 次依次调用。每轮 4096 个原键都查得到，读回时所有 FULL 的值和键均能对应到原输入的 FRESH 记录，FRESH 数等于实际占用数。memcheck 另以每格 2 轮重跑，两版均报告 0 errors。内存地址都可以合法，表的语义仍然可能出错。

1. 线程甲在 [第一次扫描](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L367-L390) 没看到键 K。
2. 线程乙已经抢到槽 s，并在甲第二次读取这个控制字之前发布了 K。
3. 甲在 [第二次扫描](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L392-L427) 只对 EMPTY 发起比较交换，因此绕开已为 FULL 的 s。在 s+1 上成功写入同一个 K。这个例子里，两次成功的 CAS 操作在不同位置。
4. v3 在 [第二遍](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L914-L954) 同时检查新出现的 FULL 与旧 EMPTY。对于这组无墓碑数据，两个进程的 64 轮跨组实验未发现副本。存在墓碑时，仍要另查上面的提前返回。

这是一个与实测相符的合法执行顺序，实验读取的是最终状态，未追踪实际调度到哪一条指令。v2 协议 A 在 [注释](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L438-L469) 已明确允许同批多副本。v2 协议 B 的 [描述](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L25-L30) 声称同键总能在 CAS 失败路径看到对方，实测足以否定这条无条件保证。另两次用附录脚本重跑，v2 B 的跨组副本各为 32/32，v3 相同组各为 0/32。次数随时序变化，不能当成故障概率。

<details>
<summary>查看两个原始进程逐轮结果，每项为物理有效槽总数</summary>

**v2 B · 同组相邻**

第 1 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

第 2 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

**v2 B · 跨组间隔**

第 1 次　4115、4100、4096、4096、11002、4915、4103、4097、4096、4098、4097、4098、4098、4096、4096、4096、4096、4734、4096、4116、4096、4134、4131、4099、4170、4096、4096、4096、4096、4116、4100、4096

第 2 次　4180、4213、4316、4214、4230、4309、4207、4263、4199、4308、4268、4323、4319、4345、4351、4287、4221、4312、4315、4224、4261、4239、4260、4364、4463、4376、4247、4242、4292、4232、4222、4271

**v2 B · 分批**

第 1 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

第 2 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

**v2 A · 同组相邻**

第 1 次　32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768

第 2 次　32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768

**v2 A · 跨组间隔**

第 1 次　32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768

第 2 次　32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768、32768

**v2 A · 分批**

第 1 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

第 2 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

**v3 · 同组相邻**

第 1 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

第 2 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

**v3 · 跨组间隔**

第 1 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

第 2 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

**v3 · 分批**

第 1 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

第 2 次　4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096、4096

</details>

## 3　重复率和同一 warp 的重复率有何区别

[match_any](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L283-L336) 只在 32 个 lane 内选出每键最高位置的代表。固定输入总数 262144、容量 524288，每轮每个键恰好重复 R 次，值也用这个键。分散版重复完整序列，成组版连续重复一个键再换下一个，输入多重集合相同。分散时即便 R=128，一个 warp 也看不到另一个同键。成组时 R=128，仍需四个 warp 各自提交一次。

| R | 排列 | 按输入计算的代表数 | 普通插入 Mops/s | 分组插入 Mops/s | 后者除以前者 |
| ---: | --- | ---: | ---: | ---: | ---: |
| 1 | 无重复 | 262144 | 2072.5 | 2056.8 | 0.992 |
| 2 | 分散 | 262144 | 3331.2 | 3273.8 | 0.983 |
| 2 | 成组 | 131072 | 3418.1 | 3933.2 | 1.151 |
| 8 | 分散 | 262144 | 5004.7 | 4827.3 | 0.965 |
| 8 | 成组 | 32768 | 4649.6 | 5658.1 | 1.217 |
| 32 | 分散 | 262144 | 5320.6 | 5223.5 | 0.982 |
| 32 | 成组 | 8192 | 5223.3 | 6509.9 | 1.246 |
| 128 | 分散 | 262144 | 4998.9 | 4882.6 | 0.977 |
| 128 | 成组 | 8192 | 5203.6 | 6478.5 | 1.245 |

同流事件包围 10 次清表和内核启动。每个进程每组前 3 个样本预热，之后保留 7 个。轮换两种内核的测试次序。表中为两个进程共 14 个样本的中位数。每个样本在计时后核对最后一次的全部键值与 FULL 数。代表数由主机按输入每 32 项去重得到，未读取硬件计数器。未固定功耗和频率，接近 1 的小差异不宜推广。这里的单线程查询指每个键交给一个 GPU 线程，整个 GPU 仍在并行。

[仓库的基准](others/2064-bench.rs.md) 还有一个值得注意的细节。[先四舍五入，再整除，再用首键补齐](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/bin/bench.rs#L532-L550) 在重复率 90% 一列有 104858 个键，1048576 ÷ 104858 的整数商为 9，余下 104854 个全是首键。99% 一列也会补 10462 个。相较之下，这里的 R 都整除输入长度，避免那个额外热点。

## 4　类型包装的代价要重新核对生成物

[v2 的注释](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L846-L865) 提到四次额外 call.uni。当前编译的两个 warp 入口各有两处 vote.sync、两处 shfl.sync、零处 call.uni。去掉注释、空白行，统一参数符号前缀和基本块标签中的函数号后，两个 PTX 正文相同。工具链改变后，旧注释里的 12% 到 17% 不能直接套用。v3 的 16 线程查询静态出现四处 vote.sync 与四处 shfl.sync，32 线程查询各两处。指令位置数不等于每次实际执行次数。

| 版本 | 输入 | 实现 | 50% | 75% | 90% |
| --- | --- | --- | ---: | ---: | ---: |
| v2 | 互异写入 | GPU Protocol B | 2306.6 | 2280.4 | 2233.7 |
| v2 | 互异写入 | GPU Protocol A | 2174.6 | 2134.4 | 2105.2 |
| v2 | 互异写入 | CPU hashbrown (1 thread) | 93.6 | 120.6 | 64.3 |
| v2 | 全中 | GPU single-thread | 9056.9 | 7640.8 | 7049.4 |
| v2 | 全中 | GPU warp-cooperative | 2031.9 | 1993.3 | 1976.7 |
| v2 | 全中 | GPU warp-typed (CG API) | 2031.7 | 1992.9 | 1975.7 |
| v2 | 全中 | CPU hashbrown (rayon) | 1253.6 | 1437.0 | 1236.9 |
| v2 | 全失 | GPU single-thread | 4613.9 | 4583.9 | 4312.3 |
| v2 | 全失 | GPU warp-cooperative | 2524.2 | 2419.2 | 2322.6 |
| v2 | 全失 | GPU warp-typed (CG API) | 2518.2 | 2425.2 | 2323.5 |
| v2 | 全失 | CPU hashbrown (rayon) | 1696.5 | 1206.0 | 2242.6 |
| v3 | 互异写入 | GPU | 2128.8 | 2109.6 | 2091.2 |
| v3 | 互异写入 | GPU dedup (no dups) | 2098.6 | 2080.6 | 2067.1 |
| v3 | 互异写入 | CPU hashbrown (1 thread) | 107.2 | 90.9 | 84.4 |
| v3 | 全中 | GPU single-thread | 9121.5 | 7674.5 | 7044.4 |
| v3 | 全中 | GPU tile_32 (1 key/warp) | 2028.3 | 1995.7 | 1974.1 |
| v3 | 全中 | GPU tile_16 (2 keys/warp) | 2903.5 | 2658.8 | 2570.0 |
| v3 | 全中 | CPU hashbrown (rayon) | 1035.7 | 1577.0 | 1412.5 |
| v3 | 全失 | GPU single-thread | 4626.0 | 4614.7 | 4347.7 |
| v3 | 全失 | GPU tile_32 (1 key/warp) | 2500.1 | 2408.6 | 2308.5 |
| v3 | 全失 | GPU tile_16 (2 keys/warp) | 2932.4 | 2607.7 | 2432.9 |
| v3 | 全失 | CPU hashbrown (rayon) | 1570.7 | 1486.5 | 2162.0 |

| 版本 | 输入 | 实现 | 重复 50% | 重复 90% | 重复 99% |
| --- | --- | --- | ---: | ---: | ---: |
| v3 | 重复写入 | GPU naive insert | 2620.7 | 2794.5 | 548.4 |
| v3 | 重复写入 | GPU dedup (match_any) | 3270.4 | 6807.7 | 8214.8 |

单位为百万输入每秒。采用[原 v2](others/2057-bench.rs.md)和[原 v3](others/2064-bench.rs.md)各跑五个进程，对每个进程报告的数取中位数。每个进程 3 轮预热、10 轮计时。基准 GPU 端没有计入传输，插入含两次 memset，CPU 为串行插入和 24 线程 rayon 查询。装载率是 GPU 表的输入口径。数字只用来比较这台机器和这类工作集。CPU 表由 hashbrown 自己选择容量，应用层端到端速度还要重测。

本次 75% 全命中样本里，v3 的 16 线程组快于 32 线程组，每键一线程又快于两者。一个可检验的解释是探测较短时，每个键都调动整组执行投票与广播，减少了同时推进的独立查询。若要分离这个因素，还应改变键分布、记录探测长度和实际内存事务，单靠吞吐表不能确定哪种成本占主导。

## 复现

在 cuda-oxide 目录先运行默认程序。下面使用 Windows PowerShell 7，已配置该工作区的工具链和 CUDA 构建环境。实际用 `cargo-oxide.exe run` 生成的 .ptx 目标为 sm_120a，版本 8.7。v2 另一次单独 build 未指定架构时，生成的 .ptx 为 sm_80、版本 7.0，因此这里以 run 产生的文件为准。

```powershell
$oxide = (Get-Location).Path
foreach ($v in 2,3) {
    .\target\debug\cargo-oxide.exe run "hashmap_v$v"
    if ($LASTEXITCODE) {throw 'example failed'}
}
```

在单独的实验目录保存下方三个文件，保持文件名。脚本从现有 release 产物链接出普通主机驱动，两个程序调用的内核来自示例的嵌入模块。脚本会在该实验目录创建可执行文件和结果文件，使用新的空目录。

```powershell
.\hm-run.ps1 -OxideRoot $oxide
foreach ($v in 2,3) {
    compute-sanitizer --tool memcheck --error-exitcode 88 ".\hm$v.exe" 2
    if ($LASTEXITCODE) {throw 'memcheck failed'}
}
```

<details>
<summary>hm-run.ps1</summary>

```powershell
param([Parameter(Mandatory=$true)][string]$OxideRoot)
$ErrorActionPreference = 'Stop'
$examples = Join-Path (Resolve-Path -LiteralPath $OxideRoot).Path 'crates/rustc-codegen-cuda/examples'
function Build-MapExperiment([int]$version, [string]$name, [string]$target) {
    $deps = Join-Path $examples "hashmap_v$version/target/release/deps"
    $maps = @(Get-ChildItem -LiteralPath $deps -Filter "libhashmap_v$version-*.rlib")
    if ($maps.Count -ne 1) {throw 'Use a fresh example target with one release library'}
    $cores = @(Get-ChildItem -LiteralPath $deps -Filter 'libcuda_core-*.rlib')
    foreach ($core in $cores) {
        $a = @('+1.99.1','--edition=2024','-O','--cfg',"v$version",'-L',"dependency=$deps",
          '--extern',"map=$($maps[0].FullName)",'--extern',"cuda_core=$($core.FullName)",
          '-o',"$target.exe","$name.rs")
        $log = & rustc @a 2>&1
        if ($LASTEXITCODE -eq 0) {return}
    }
    $log
    throw "Cannot match release libraries for $name"
}
Push-Location $PSScriptRoot
try {
    foreach ($v in 2,3) {
        Build-MapExperiment $v 'hm' "hm$v"
        foreach ($r in 1,2) {
            & ".\hm$v.exe" 32 > "hm$v-$r.txt"
            if ($LASTEXITCODE) {throw "hm$v run $r"}
        }
    }
    Build-MapExperiment 3 'hm_locality' 'hm_locality'
    foreach ($r in 1,2) {
        & .\hm_locality.exe > "local-$r.txt"
        if ($LASTEXITCODE) {throw "local run $r"}
    }
} finally { Pop-Location }
```

</details>

<details>
<summary>hm.rs</summary>

```rust
use cuda_core::{CudaContext, CudaStream};
use map::*;
use std::{collections::HashMap, sync::Arc};
type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

fn entries(map: GpuSwissMap, stream: &Arc<CudaStream>) -> Result<Vec<(usize,u32,u32)>> {
    stream.synchronize()?;
    let tags = map.ctrl.peel_elem::<u32>().to_host_vec(stream)?;
    let slots = map.slots.peel_elem::<u64>().to_host_vec(stream)?;
    let mut live = vec![];
    for (i,p) in slots.into_iter().enumerate() {
        let tag=get_tag(tags[i/GROUP],i%GROUP);
        if tag==DELETED_TAG {continue}
        if tag==EMPTY_TAG {assert_eq!(p,EMPTY_SLOT); continue}
        let k=unpack_key(p);
        assert_ne!(k,FORBIDDEN_KEY);
        assert_eq!(tag,h2_from_hash(hash_u32(k)));
        live.push((i,k,unpack_value(p)));
    }
    Ok(live)
}

fn main() -> Result<()> {
    let ctx = CudaContext::new(0)?;
    let s = ctx.default_stream();
    let m = kernels::load(&ctx)?;
    println!("device {:?} {:?}",ctx.device_name()?,ctx.compute_capability()?);
    let batches = std::env::args().nth(1).unwrap_or("16".into()).parse::<usize>()?;
    for protocol in ["B", "A"] {
        #[cfg(v3)] if protocol=="A" {continue}
        for pattern in ["same_warp","across_warps","separate"] {
            let n=4096usize;
            let reps=8;
            let keys:Vec<_>=(0..n*reps).map(|i|if pattern=="same_warp" {i/reps} else {i%n}).map(|i|i as u32).collect();
            let vals:Vec<_>=(0..keys.len() as u32).collect();
            for iteration in 0..batches {
                let a=GpuSwissMap::new(1<<17,&s)?;
                let mut flags=vec![];
                let step=if pattern=="separate"{n}else{keys.len()};
                for (ks,vs) in keys.chunks(step).zip(vals.chunks(step)) {
                    #[cfg(v2)] if protocol=="A" {flags.extend(a.try_insert_bulk_proto_a(ks,vs,&m,&s)?);continue}
                    flags.extend(a.try_insert_bulk(ks,vs,&m,&s)?);
                }
                let fresh=flags.iter().filter(|&&b|b).count();
                let query:Vec<u32>=(0..n as u32).collect();
                let found=a.find_bulk(&query,&m,&s)?;
                assert!(found.iter().enumerate().all(|(k,&v)|v!=MISS && keys[v as usize]==k as u32));
                let live=entries(a,&s)?;
                let mut h=HashMap::new();
                for &(_,k,v) in &live {
                    assert!(flags[v as usize]);
                    assert_eq!(keys[v as usize],k);
                    *h.entry(k).or_insert(0usize)+=1;
                }
                assert_eq!(h.len(),n);
                assert_eq!(fresh,live.len());
                let dups=h.values().filter(|&&x|x>1).count();
                println!("dup {protocol} {pattern} {iteration} {fresh} {} {} {dups} {}",live.len(),h.len(),h.values().max().unwrap());
            }
        }
    }
    for prior in [15usize,16,31,32,33,63,64,65] {
        for deleted in [false,true] {
            for step in 0..4 {
                let a=GpuSwissMap::new(128,&s)?;
                let k=(prior*128) as u32;
                for i in 0..prior as u32 {
                    a.insert_bulk(&[i*128],&[1000+i],&m,&s)?;
                }
                a.insert_bulk(&[k],&[17],&m,&s)?;
                if deleted {
                    assert_eq!(a.delete_bulk(&[0],&m,&s)?,vec![true]);
                }
                let mut fresh=2;
                if step>=1 {fresh=a.try_insert_bulk(&[k],&[99],&m,&s)?[0] as i32}
                let mut erased=2;
                if step>=2 {erased=a.delete_bulk(&[k],&m,&s)?[0] as i32}
                if step>=3 {erased=a.delete_bulk(&[k],&m,&s)?[0] as i32}
                let v=a.find_bulk(&[k],&m,&s)?[0];
                #[cfg(v2)] assert_eq!(a.find_bulk_warp(&[k],&m,&s)?,vec![v]);
                #[cfg(v3)] {
                    assert_eq!(a.find_bulk_tile_32(&[k],&m,&s)?,vec![v]);
                    assert_eq!(a.find_bulk_tile_16(&[k],&m,&s)?,vec![v]);
                }
                let live=entries(a,&s)?;
                let positions=live.iter().filter(|e|e.1==k).map(|e|format!("{}={}",e.0,e.2)).collect::<Vec<_>>().join(",");
                println!("tomb {prior} {} {step} {fresh} {erased} {v} {} [{positions}]",deleted as i32,live.len());
            }
        }
    }
    Ok(())
}
```

</details>

<details>
<summary>hm_locality.rs</summary>

```rust
use cuda_core::{CudaContext,DeviceBuffer,LaunchConfig};
use map::*;
type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;
fn main()->Result<()> {
    let ctx=CudaContext::new(0)?;
    let stream=ctx.default_stream();
    let module=kernels::load(&ctx)?;
    const N:usize=1<<18;
    const CAP:usize=1<<19;
    let cfg=LaunchConfig::for_num_elems(N as u32);
    for reps in [1,2,8,32,128] {
        let n=N/reps;
        let query:Vec<u32>=(0..n as u32).collect();
        for clustered in [false,true] {
            if reps==1 && clustered { continue }
            let ks:Vec<u32>=(0..N).map(|i|if clustered{i/reps}else{i%n}).map(|x|x as u32).collect();
            let leaders:usize=ks.chunks_exact(32).map(|x|x.iter().collect::<std::collections::HashSet<_>>().len()).sum();
            let k=DeviceBuffer::from_host(&stream,&ks)?;
            let v=DeviceBuffer::from_host(&stream,&ks)?;
            for t in 0..10 {
                for dedup in [t%2==0,t%2!=0] {
                    let map=GpuSwissMap::new(CAP,&stream)?;
                    let start=stream.record_event(Some(cuda_core::sys::CUevent_flags_enum_CU_EVENT_DEFAULT))?;
                    // Same stream, initialized table, one key/value pair per thread.
                    // Each pass resets both complete buffers inside its timing region.
                    for _ in 0..10 {
                        unsafe{
                            cuda_core::memory::memset_d8_async(map.ctrl.cu_deviceptr(),255,map.ctrl.num_bytes(),stream.cu_stream())?;
                            cuda_core::memory::memset_d8_async(map.slots.cu_deviceptr(),255,map.slots.num_bytes(),stream.cu_stream())?;
                            if dedup {
                                module.insert_kernel_dedup(&stream,cfg,&map.ctrl,&map.slots,&k,&v)?;
                            } else {
                                module.insert_kernel(&stream,cfg,&map.ctrl,&map.slots,&k,&v)?;
                            }
                        }
                    }
                    let end=stream.record_event(Some(cuda_core::sys::CUevent_flags_enum_CU_EVENT_DEFAULT))?;
                    let ms=start.elapsed_ms(&end)? as f64 / 10.;
                    assert_eq!(map.find_bulk(&query,&module,&stream)?,query);
                    stream.synchronize()?;
                    let tags=map.ctrl.peel_elem::<u32>().to_host_vec(&stream)?;
                    let occupied:usize=tags.iter().map(|&x|x.to_le_bytes().iter().filter(|&&t|t<=127).count()).sum();
                    assert_eq!(occupied,n);
                    if t>=3 {
                        println!("{reps} {} {} {t} {leaders} {occupied} {ms:.8} {:.5}",clustered as i32,dedup as i32,N as f64/ms/1000.);
                    }
                }
            }
        }
    }
    Ok(())
}
```

</details>

最后回到 cuda-oxide 执行原有测试与性能对比。性能不规定必须复现某个数值。

```powershell
foreach ($v in 2,3) {
    $dir = "crates/rustc-codegen-cuda/examples/hashmap_v$v"
    cargo +1.99.1 test --manifest-path "$dir/Cargo.toml" --locked --offline --lib --release
    .\target\debug\cargo-oxide.exe run "hashmap_v$v" --bin bench
    foreach ($r in 2,3,4,5) { & "$dir/target/release/bench.exe" }
    Get-FileHash "$dir/hashmap_v$v.ptx" -Algorithm SHA256
}
```

本次两版 run 生成的 PTX 在各自换用 bench 前后摘要相同。工具链或源路径不同可能使文件字节变化。这两个值仅标识本次观察的文件。

- v2 `9c7ae65dee5ccef6b87dc1fb437ec8ceb3c1451ed2a053ed085cf2cda9e6c273`
- v3 `0f958c76306e59364833eb295720d41462049bb9f52a5304f2d86bfaaed6c690`
