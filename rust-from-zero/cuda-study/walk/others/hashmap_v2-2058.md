# hashmap_v2 · 抢到一个槽，能否保证每个键只出现一次

[逐段目录](../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs) · 1555 行 · 33 段 · 36 个 Rust 函数或声明

槽位的原子操作只能选出这个位置的赢家。两次扫描之间若有其他线程发布同键，漏查新状态仍可能产生重复键。　[L295–337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L295-L337)

**接着读**　[对比墓碑回收](hashmap_v3-2065.md) → [实机证据](../hashmap-lab.md)

<details>
<summary>逐段核对原文（33 段）</summary>

先区分三种粒度。一个 32 位控制字只能一起做原子比较交换，里面放 4 个标签。一次探测看 32 个标签。一次键值发布涉及 64 位载荷和另一个控制字。CAS 能仲裁争同一位置的线程，还要分析谁会跳过该位置。可直接对照 [5070 实验](../hashmap-lab.md) 与 [v3 的第二次检查](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v3/src/lib.rs#L914-L966)。

## 按源码顺序

**[L1–61](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1-L61)**　借鉴 SwissTable 的指纹、分离控制区、三角探测，批量封装让测试和基准共用内核。注释主张 B 的槽 CAS 足以实现同批去重，A 允许同键多槽。下方分别检查两种路径的适用范围。

**[L62–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L62-L70)**　主机需要缓冲、流与启动配置。设备使用原子字、唯一写出的 DisjointSlice，以及原始和具名两套 warp 操作。

**[L71–99](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L71-L99)**　GROUP=4 服从控制字的原子宽度，PROBE_TILE=32 服从并行查找的协作宽度。所有操作都按同一整块边界开始，步幅依次加 1、2、3 个块。若改了一边的探测序列，就可能把另一边越过的空位当成搜索终点。

**[L100–142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L100-L142)**　EMPTY=FF 可直接 memset。DELETED=80 维持探测链，v2 没有回收路径。A 用 FE 表示正在发布。三者最高位为 1，所以 `full_tag` 在输入确为 7 位时直接返回它。

**[L143–157](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L143-L157)**　载荷空槽是全 1。查询 MISS 也是全 1 的 u32，实际值恰好为该数时单看返回值无法区分。操作标志 0 代表成功新增或删除，1 对不同操作含义不同。

**[L158–190](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L158-L190)**　`hash_u32` 做一次 wrapping_mul，低位选择起始块，`h2_from_hash` 取最高 7 位做预筛。`get_tag/set_tag` 移位和掩码只改控制字中的指定字节，真实并发写还要 CAS 整个字。

**[L191–210](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L191-L210)**　`pack/unpack_key/unpack_value` 通过高键低值把一对 u32 塞入一个 u64，允许一次原子操作争抢整对键值。

**[L211–294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L211-L294)**　`insert_kernel` 的一个线程领一组输入，越界提前退。哈希与 capacity−1 后清掉低 5 位。第一遍扫完整 8 个字，指纹相同才 acquire 读载荷，完整键相同才进入覆写循环。

**[L295–337](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L295-L337)**　第二遍只尝试 EMPTY 标签。载荷 CAS 胜者发布指纹，败者若读到同键就覆写，异键继续。若竞争者在第一遍之后、第二遍读控制字之前已发布 FULL，此处直接跳过它，后继空位仍可能被同键占据。此时甚至不会执行第一次争位的失败分支。

**[L338–391](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L338-L391)**　`try_insert_kernel` 保留两阶段搜索，第一遍命中只通过当前线程的独占输出位置写 PRESENT。返回先写者标志并不需要拿到已有值。

**[L392–437](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L392-L437)**　第二遍成功发布后写 0，CAS 失败且同键写 1。与 insert 一样没复核第二遍新出现的 FULL。若这一块实在没有空位就按三角数推进，没有全表走尽的退出分支。

**[L438–515](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L438-L515)**　`insert_kernel_proto_a` 第一遍查到已有键时仍走槽 CAS 覆写。第二遍要竞争的是控制字里的一个字节，从 EMPTY 转成 RESERVED 的赢家才有写载荷的权利。

**[L516–564](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L516-L564)**　整字 CAS 失败就从这个字节组开头重看，避免覆盖邻居的改动。成功后可直接 release store 载荷，再将保留字节发布为 FULL。其余线程遇到 RESERVED 会跳到另一格，同批同键可能产生多份副本。

**[L565–668](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L565-L668)**　`try_insert_kernel_proto_a` 第一遍命中时写 PRESENT。第二遍每个成功的保留者都写 FRESH。若两个线程各拿一个字节，两个标志都声称自己是首次插入。跨批先后可见和同批竞争应分开测。

**[L669–743](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L669-L743)**　`find_kernel` 单线程每次看满 32 个位置，先以 h2 筛候选，再比较完整键。空位先做标记，到整块没命中时才结束。墓碑不触发结束，若全表从无 EMPTY 且目标不存在，循环没有步数上限。

**[L744–795](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L744-L795)**　`find_kernel_warp` 用全局编号除 32 选查询。4 个 lane 共享一个控制字，各自取一个字节，两次 ballot 分别合并候选与空位。尾部按整个 warp 退出，避免只剩部分 lane 做全掩码协作。

**[L796–813](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L796-L813)**　`trailing_zeros` 找下一个候选，仅该 lane 读槽，再用两次 u32 shuffle 重组 u64。若只按指纹就返回，同指纹异键会误命中。未命中以 m & (m−1) 清最低位。

**[L814–845](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L814-L845)**　命中或有空位都由 lane 0 用 unchecked 写。安全依据是每个 warp 的输出下标不同且在范围内。其余 lane 依据同一个判断一起退出或继续下一块。

**[L846–889](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L846-L889)**　`find_kernel_warp_typed` 换成 ThreadBlock 的 32-lane 分区，再调用 thread_rank、ballot、shfl。注释中每次额外调用与耗时比例是写作当时的观察，优化后能否复现要重新检查生成物。

**[L890–940](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L890-L940)**　typed 版仍按低位优先遍历，两个 shuffle 合并载荷，领头线程负责唯一写。并发抽象只改参与者的表达方式，协议与输出所有权不变。

**[L941–979](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L941-L979)**　`delete_kernel` 指纹命中且键相等时仅 CAS 为 DELETED，旧载荷留在原处。若改回 EMPTY，后续跨块元素可能提前被判作不存在。

**[L980–1046](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L980-L1046)**　重试以控制字为单位，失败后拿新值重比四个标签。只有成功改字的线程报告成功，未找到且本块有空位报告失败，否则前进。一次调用找到第一个副本就停。

**[L1047–1071](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1047-L1071)**　`insert_overwrite` 要求已知槽属于自己要写的键，用 CAS 失败带回的 actual 重试，最后一次成功写决定结果。这里没有建立全局输入序号的顺序，try_insert 命中路径也不调用覆写。

**[L1072–1095](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1072-L1095)**　`publish_full_tag` 在已有独占权的前提下反复构造控制字，release CAS 发布指纹，失败用新字重算。这个循环用来防邻居更新丢失，无法证明其他槽没有同键。

**[L1096–1127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1096-L1127)**　`GpuSwissMap` 持有控制与载荷两块缓冲，使用 DeviceAtomic 表达共享引用下的内部可变性。禁用全 1 的用户键来隔离空槽编码。

**[L1128–1179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1128-L1179)**　`new` 实际检查二次幂且至少 32，比注释所说至少 4 更严。两块普通缓冲先置零再逐字节填 FF，`wrap_elem` 保留底层分配并改成原子元素。`capacity` 返回物理槽数。

**[L1180–1250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1180-L1250)**　`insert_bulk` 核对长度，空输入直接退，禁用键仅 debug_assert。上传并启动后返回，未回读每个操作。`try_insert_bulk` 再拿回 u32 标志并映射为 bool。二者都没根据剩余槽数拒绝过量输入。

**[L1251–1331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1251-L1331)**　`insert_bulk_proto_a/try_insert_bulk_proto_a` 保持相同传输和布尔协议，替换成先占控制字的内核。方法签名相近，批内重复键时承诺不同。

**[L1332–1404](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1332-L1404)**　`find_bulk` 每个输入分配一个结果并以相同线程数启动。`find_bulk_warp` 每个键分配 32 个线程，结果区仍按键数，线程总数转到 u32 后饱和相乘，不具备超大输入自动分批能力。

**[L1405–1438](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1405-L1438)**　`delete_bulk` 对空输入短路，将删除内核的零翻译为 true。方法返回“已改掉一个位置”，多副本存在时还得查删除之后键是否仍可见。

**[L1439–1467](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1439-L1467)**　`xorshift32` 用三次异或移位更新状态，`distinct_keys` 保持首见顺序并过滤禁用键。测试给非零种子，0 会一直得到 0，要求两个互异值就无法结束。

**[L1468–1512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1468-L1512)**　两个 pack 测试覆盖零、普通值、接近保留键的最大值与全 1 哨兵。标签替换测试逐位检查另外三个字节。

**[L1513–1555](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1513-L1555)**　采样 1024 次检查指纹范围，穷举合法标签与三个控制状态无交集，确认 full_tag 恒等。4096 个测试键检查唯一性和保留值。这些主机测试没有执行 GPU 的两个扫描阶段。

</details>

<details>
<summary>按函数名查定义（36 项）</summary>

## 直接查定义

[`full_tag` L139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L139-L141) · [`hash_u32` L165](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L165-L167) · [`h2_from_hash` L173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L173-L175) · [`get_tag` L179](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L179-L181) · [`set_tag` L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L186-L189) · [`pack` L195](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L195-L197) · [`unpack_key` L201](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L201-L203) · [`unpack_value` L207](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L207-L209) · [`kernels::insert_kernel` L252](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L252-L336) · [`kernels::try_insert_kernel` L345](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L345-L436) · [`kernels::insert_kernel_proto_a` L471](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L471-L563) · [`kernels::try_insert_kernel_proto_a` L580](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L580-L667) · [`kernels::find_kernel` L684](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L684-L742) · [`kernels::find_kernel_warp` L765](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L765-L844) · [`kernels::find_kernel_warp_typed` L867](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L867-L939) · [`kernels::delete_kernel` L960](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L960-L1044) · [`insert_overwrite` L1055](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1055-L1070) · [`publish_full_tag` L1081](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1081-L1094) · [`GpuSwissMap::new` L1132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1132-L1173) · [`GpuSwissMap::capacity` L1176](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1176-L1178) · [`GpuSwissMap::insert_bulk` L1181](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1181-L1207) · [`GpuSwissMap::try_insert_bulk` L1213](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1213-L1249) · [`GpuSwissMap::insert_bulk_proto_a` L1256](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1256-L1289) · [`GpuSwissMap::try_insert_bulk_proto_a` L1294](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1294-L1330) · [`GpuSwissMap::find_bulk` L1334](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1334-L1361) · [`GpuSwissMap::find_bulk_warp` L1369](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1369-L1403) · [`GpuSwissMap::delete_bulk` L1408](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1408-L1436) · [`xorshift32` L1445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1445-L1452) · [`distinct_keys` L1455](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1455-L1466) · [`tests::pack_unpack_roundtrip` L1473](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1473-L1484) · [`tests::empty_slot_matches_forbidden_pair` L1487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1487-L1493) · [`tests::set_tag_preserves_siblings` L1496](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1496-L1511) · [`tests::h2_from_hash_in_range` L1514](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1514-L1523) · [`tests::tag_namespaces_disjoint` L1526](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1526-L1538) · [`tests::full_tag_is_identity_on_valid_h2` L1541](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1541-L1545) · [`tests::distinct_keys_excludes_forbidden` L1548](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/examples/hashmap_v2/src/lib.rs#L1548-L1554)

</details>
