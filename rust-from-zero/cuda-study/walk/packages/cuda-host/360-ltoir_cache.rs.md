# cuda-host · 让八个并发请求复用一次设备编译

[逐段目录](../../README.md) · [`cuda-oxide/crates/cuda-host/src/ltoir_cache.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs) · 1048 行 · 32 段 · 48 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

并发请求先读缓存，未命中才取锁。拿到锁后再读一次，便能复用等待期间另一个请求刚写完的产物。　[L91–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L91-L121)

<details>
<summary>逐段核对原文（32 段）</summary>

最短路径是无锁验证并直接拿到字节。慢路径先按键上锁，再次确认没有人抢先发布，构建后才提交整组文件。缓存的主要承诺是节省工作。缓存机制自身失效可以继续使用新构建结果，编译失败仍必须返回错误。

## 按源码顺序

**[L1–54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L1-L54)**　固定目录、版本、名称、清单长度与 1 GiB 文件上限。digest_bytes 只看已读字节。BuiltArtifacts 代表刚产出的 cubin 及可选中间 LTOIR。

**[L55–90](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L55-L90)**　CacheResult 进一步带不可变路径与是否命中。uncached 没有路径，from_stored 从已校验的存储对象转移路径和字节。刚成功发布也有路径，但命中标志为假。

**[L91–121](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L91-L121)**　cache_or_build 用 FnOnce 表达单次请求最多执行一次构建闭包。直接读命中省锁，取锁失败就不经缓存构建。上锁后再读一次，处理刚才等待期间已有其他请求写完的情况。

**[L122–132](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L122-L132)**　构建的错误直接上传。结构不合格的 cubin 不会入缓存，但该辅助函数仍可能交回未缓存字节，生产者自己须负责生成有效结果。发布失败同样保留新字节。

**[L133–161](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L133-L161)**　CachePaths 把同一份十六进制键分别投影到条目目录与锁文件。临时目录另设在同一缓存根下，读端不会把半成品列为候选。

**[L162–178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L162-L178)**　acquire_key_lock 创建各目录并以不截断模式打开锁文件。lock 绑定打开的文件，调用者在构建和发布期间一直持有。测试钩子放在竞争锁之前，能确定所有参与线程都已到达。

**[L179–209](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L179-L209)**　StoredArtifacts 包含验证完的内容与路径。read_valid_entry 不把找不到条目当致命错误。先确认目录，再按固定长度读清单，检查其中的键与调用者实际要求一致。

**[L210–226](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L210-L226)**　有中间产物应恰好三个文件，否则恰好两个。完整核对目录成员后，读取 cubin 并检查内容摘要和 ELF 结构。避免将其他来源的合法文件误认成当前条目。

**[L227–249](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L227-L249)**　声明有 LTOIR 就同样核对内容，没有则长度与摘要都要为零。成功时原样转移已读向量，后面不会重开路径作为执行内容。

**[L250–267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L250-L267)**　read_entry_file 把不存在、格式错、短读或实际为目录归成未命中，其他 I/O 错仍可传给上层采取回退策略。

**[L268–296](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L268-L296)**　read_regular_file_exact 分配前检查长度上限。Linux 与 Android 打开时指定系统提供的 O_NOFOLLOW 和 O_NONBLOCK，其他平台先查普通文件属性。标志值随架构变化，源码用 libc 名称。

**[L297–331](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L297-L331)**　Linux 把最终符号链接导致的 ELOOP 归为数据无效。所有平台还检查已打开文件的类型和长度，再转换为 usize。最多多读一字节，捕捉读取期间文件增长或缩短。

**[L332–353](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L332-L353)**　directory_contains_exact_regular_files 逐个确认普通文件及合法字符串名，排序后与预期完全比较，多一个文件也拒绝，不依赖目录枚举顺序。

**[L354–406](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L354-L406)**　Manifest::for_artifacts 先把两种长度变成 u64 并检查上限，缺中间结果用独立布尔量与两字段清零表达。已有零字节中间物与根本没有的状态可以区分。

**[L407–420](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L407-L420)**　encode 按魔数、版本、键、cubin 长度与摘要、存在位、LTOIR 长度与摘要排列。固定宽度大端写整数，避免序列化主机内存布局。

**[L421–463](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L421-L463)**　decode 首先核对完整长度和魔数。版本必须支持，存在位只认 0 或 1，游标最后需要恰好到末尾。take_array 用 const 泛型表明字段长度并检查可读取范围。

**[L464–478](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L464-L478)**　publish_entry 先准备清单和临时目录。先写数据，再写清单，各文件都确保新建且执行同步。同步临时目录后才考虑公开目标。

**[L479–504](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L479-L504)**　若目标已存在且内容一样就复用。若已经通过验证却与本次构建不同则拒绝替换。无效条目才移除。改名完成就置 published，之后仍通过普通读路径复验一次。

**[L505–521](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L505-L521)**　write_synced_file 要求完整写入并 sync_all。Unix 的目录同步也直接调 sync_all，非 Unix 分支只查元数据。后者不能据此推出断电后具有相同的目录持久性保证。

**[L522–565](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L522-L565)**　remove_cache_path_if_present 区分不存在、目录和其他文件。PendingDirectory 按键、进程号与本进程序号创建独立暂存位置，重名最多试 128 次，其他 I/O 错立即返回。

**[L566–583](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L566-L583)**　PendingDirectory 的析构只对未发布项尝试清理。hex_digest 每个字节固定用两个小写字符，保留前导零以便生成确定的文件名。

**[L584–621](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L584-L621)**　并发测试用互斥向量记录线程到达的具体锁路径，再用条件变量等到对应计数。60 秒只用来防止死锁无限挂住，不依赖休眠猜测其他线程已经进入。

**[L622–676](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L622-L676)**　TestDirectory 为每个用例建立独立位置并在 Drop 清理。fake_cubin 写固定 120 字节与覆盖全文件的加载段，marker 放在预留位置，便于看出到底复用了哪次构建。

**[L677–734](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L677-L734)**　artifacts 配套极短的假 LTOIR，truncated_cubin_prefix 仅留 20 字节。test_key 是确定的同一键。随后对标准公开输入和多段输入核对现成摘要实现与序列化的正常结果。

**[L735–788](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L735-L788)**　缺完整头、越界程序表与超限长度分别拒绝。Linux 和 Android 另测读取不跟随符号链接，以及条目损坏后重建不会改写目录外的对照数据。

**[L789–828](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L789-L828)**　同一键第二次调用，构建闭包若误走会产出不同标记。测试同时比较返回的字节、不可变路径与构建计数，以排除重复构建恰巧还返回相同结果。

**[L829–872](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L829-L872)**　已有 LTOIR 路线只缓存 cubin，下一次应完全不调用会 panic 的闭包。破坏 cubin 后应先重建，再允许下一次复用修复后的内容。

**[L873–920](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L873-L920)**　单独截断 LTOIR 或清单都让整个条目失效。另把两个完整目录对调，即使各自内部文件配套也要按原期望键重建。

**[L921–938](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L921-L938)**　正式条目缺清单，暂存里却有另一份镜像，二者都不能命中。别的暂存目录可能仍在使用，当前请求不会顺手清掉。

**[L939–975](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L939-L975)**　八线程都到达锁竞争点才允许第一轮构建返回。核对构建计数 1、命中 7，全部结果含同一对产物。这一成功场景依赖锁有效且发布成功。

**[L976–1018](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L976-L1018)**　第一个失败用例使缓存根无法成为目录，每次请求仍得到自己的新字节。第二个在拿锁并开始构建之后才阻止发布，检查仍交回 cubin 和中间文件且没有虚假路径。

**[L1019–1048](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L1019-L1048)**　伪造的残缺 cubin 连续两次都没有缓存位置，构建计数为二。最后单独证明真正的编译错误不会被缓存回退吞掉。

</details>

<details>
<summary>按函数名查定义（48 项）</summary>

## 直接查定义

[`digest_bytes` L38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L38-L40) · [`BuiltArtifacts::new` L50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L50-L52) · [`CacheResult::uncached` L70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L70-L78) · [`CacheResult::from_stored` L80](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L80-L88) · [`cache_or_build` L98](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L98-L131) · [`CachePaths::new` L142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L142-L159) · [`acquire_key_lock` L162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L162-L177) · [`read_valid_entry` L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L186-L248) · [`read_entry_file` L250](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L250-L266) · [`read_regular_file_exact` L268](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L268-L330) · [`directory_contains_exact_regular_files` L332](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L332-L352) · [`Manifest::for_artifacts` L365](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L365-L405) · [`Manifest::encode` L407](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L407-L419) · [`Manifest::decode` L421](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L421-L454) · [`take_array` L457](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L457-L462) · [`publish_entry` L464](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L464-L503) · [`write_synced_file` L505](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L505-L509) · [`sync_directory` L512](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L512-L514) · [`sync_directory` L517](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L517-L520) · [`remove_cache_path_if_present` L522](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L522-L534) · [`PendingDirectory::create` L542](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L542-L563) · [`Drop for PendingDirectory::drop` L567](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L567-L571) · [`hex_digest` L574](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L574-L582) · [`tests::arrive_at_key_lock` L597](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L597-L601) · [`tests::wait_for_key_lock_arrivals` L605](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L605-L620) · [`tests::TestDirectory::new` L625](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L625-L639) · [`tests::TestDirectory::path` L641](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L641-L643) · [`tests::Drop for TestDirectory::drop` L647](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L647-L649) · [`tests::fake_cubin` L652](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L652-L675) · [`tests::artifacts` L677](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L677-L679) · [`tests::truncated_cubin_prefix` L681](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L681-L690) · [`tests::test_key` L692](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L692-L694) · [`tests::sha256_matches_published_vectors_and_incremental_updates` L697](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L697-L733) · [`tests::cubin_validation_rejects_truncated_headers_and_out_of_bounds_tables` L736](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L736-L743) · [`tests::cache_reads_reject_oversized_lengths_before_allocating` L746](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L746-L752) · [`tests::cache_reads_do_not_follow_artifact_symlinks` L756](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L756-L766) · [`tests::symlinked_cache_artifact_is_a_miss_and_is_repaired` L770](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L770-L787) · [`tests::second_request_is_a_verified_hit` L790](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L790-L827) · [`tests::standalone_ltoir_route_caches_without_intermediate` L830](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L830-L847) · [`tests::corrupt_cubin_digest_is_a_miss_and_is_repaired` L850](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L850-L871) · [`tests::truncated_ltoir_and_manifest_are_misses` L874](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L874-L896) · [`tests::complete_entries_swapped_between_keys_are_rejected` L899](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L899-L919) · [`tests::partial_entries_and_staging_artifacts_are_ignored` L922](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L922-L937) · [`tests::same_key_concurrency_builds_once` L940](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L940-L974) · [`tests::cache_setup_failure_still_returns_fresh_bytes` L977](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L977-L995) · [`tests::publication_failure_after_build_still_returns_fresh_bytes` L998](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L998-L1017) · [`tests::non_cubin_output_is_never_cached` L1020](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L1020-L1037) · [`tests::builder_errors_are_not_hidden_by_cache_fallback` L1040](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/cuda-host/src/ltoir_cache.rs#L1040-L1047)

</details>
