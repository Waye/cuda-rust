# 下标 37 的值从哪来？从四元素窗口读到字节码与 GPU

[导图](../map/README.md) · [前一组跨库实验](tilelib-lab.md) · [下载本组 8 个源文件](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-sources.zip) · [复现入口](#replay)

在上一组实验里，`warp_sum` 一次只取一个数。现在把真实的 Rust 形参换成 `&mut [f32; 4]`，再用 cuTile Rust 调用它。把输入位置当作值，位置从 0 数起。同一输出下标 37，经过窗口内反转得到 **38**，只做跨 lane 交换得到 **45**，先反转再交换得到 **46**。先在图上算一遍，再向下查哪个函数决定了这个行为。

[![输入和三种取值路径](../map/window.svg)](../map/window.svg)

<a id="w0"></a>

## 01　先把窗口分完

N 是一块 Tile 里的元素数，F 是每位参与者负责的连续元素数。一次逻辑调用有 P 位参与者，普通模式 P=1，warp 模式 P=32。N=256、F=4 时，分别需要 64 次和 2 次逻辑调用。

Rust 签名有信息传给了宏，也有信息留到布局阶段。N=66、F=4、无同步的导出能展开，却不能无余数地分配。

[`expand_tile_export`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L406-L688) · [`validate`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L488-L606) · [`fragmap`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L185-L216)

**怎样从一次成功往外推。** 取真实过程宏 `rev4` 返回的 JSON，以它的一个 InOut 参数为模板，改变 N=1…512、F=1…8、同步为普通或 warp。每组分别走描述验证和完整的 `describe::library`。若库构造成功，再对生成的形状和步幅枚举全部三维坐标，要求每个逻辑位置恰好出现一次。这个部分没有对 8,192 个签名各调用一次过程宏，也没有尝试编译每一种 GPU 形状。

| F | 普通通过 | 普通在映射拒绝 | warp 通过 | warp 在描述拒绝 |
| ---: | ---: | ---: | ---: | ---: |
| 1 | 512 | 0 | 16 | 496 |
| 2 | 256 | 256 | 8 | 504 |
| 3 | 170 | 342 | 5 | 507 |
| 4 | 128 | 384 | 4 | 508 |
| 5 | 102 | 410 | 3 | 509 |
| 6 | 85 | 427 | 2 | 510 |
| 7 | 73 | 439 | 2 | 510 |
| 8 | 64 | 448 | 2 | 510 |

- **4,054 组**在描述验证就因 warp 不能分成整组而失败。
- **2,706 组**通过描述验证，在普通布局计算时因 N 不能被 F 整除而失败。具体的 `#[tile_export(tile_shape = 66)]` 也通过了真正的过程宏，错误发生在 `describe::export` 下的 `fragmap`。
- **1,432 组**通过并覆盖全部不同下标。针对此模板，判定公式与 `N % (P*F) == 0` 的结果逐项一致。

可以独立复核计数。每个 F，普通模式可选长度的个数为 ⌊512/F⌋，warp 模式为 ⌊512/(32F)⌋。这里已经固定其余条件，例如参数非空、各自有相同 F、可写项连续。若改签名，把返回标量隐含的尾槽跟四元素窗口放在同一份声明中，F 本身就会不同。

<a id="w1"></a>

## 02　拆开位置 37

在 256 项里划出两组，每组 32 条 lane，每条 4 项。把目标 i 依次按 128 和 4 拆开就得到三个坐标。换回下标时，三个坐标分别乘以 128、4、1 再相加。

逻辑组与实际占用的物理 warp 数是不同问题。这里按核函数承诺的参与关系解释结果，无法仅凭映射推断调度时刻。

[`warp_footprints`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L528-L538) · [`build`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L99-L173) · [`verify_fragment`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L311-L396)

| 设备函数 | 普通 Rust 函数看见的参数 | 逻辑 tile | 实现的 fragmap | 物理参数 |
| --- | --- | --- | --- | --- |
| reverse4 | `x: &mut [f32; 4]` | 256 项 | `(64,1,4):(4,0,1)` | `ptr` |
| peer4 | `x: &mut [f32; 4], y: &[f32; 4]` | 各 256 项 | `(2,32,4):(128,4,1)` | `ptr, ptr` |
| echo16 | `x: bf16` 与一个标量返回值 | 128 项 | `(128,1,1):(1,0,0)` | `i16, ptr` |

以 peer4 为例，参与者能在自己的窗口内访问 `x[0]` 到 `x[3]`。这是指针到达以后用的 `(4):(1)`。把每个逻辑组、每条 lane 和每个窗口内的槽映射回 256 项中的位置，用的是另一张表 `(2,32,4):(128,4,1)`。本例两张表的最后步幅碰巧都是 1。它们回答的问题并不相同。

<a id="w2"></a>

## 03　找到输入来自哪条 lane

固定输出的槽号 k。peer4 为四个槽各选不同的异或距离 1、2、4、16。槽 1 用 2，所以 lane 9 从 9 XOR 2 = 11 取回同一槽的输入，即第 45 项。若先将每个窗口反转，槽 1 取自原槽 2，来源变成第 46 项。

第一轮令输入等于下标，第二个加数为 0，所以输出就是来源下标。第二轮更换数据并加偏置，验证结果并非以编号代替了实际值。

[`shuffle_xor_f32_sync`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-device/src/warp.rs#L395-L398) · [`warp_footprints`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L528-L538) · [`abi_params`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L626-L641)

设 `i = 128g + 4l + k`。槽 0、1、2、3 分别选距离 1、2、4、16。令 `q = l XOR distance[k]`。用同一块输入做三份输出。第一份取 `x[128g + 4l + (3-k)]`，第二份取 `x[128g + 4q + k] + y[i]`，第三份取 `x[128g + 4q + (3-k)] + y[i]`。同组交换不会把 127 和 128 两侧的位置混到一起。

| i | 窗口内反转 | 跨 lane | 先反转再交换 |
| ---: | ---: | ---: | ---: |
| 0 | 3 | 4 | 7 |
| 1 | 2 | 9 | 10 |
| 2 | 1 | 18 | 17 |
| 3 | 0 | 67 | 64 |
| 37 | 38 | 45 | 46 |
| 127 | 124 | 63 | 60 |
| 128 | 131 | 132 | 135 |
| 173 | 174 | 165 | 166 |
| 255 | 252 | 191 | 188 |

第一轮全部 256 个位置的回读都随离线导图保存。进“跨层路线 → 四元素窗口 → 异或交换”，拖动输出下标可查。每轮实际处理 17 块，每块 256 项，三份结果，两轮合计 **26,112**。第二轮输入用 `((71*i+1)%997) − 499`，偏置用 `(i%17)/4`，二者在 f32 下都能精确表达。用整数位比较。所有位置差异为零。Compute Sanitizer memcheck 另跑一次，报告 0 errors。

<a id="w3"></a>

## 04　检查实际地址

将 lane 步幅改为 0，第二轴仍有 32 个坐标。每条 lane 都映到同样的四个格子。两个组共枚举 256 次，却只触达 8 个位置。

当前 verify_fragment 验证形状乘积和参与者数量。此处在 CPU 上人为更改布局，未向 GPU 提交错误映射，不能据此推断汇编器会接受它。

[`verify`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L51-L89) · [`verify_parameters`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L230-L305) · [`verify_fragment`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/verify.rs#L311-L396)

这里直接改写内存中的 Library 对象。每行都能通过当前 Rust 验证器，也都能写成 13.5 的实现字节码。下表的“代入 N”来自独立坐标枚举器。符号形式在验证器中做覆盖检查使用的固定样本仍是 64 × 4 = 256。

| 对照 | 代入 N | 坐标数 | 合法且不同的下标数 | 越界次数 | 实现字节 |
| --- | ---: | ---: | ---: | ---: | ---: |
| regular | 256 | 256 | 256 | 0 | 218 |
| zero | 256 | 256 | 8 | 0 | 218 |
| gap | 256 | 256 | 128 | 64 | 218 |
| bound | 512 | 512 | 512 | 0 | 243 |
| remainder | 300 | 256 | 256 | 0 | 243 |
| probe | 256 | 256 | 256 | 0 | 239 |
| aliasing_probe | 512 | 256 | 256 | 0 | 239 |

1. regular、zero、gap 的 lane 步幅分别为 4、0、8。最后一种中，第一组部分位置与第二组重叠，第二组还会计算出超出整个 tile 的位置。
2. bound、remainder 用相同的符号映射 `N / 128`。代入 512 正好四组。代入 300 只够两整组，余下 44 项。调用方还要验证最终的 N 是否适用。
3. probe、aliasing_probe 将第一轴硬写为 2。探测时 N=256，大小正好吻合。代入 N=512，整整一半的位置没有被覆盖。这是仅测一个形状无法保证所有实参的最小例子之一。

**工程取舍**　标准构造器使用固定的连续步幅。若要支持外部手写布局，调试版本可以在绑定后枚举有效地址并检查重复与遗漏。最直接的做法需要与元素数成正比的时间和记录空间，宜限制检查规模。动态调用仍要在选择实现时约束形状。设备端的内存检查只能约束确实执行的访问，逻辑漏项要另外比对。

<a id="w4"></a>

## 05　从文件找到布局

跟踪一份实际的 569 字节实现描述。函数表把 peer4_impl 指向类型 6，它有两个类型 5 的片段，结果数为 0。展开类型 5 才能看到每次参与处理四项以及跨线程排列。

访问方式另存在参数字典，两项可以共用类型却分别为 inout、in。声明表中的一个逻辑结果在实现里由第一个指针带回。

[`varint`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L60-L72) · [`write_type`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L293-L360) · [`declaration_signature`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L362-L370) · [`implementation_signature`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L372-L380) · [`write_implementation`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L399-L455) · [`write_module`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L506-L530)

本机编译出 3,132 字节的 LTOIR，接口 288 字节，实现 569 字节，合成库 4,133 字节。表里每格依次给出 **节编号 / 节头偏移 / 载荷偏移 / 载荷长度 / 载荷首项计数**，偏移和长度均为十进制字节数。两份文件的最后一个字节都为 00。

| 组成 | 接口 | 实现 |
| --- | --- | --- |
| 函数表 | 2 / 12 / 16 / 64 / 3 | 2 / 12 / 16 / 80 / 3 |
| 调试表 | 3 / 80 / 88 / 57 / 3 | 3 / 96 / 104 / 57 / 3 |
| 类型表 | 5 / 145 / 148 / 73 / 7 | 5 / 161 / 168 / 270 / 9 |
| 字符串表 | 1 / 221 / 224 / 63 / 4 | 1 / 438 / 444 / 124 / 9 |

接口的函数类型 5 为 `10 02 04 04 01 04`，两个类型 4 的参数，一个类型 4 的结果。实现里的编号独立，不能跨文件共用。下面只追踪实现。偏移以文件开头为 0，列出首尾两个位置。

| 偏移 | 含义 | 原始字节 | 解读 |
| --- | --- | --- | --- |
| 0–11 | 文件头 | `7F 54 69 6C 65 49 52 00 0D 05 01 00` | 8 字节魔数、13.5、预览标签。类型表与字符串表在文件后半段。 |
| 46–54 | 函数记录前九字节 | `05 06 05 02 84 02 05 06 06` | 字符串 5、类型 6、标志 5、调试号 2。84 02 解为 260，即访问属性与 warp 同步。后面依次引用实现名 5、目标名 6、类型 6。 |
| 55–71 | 参数权限与同步 | `02 0A 01 02 DF 01 02 0A 01 02 DF 01 00 01 01 00 00` | 两个权限字典分别以 02 与 00 收尾，表示 inout 与 in。之后 01 是 warp，末尾 01 00 00 表示一个空区域和零体长。 |
| 374–378 | 类型 6 · 函数 | `10 02 05 05 00` | 10 是函数标签，02 是两个输入，05 05 复用类型 5，00 表示没有原生返回值。 |
| 319–337 | 类型 5 · 局部片段 | `D2 01 D8 01 01 D1 01 08 01 04 00 00 00 00 00 00 00 04 00` | D2 01 是片段标签。13.5 既有符号常数 4，也有一个固定宽度的 i64 值 4。04 是元素类型编号，00 为局部存储。 |
| 338–347 | 内存布局 | `D9 01 01 D1 01 08 01 D1 01 02` | D9 01 后跟两组元组。01 表示一项，D1 01 后的 08 和 02 作 zigzag 解码得到 4 和 1，故为 (4):(1)。 |
| 348–370 | 片段映射 | `D9 01 03 D1 01 04 D1 01 40 D1 01 08 03 D1 01 80 02 D1 01 08 D1 01 02` | 每组三项。04、40、08 解码为 2、32、4。80 02 是 LEB128 的 256，zigzag 还原为 128，之后两项为 4 和 1。 |
| 371–373 | 对齐字段 | `D1 01 02` | D1 01 是带符号整数字面量标签，02 解为 1。本字段在这版写入器中固定。 |
| 532–546 | 字符串 5 和 6 | `70 65 65 72 34 5F 69 6D 70 6C 70 65 65 72 34` | 按偏移表分成 peer4_impl 与 peer4，相邻字符串不靠零字节分隔。 |

检查不同的编码时，先在 [整数原语](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/encoding.rs#L58-L96) 分清用的是无符号变长、先 zigzag 再写变长，还是定宽小端。接着沿 [依赖优先登记](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L132-L171) 和 [表内相对偏移](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/writer.rs#L478-L504) 跳转。`peer4_impl` 的两个指针从 LLVM 参数列表看不出 F，也无法知道它们各自的访问约束。这里的两个表和每项属性正好补上了这些信息。

### 设备汇编再验证一次

| 内核 | 入口内 SHFL.BFLY | 全映像内 | ELF 字节 |
| --- | ---: | ---: | ---: |
| `probe_entry` | 8 | 12 | 82074 |
| `bits_entry` | 0 | 4 | 51554 |

peer4 的 NVVM IR 有四个 `llvm.nvvm.shfl.sync.bfly.f32` 调用，参与掩码全部置位。probe 一次处理未反转输入，一次处理已反转输入。入口里有八条对应指令。两份映像还都保留包含四条指令的 peer4_impl。仅统计整个 ELF 会让人误以为 echo16 也做了交换。这里比较静态指令及回读，没有据此推算吞吐或实际执行指令条数。

<a id="w5"></a>

## 06　类型名与实际位型

宏的提示列出 11 个元素名，底层查询表有 12 个。本机把 cuda_device 的 Bf16 命名为小写 bf16。设备端按 i16 接收，Tile 库声明仍是 bf16。让所有可能的 16 位输入经过一次恒等函数，GPU 读回无差异。

有些输入代表 NaN、负零或非正规值，用浮点等号无法检查所有位。这里比较原始位。没有做浮点运算，也不能据此假定任意同名别名都能安全传递。

[`scalar_elem`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L238-L261) · [`from_rust_name`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L128-L130) · [`build`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L99-L173) · [`scalar_type`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L220-L231)

[描述层注释](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-export/src/lib.rs#L76-L81) 与 [宏的提示文字](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L31-L33) 都让人预期不支持 bf16。实际 [路径分类](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-macros/src/tile_export.rs#L233-L261) 调用了包含 BF16 的名字表。本机写 `type bf16 = cuda_device::bf16::Bf16;`，`echo16` 的 JSON 中两个槽都为 BF16，实现携带 `frontendABI = {bf16 = "i16"}`。NVVM IR 签名为 `void @echo16_impl(i16, ptr)`。cuTile 的主机向量使用 `half::bf16`。以 128 个一块做 512 块，`to_bits` 逐项比较正负零、浮点数、非正规数、无穷和各种 NaN 位型，差异 **0 / 65,536**。独立 memcheck 通过。

### 顺带查清三个模型边界

- `shape = Some(vec![])` 在描述验证时失败，单独调用 `describe::export` 却会产生常量形参 N。原因是 [转换入口](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/describe.rs#L64-L91) 先取第一项来决定是否参数化。正常 CLI 先调用描述验证。
- 令 N=16，表达式 `N − (8 − 3)` 与 `(N − 8) − 3` 的求值分别是 11、5。[文本格式化](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L250-L288) 把两者都显示为 `N - 8 - 3`。二进制递归写子树时保留了顺序。
- 手工构造 `7 / (−3)` 的 FloorDiv 和 CeilDiv，模型得到 −2 和 −1，数学上应分别为 −3 和 −2。[实现](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tilebc/src/model.rs#L234-L245) 使用 Euclid 商，常规正除数布局不触发此差异。

<a id="replay"></a>

## 复现实验

在固定版本的仓库旁建空目录，仓库目录名为 `cuda-rust`。[下载源文件](https://github.com/Waye/cuda-rust/raw/refs/heads/study/rust-from-zero/rust-from-zero/cuda-study/walk/window-sources.zip) 解压到空目录，确认脚本与 foot、window、lane、interop 同级。用 PowerShell 7 启动单独进程。脚本会在新目录创建 Cargo 构建目录及缓存，若尚无后端会构建仓库已有的 tilelib_relu 示例。脚本没有附带 SDK、原生二进制或编译缓存。

```powershell
pwsh -NoProfile -File ./lab-j.ps1 -HostOnly
# 在本机设置 $toolkit 为包含 bin/tileiras.exe 的 CUDA 13.5 根目录
pwsh -NoProfile -File ./lab-j.ps1 -Cuda135 $toolkit
```

本机先用已有的 CUDA 13.0 主机开发环境、libclang、libffi 编译，Tile 阶段指向 13.5.79 单独目录。Oxide 侧用 Rust 1.99.1，与工作区同样启用 RUSTC_BOOTSTRAP。cuTile 侧用 Rust 1.98.0。完整流程需要 MSVC x64、Python、cuobjdump、compute-sanitizer 和支持目标 sm_120 的设备。`-SkipSanitizer` 可单独略过内存检查。新目录从头跑通，两轮 GPU 返回相符，导出物与初次生成一致。外部示例使用路径依赖，没有固定所有间接依赖版本，不保证不同工具链重建得到同样的文件偏移。

另在 cuda-oxide 工作区执行 `cargo test --locked --offline -p cuda-macros --lib --test tile_export_guard tile_export`。16 个单测与 1 个集成测试通过，集成测试又包含一个应成功和八个应报指定错误的编译场景。可从 [入口](packages/cuda-macros/721-tile_export_guard.rs.md) 阅读。

<details>
<summary>lab-j.ps1</summary>

```powershell
param(
  [string]$Cuda135,
  [switch]$HostOnly,
  [switch]$SkipSanitizer
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $false
$base = $PSScriptRoot
$ox = (Resolve-Path "$base/../cuda-rust/cuda-oxide").Path
function Assert-LabSuccess {
  if ($LASTEXITCODE) { throw "exit $LASTEXITCODE" }
}
$env:CARGO_BUILD_JOBS = '4'
$env:CARGO_TARGET_DIR = $null
$env:CUTILE_JIT_CACHE = $null
$env:RUSTUP_TOOLCHAIN = $null
$env:CUDA_OXIDE_BACKEND = $null
$env:RUSTC_BOOTSTRAP = '1'
Push-Location "$base/foot"
try {
  cargo +1.99.1 run > guard.txt
  Assert-LabSuccess
  Get-Content guard.txt | Where-Object {$_ -notmatch '^(RULE |  )'}
} finally { Pop-Location }
if ($HostOnly) { return }
$env:CUTILE_TILEIRAS_PATH = (Resolve-Path "$Cuda135/bin/tileiras.exe").Path
$cli = "$ox/target/debug/cargo-oxide.exe"
$backend = "$ox/crates/rustc-codegen-cuda/target/x86_64-pc-windows-msvc/release/rustc_codegen_cuda.dll"
Push-Location $ox
try {
  if (!(Test-Path -LiteralPath $cli)) {
    cargo +1.99.1 build --locked -p cargo-oxide
    Assert-LabSuccess
  }
  if (!(Test-Path -LiteralPath $backend)) {
    & $cli oxide build tilelib_relu --emit-nvvm-ir --arch sm_120
    Assert-LabSuccess
  }
} finally { Pop-Location }
$env:CUDA_OXIDE_BACKEND = (Resolve-Path -LiteralPath $backend).Path
$env:RUSTUP_TOOLCHAIN = '1.99.1'
Push-Location "$base/window"
try {
  & $cli oxide build --emit-nvvm-ir --arch sm_120
  Assert-LabSuccess
  & $cli oxide tilelib --arch sm_120 --print
  Assert-LabSuccess
} finally { Pop-Location }
$env:RUSTUP_TOOLCHAIN = $null
$env:CUDA_OXIDE_BACKEND = $null
$env:RUSTC_BOOTSTRAP = $null
Push-Location "$base/lane"
try {
  cargo +1.98.0 build
  Assert-LabSuccess
  $env:CUDA_PATH = $Cuda135
  $env:CUDA_TOOLKIT_PATH = $Cuda135
  $env:PATH = "$Cuda135/bin;$Cuda135/nvvm/bin/x64;$Cuda135/bin/x64;" + $env:PATH
  $env:CUTILE_JIT_TIMING = '1'
  $fresh = "cache-" + [guid]::NewGuid().ToString("N")
  foreach ($mode in 'window','bits') {
    & .\target\debug\lane.exe $mode $fresh
    Assert-LabSuccess
    if (!$SkipSanitizer) {
      compute-sanitizer --tool memcheck --error-exitcode 77 --target-processes application-only .\target\debug\lane.exe $mode
      Assert-LabSuccess
    }
  }
  python -X utf8 ../interop/entry.py $fresh
  Assert-LabSuccess
} finally { Pop-Location }
```

</details>

<details>
<summary>interop/entry.py</summary>

```python
from pathlib import Path
import hashlib,struct,subprocess,re,sys
for src in Path(sys.argv[1]).glob('*/*.cubin'):
    raw = src.read_bytes()
    assert raw[:12] == b"CUTILECUBIN\0" and raw[12:14] == b"\x01\0"
    gpu,fp,opt,flags,n=struct.unpack_from("<HHBBxxQ",raw,80)
    payload=raw[96+gpu+fp:]
    assert payload[:4] == b"\x7fELF"
    assert len(payload)==n and hashlib.sha256(payload).digest()==raw[16:48]
    elf = src.with_suffix('.elf')
    elf.write_bytes(payload)
    sass = subprocess.check_output(['cuobjdump','--dump-sass',str(elf)]).decode()
    elf.with_suffix('.asm').write_text(sass,encoding='utf8')
    print(src.stem[:8], len(raw), n, opt, flags, raw[96:96+gpu], raw[16:20].hex(), raw[48:52].hex(),len(re.findall('SHFL',sass)))
    for s in [l.strip()[:86] for l in sass.splitlines() if 'SHFL' in l or 'Function :' in l][:12]:print(s)
```

</details>

<details>
<summary>foot/Cargo.toml</summary>

```toml
[package]
name = "tile-window-check"
version = "0.1.0"
edition = "2024"
publish = false

[workspace]

[dependencies]
cuda-device = { path = "../../cuda-rust/cuda-oxide/crates/cuda-device" }
oxide-tilebc = { path = "../../cuda-rust/cuda-oxide/crates/oxide-tilebc" }
oxide-tile-export = { path = "../../cuda-rust/cuda-oxide/crates/oxide-tile-export" }
```

</details>

<details>
<summary>foot/src/main.rs</summary>

```rust
use cuda_device::tile_export;
use oxide_tile_export::{TileElem, TileExportDesc as Desc, TileSync};
use oxide_tilebc::{BytecodeVersion, Expr as E, Layout, Library, describe};
use std::collections::BTreeSet;

#[allow(non_camel_case_types)]
type bf16 = cuda_device::bf16::Bf16;

#[tile_export(tile_shape = 128)]
pub fn bits(x: bf16) -> bf16 {
    x
}

#[tile_export(tile_shape = 66)]
pub fn nondiv(x: &mut [f32; 4]) {
    x.reverse()
}

#[tile_export(tile_shape = 256, sync = "warp")]
pub fn rev4(x: &mut [f32; 4]) {
    x.reverse()
}

fn indices(l: &Layout, n: i64) -> (i64, usize, i64) {
    let ev = |e: &E| e.eval(&|s| (s == "N").then_some(n)).unwrap();
    let d: Vec<i64> = l.shapes.iter().map(ev).collect();
    let s: Vec<i64> = l.strides.iter().map(ev).collect();
    let mut seen = BTreeSet::new();
    let mut bad = 0;
    for g in 0..d[0] {
        for p in 0..d[1] {
            for k in 0..d[2] {
                let i = g * s[0] + p * s[1] + k * s[2];
                if i < 0 || i >= n {
                    bad += 1;
                } else {
                    seen.insert(i);
                }
            }
        }
    }
    (d.iter().product(), seen.len(), bad)
}

fn coverage(name: &str, lib: &Library, n: i64, target: (i64, usize, i64)) {
    lib.verify().unwrap();
    let l = &lib.implementations[0].args[0].fragment.fragmap;
    let got = indices(l, n);
    assert_eq!(got, target);
    let bytes = lib
        .implementation_bytecode(BytecodeVersion::PREVIEW_FIRST)
        .unwrap();
    println!(
        "CHECK {name} {n} {} {} {} {}",
        got.0,
        got.1,
        got.2,
        bytes.len()
    );
}
fn main() {
    let b = Desc::from_json(cuda_oxide_tile_export_246e25db_bits_impl()).unwrap();
    assert_eq!(b.params[0].elem, TileElem::BF16);
    assert_eq!(b.params[1].elem, TileElem::BF16);
    let bc = describe::library("alias", &[b]).unwrap();
    assert_eq!(
        bc.implementations[0].frontend_abi,
        vec![("bf16".into(), "i16".into())]
    );
    println!("ALIAS {}", bc.implementation_text());
    let uneven = Desc::from_json(cuda_oxide_tile_export_246e25db_nondiv_impl()).unwrap();
    uneven.validate().unwrap();
    let err = describe::export(&uneven).unwrap_err();
    assert!(err.to_string().contains("does not divide"));
    println!("NONDIV {err}");
    let orig = Desc::from_json(cuda_oxide_tile_export_246e25db_rev4_impl()).unwrap();
    let l = describe::library("fixed", std::slice::from_ref(&orig)).unwrap();
    println!("FIXED {}", l.implementation_text());
    coverage("regular", &l, 256, (256, 256, 0));
    let mut zero = l.clone();
    zero.implementations[0].args[0].fragment.fragmap.strides[1] = 0.into();
    coverage("zero", &zero, 256, (256, 8, 0));
    let mut gap = l.clone();
    gap.implementations[0].args[0].fragment.fragmap.strides[1] = 8.into();
    coverage("gap", &gap, 256, (256, 128, 64));
    let mut m = describe::parametric_library("param", std::slice::from_ref(&orig)).unwrap();
    coverage("bound", &m, 512, (512, 512, 0));
    coverage("remainder", &m, 300, (256, 256, 0));
    m.implementations[0].args[0].fragment.fragmap.shapes[0] = 2.into();
    coverage("probe", &m, 256, (256, 256, 0));
    coverage("aliasing_probe", &m, 512, (256, 256, 0));
    let mut empty = orig.clone();
    empty.shape = Some(vec![]);
    assert!(empty.validate().is_err() && !empty.is_parametric());
    let (decl, _) = describe::export(&empty).unwrap();
    println!("EMPTY {}", decl.const_params[0].name());
    let sub = E::Sub(
        Box::new(E::var("N")),
        Box::new(E::Sub(Box::new(E::Int(8)), Box::new(E::Int(3)))),
    );
    let equal = E::Sub(
        Box::new(E::Sub(Box::new(E::var("N")), Box::new(E::Int(8)))),
        Box::new(E::Int(3)),
    );
    assert_eq!(sub.to_string(), equal.to_string());
    for ex in [&sub, &equal] {
        println!("EXPR {} = {}", ex, ex.eval(&|_| Some(16)).unwrap());
    }
    let a = E::FloorDiv(Box::new(E::Int(7)), Box::new(E::Int(-3)));
    let b = E::CeilDiv(Box::new(E::Int(7)), Box::new(E::Int(-3)));
    println!(
        "DIV {} {}",
        a.eval(&|_| None).unwrap(),
        b.eval(&|_| None).unwrap()
    );
    let mut counts = [0usize; 3];
    for sync in [TileSync::None, TileSync::Warp] {
        let p = if sync == TileSync::Warp { 32 } else { 1 };
        for f in 1..=8i64 {
            for n in 1..=512i64 {
                let mut d = orig.clone();
                d.shape = Some(vec![n]);
                d.params[0].footprint = f as u32;
                d.sync = sync;
                let v = d.validate().is_ok();
                let l = describe::library("trial", &[d]);
                assert_eq!(v, p == 1 || n % (p * f) == 0);
                assert_eq!(l.is_ok(), n % (p * f) == 0);
                let status = if !v {
                    0
                } else if l.is_err() {
                    1
                } else {
                    2
                };
                counts[status] += 1;
                if let Ok(good) = &l {
                    let l = &good.implementations[0].args[0].fragment.fragmap;
                    assert_eq!(indices(l, n), (n, n as usize, 0));
                }
                println!("RULE {p} {f} {n} {status}");
            }
        }
    }
    println!("COUNTS {counts:?}");
}
```

</details>

<details>
<summary>window/Cargo.toml</summary>

```toml
[package]
name = "window"
version = "0.1.0"
edition = "2024"
publish = false

[workspace]

[dependencies]
cuda-device = { path = "../../cuda-rust/cuda-oxide/crates/cuda-device" }
```

</details>

<details>
<summary>window/src/main.rs</summary>

```rust
use cuda_device::{tile_export, warp};

#[tile_export(tile_shape = 256)]
pub fn reverse4(x: &mut [f32; 4]) {
    let [a, b, c, d] = *x;
    *x = [d, c, b, a];
}

#[tile_export(tile_shape = 256, sync = "warp")]
pub fn peer4(x: &mut [f32; 4], y: &[f32; 4]) {
    x[0] = warp::shuffle_xor_f32_sync(u32::MAX, x[0], 1) + y[0];
    x[1] = warp::shuffle_xor_f32_sync(u32::MAX, x[1], 2) + y[1];
    x[2] = warp::shuffle_xor_f32_sync(u32::MAX, x[2], 4) + y[2];
    x[3] = warp::shuffle_xor_f32_sync(u32::MAX, x[3], 16) + y[3];
}

#[allow(non_camel_case_types)]
type bf16 = cuda_device::bf16::Bf16;

#[tile_export(tile_shape = 128)]
pub fn echo16(x: bf16) -> bf16 { x }

fn main() {}
```

</details>

<details>
<summary>lane/Cargo.toml</summary>

```toml
[workspace]
[package]
name="lane"
version="0.1.0"
edition="2021"
publish=false

[dependencies]
cutile={path="../../cuda-rust/cutile-rs/cutile"}
half="2.7"
```

</details>

<details>
<summary>lane/src/main.rs</summary>

```rust
use cutile::{
    jit_cache::{self, FileSystemJitStore},
    prelude::*,
    tile_kernel::{CompileOptions, TileLibrarySpec},
};
use half::bf16;

#[cutile::module]
mod call {
    use cutile::core::*;
    #[cutile::foreign]
    pub unsafe fn reverse4(#[inout] x: Tile<f32, { [256] }>) -> Tile<f32, { [256] }>;
    #[cutile::foreign]
    pub unsafe fn peer4(
        #[inout] x: Tile<f32, { [256] }>,
        y: Tile<f32, { [256] }>,
    ) -> Tile<f32, { [256] }>;
    #[cutile::foreign]
    pub unsafe fn echo16(x: Tile<bf16, { [128] }>) -> Tile<bf16, { [128] }>;
    #[cutile::entry()]
    fn probe(
        a: &mut Tensor<f32, { [256] }>,
        b: &mut Tensor<f32, { [256] }>,
        c: &mut Tensor<f32, { [256] }>,
    ) {
        let x = a.load();
        let y = b.load();
        let r = unsafe { reverse4(x) };
        let t = unsafe { peer4(x, y) };
        let u = unsafe { peer4(r, y) };
        a.store(r);
        b.store(t);
        c.store(u);
    }
    #[cutile::entry()]
    fn bits(a: &mut Tensor<bf16, { [128] }>) {
        let x = a.load();
        a.store(unsafe { echo16(x) });
    }
}

fn run() {
    let opt = CompileOptions::new().tile_library(TileLibrarySpec::new("../window/window.tilelib"));
    if let Some(s) = std::env::args().nth(2) {
        jit_cache::enable(Arc::new(FileSystemJitStore::new(s).unwrap()));
    }
    if std::env::args().nth(1).as_deref() == Some("bits") {
        let v: Vec<bf16> = (0..=u16::MAX).map(bf16::from_bits).collect();
        let dev = api::copy_host_vec_to_device(&Arc::new(v))
            .sync()
            .unwrap()
            .partition([128]);
        let (out,) = call::bits(dev).compile_options(opt).sync().unwrap();
        let host: Vec<bf16> = out.unpartition().to_host_vec().sync().unwrap();
        assert_eq!(host.len(), 65536);
        let diff: Vec<_> = host
            .iter()
            .enumerate()
            .filter_map(|(i, x)| (x.to_bits() != i as u16).then_some((i, x.to_bits())))
            .collect();
        println!(
            "ECHO {} diff {} {:?}",
            host.len(),
            diff.len(),
            &diff[..diff.len().min(8)]
        );
        assert!(diff.is_empty());
        return;
    }
    for round in 0..2 {
        let n = 256 * 17;
        let x: Vec<f32> = (0..n)
            .map(|i| {
                if round == 0 {
                    i as f32
                } else {
                    ((71 * i + 1) % 997) as f32 - 499.
                }
            })
            .collect();
        let y: Vec<f32> = (0..n)
            .map(|i| {
                if round == 0 {
                    0.
                } else {
                    (i % 17) as f32 * 0.25
                }
            })
            .collect();
        let put = |v: &[f32]| {
            api::copy_host_vec_to_device(&Arc::new(v.to_vec()))
                .sync()
                .unwrap()
                .partition([256])
        };
        let (a, b, c) = call::probe(put(&x), put(&y), put(&vec![-1.; n]))
            .compile_options(opt.clone())
            .sync()
            .unwrap();
        for (tag, out) in [("reverse", a), ("peer", b), ("both", c)] {
            let host: Vec<f32> = out.unpartition().to_host_vec().sync().unwrap();
            assert_eq!(host.len(), n);
            for (i, r) in host.iter().enumerate() {
                let group = i / 128;
                let lane = (i % 128) / 4;
                let k = i % 4;
                let peer = lane ^ [1, 2, 4, 16][k];
                let want = match tag {
                    "reverse" => x[i / 4 * 4 + 3 - k],
                    "peer" => x[group * 128 + peer * 4 + k] + y[i],
                    _ => x[group * 128 + peer * 4 + 3 - k] + y[i],
                };
                assert_eq!(
                    r.to_bits(),
                    want.to_bits(),
                    "{tag} round{round} i={i}, got {r} want {want}"
                );
            }
            println!(
                "PASS {round} {tag} {n} {} {} {} {} {} {} {}",
                host[0], host[1], host[2], host[3], host[37], host[127], host[128]
            );
            if round == 0 {
                println!("TILE {tag} {:?}", &host[..256]);
            }
        }
    }
}

fn main() {
    std::thread::Builder::new()
        .stack_size(32 << 20)
        .spawn(run)
        .unwrap()
        .join()
        .unwrap();
}
```

</details>
