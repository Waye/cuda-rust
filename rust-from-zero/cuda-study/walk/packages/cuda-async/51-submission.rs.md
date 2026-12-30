# cuda-async · 即使交付对象消失也要留住设备资源

[逐段目录](../../README.md) · [`cuda-async/src/submission.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs) · 206 行 · 11 段 · 18 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

丢弃 Future 只会取消等待。流仍忙时由事件回收路径持有资源和访问租约。若无法证明完成，析构路径会保留它们。　[L146–178](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L146-L178)

<details>
<summary>逐段核对原文（11 段）</summary>

把返回值、一次提交所需的所有者和下一次重放要申请的资源分开。前者可能只是一份借用，后两者分别需要覆盖设备执行期和图寿命。对照 [结果交付与取消](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L254-L275)。

## 按源码顺序

**[L1–21](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L1-L21)**　`AccessTracked` 只要求按 ID 释放一次登记。这样收尾端无需认识张量的形状，也无需知道登记时拿的是读还是写权限。

**[L22–44](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L22-L44)**　`AccessLease::new` 直接装入动态 owner 的 Arc 与独立编号。Drop 调回 release_access。它适用于实现该 trait 的对象，和 [cuda-core 的 AllocationLease](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/allocation.rs#L332-L350)同样有释放责任，类型与存放路径不同。

**[L45–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L45-L58)**　`OwnerSet` 分开保存内联 AccessLease 与类型擦除的其他对象。常用张量登记只需增加引用和推入向量，任意资源才走逐项 Box。is_empty 同时检查两组。

**[L59–83](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L59-L83)**　`Owners` 的 Option 有两层含义。Some(empty) 仍能追加，None 表示已结束。set 在结束后返回 Internal，retain 与 retain_lease 各入其列，complete 用 take 统一收回。

**[L84–95](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L84-L95)**　`Submission` 强持有真正提交的流。owners 管本次执行，recorded 保存可供图重放再次申请的描述。两组状态分别上锁，Debug 不展开动态对象。

**[L96–118](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L96-L118)**　`new` 显式建立开放的空集合。retain、retain_lease 在锁内修改，锁中毒仍取回状态。两者都可能因提交已经结束被拒绝，不能忽略返回值再继续入队。

**[L119–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L119-L131)**　`record` 追加重放资源，`take_recorded` 把整份向量移交图，并留下新的空集合。此处只搬运描述，没有在这一步重新执行内核。

**[L132–144](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L132-L144)**　`complete` 可以提前结束保活，因此是 unsafe。必须有完成证据，或者另外存在持有资源及维持访问排斥的机制。结束登记并不会主动等待驱动。

**[L145–163](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L145-L163)**　最后一份 Submission 析构时先拿走 owners，已完成或从未登记资源都直接结束。其余尝试绑定线程并经 [probe_stream](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_future.rs#L101-L126) 判断健康，避免把捕获中的流当普通流查询。

**[L164–180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L164-L180)**　空闲就立即释放。忙碌则把 owners 和流一起移交 [完成队列](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-core/src/completion.rs#L79-L100)，确保作为访问标识的流持续有效。无法判断完成或仍在录图时忘记两者，以可能的长期占用换取不提前解除互斥。

**[L181–206](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L181-L206)**　第一个纯主机用例借弱引用验证完整保活期，结束后再次登记报错。第二个故意忘记 Owners，验证弱引用仍可升级。覆盖的是容器行为，实际流尾事件需要另做设备实验。

</details>

<details>
<summary>按函数名查定义（18 项）</summary>

## 直接查定义

[`AccessTracked::release_access` L19](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L19) · [`AccessLease::new` L34](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L34-L36) · [`Drop for AccessLease::drop` L40](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L40-L42) · [`OwnerSet::is_empty` L54](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L54-L56) · [`Owners::set` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L63-L67) · [`Owners::retain` L69](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L69-L72) · [`Owners::retain_lease` L74](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L74-L77) · [`Owners::complete` L79](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L79-L81) · [`std::fmt::Debug for Submission::fmt` L91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L91-L93) · [`Submission::new` L97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L97-L103) · [`Submission::retain` L105](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L105-L110) · [`Submission::retain_lease` L112](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L112-L117) · [`Submission::record` L119](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L119-L124) · [`Submission::take_recorded` L128](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L128-L130) · [`Submission::complete` L137](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L137-L142) · [`Drop for Submission::drop` L146](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L146-L178) · [`tests::owners_outlive_recovered_or_projected_results` L186](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L186-L195) · [`tests::forgotten_submission_keeps_owners` L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/submission.rs#L198-L205)

</details>
