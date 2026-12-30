# cuda-async · 一个条件最早能在哪个阶段判定

[逐段目录](../../README.md) · [`cuda-async/src/predicate.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs) · 679 行 · 49 段 · 40 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

先由最晚可用的变量决定检查阶段，再代入实参。求值返回 `None` 表示尚无结论，主机不能据此放行。　[L366–384](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L366-L384)

<details>
<summary>逐段核对原文（49 段）</summary>

给两条轴各按 32 个元素切块。源长 128，目标长 100，可以得到同样多的块吗？若把 100 换成 96 呢？这份文件把「比较什么」「还缺哪些量」「何时知道结果」分开表示。沿第 597 行的测试回读，还能看出为什么不能把网格大小当成视图里的块数。

## 按源码顺序

**[L1–13](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L1-L13)**　编译器构造待证明条件，主机用具体尺寸检查其中一部分，余下的可能留在设备。让较低层的 `cuda-async` 定义共同的数据类型，编译器和启动端就可以共享同一份条件。这里没有生成设备指令，实际分派要看[编译器的 `resolve`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/obligation.rs#L158-L192)。

**[L14–24](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L14-L24)**　在线性范围里，用「原子量 → 系数」的有序表另加常数代替加法表达式树。`(a+b)+a` 与 `b+2a` 因此能有完全相同的表示。注释所说的结构相等以原子量独立、只做这套线性运算为前提，不能凭此推出任意两个条件逻辑等价。

**[L25–32](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L25-L32)**　系数和常数都用 `i64`。若一步构造超出范围，返回 `None` 让调用者放弃这次提早化简。用回绕值继续合并可能把本来不等的量误判成相等。无法构造表达式与已经算出条件为假是两种结果。

**[L33–43](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L33-L43)**　`Stage` 的声明顺序直接参与派生的 `Ord`，即 `Jit < Launch < Device`。一个和式只要还缺某一项，就要等到那一项可用。取所有必要项的最大阶段，得到的是最早可以把数值全部代进去的时刻。

**[L44–58](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L44-L58)**　`Atom` 用已解析的身份区分变量。`Dim { param, axis }` 中第一个编号对应内核签名中的参数位置，第二个编号对应轴。哪怕两个张量都把长度写作 n，参数位置不同也不会自动合并。

**[L59–64](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L59-L64)**　`Iv(u32)` 用 IR 值编号区分循环归纳变量，`TileBlockId(k)` 是第 k 个网格轴上当前线程块的编号。它们的具体数值可能因迭代或线程块而变，主机选定启动网格后仍不知道每一次设备侧使用的值。

**[L65–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L65-L77)**　`NumTileBlocks(k)` 记录实际网格在一条轴上的块数。按根长度 256、每份分区长 64 的例子，网格有 4 块。若一个工作项看到的 64 个元素再按 32 个切片，只有 2 片。`id < 4` 不能证明 `id < 2`，必须另有经过校验的数量关系才能替换。

**[L78–91](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L78-L91)**　`ViewExtent` 专指内核所见视图的尺寸。只读整张量时它可能与 `Dim` 数值相同，按块分给可变输出时则可能相差很大。给二者不同枚举变体，保证根张量的条件不会因参数号与轴号相同就被拿来证明视图条件。[根长 256、视图长 0 的用例](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L2318-L2334)正好能分出两者。

**[L92–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L92-L114)**　`TileCount { param, axis, tile }` 表示根尺寸除以正块长后向上取整。块长也进入身份，所以同一轴按 16 或 32 切分产生两个不同的原子。它与 `Dim` 之间的计算关系由[主机解析器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1380-L1390)显式实现，系数表不会自行展开除法。`tile` 的字段类型是 `i32`，正数前提要另外维护。

**[L115–127](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L115-L127)**　`Atom::stage` 将根尺寸、视图尺寸、网格块数和根分块数归到 `Launch`，将归纳变量和当前块号归到 `Device`。没有一种原子直接归到 `Jit`。一个项仍可在 JIT 求值，例如所有原子相消后只剩一个整数。

**[L128–139](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L128-L139)**　`Term` 的私有字段是一张 `BTreeMap<Atom, i64>` 和一个常数。键顺序由 `Atom` 的排序确定，禁止保留零系数。否则 `0 × Iv + 2` 虽然恒等于 2，结构和阶段都会错误地带上那个设备变量。

**[L140–158](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L140-L158)**　`constant(c)` 生成空表与常数 c，`atom(a)` 生成一项系数 1 和常数 0。两种基础构造确定了后续统一的表示，求和时不用另写「常数在左边」或「变量在右边」的分支。

**[L159–173](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L159-L173)**　`affine(a, scale, offset)` 直接生成单变量形式。比例为 0 时返回 `Term::constant(offset)`，函数签名给的是 `Self`。这一步已经消除了对 a 的依赖，不需要先知道 a 是哪个阶段的值。

**[L174–188](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L174-L188)**　`as_constant()` 只有整张表为空时才返回 `Some`。`constant_part()` 则总能读到常数部分，`coeffs()` 只借出有序表。例如 `3a+5` 的常数部分是 5，整项却不能直接替换为 5。

**[L189–199](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L189-L199)**　`Term::stage` 在规范化后的键上取最大值，空表回到 `Jit`。因此 `Iv - Iv + Dim` 只要合并成功就能在主机求值。按原始语法树中曾出现过的最晚阶段分类，会错过这种机会。

**[L200–216](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L200-L216)**　`add` 克隆左侧系数表，右侧逐个键用 `checked_add` 合并，合到 0 当场删除。最后还要检查常数和。失败时丢弃临时表，原来两个借来的项不受影响，也不会泄露一份只合并了一半的结果。

**[L217–233](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L217-L233)**　`neg` 对每个系数和常数做 `checked_neg`，`sub` 先对右侧整体取负再加。`i64::MIN` 无法取负。即使数学上的 `MIN - MIN` 等于零，按这个求值次序也会先得到 `None`。这是用有限位宽换来的保守结果。

**[L234–248](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L234-L248)**　`mul_const` 把 0 倍直接化成常数零，非零倍才逐项做受检乘法。乘数的类型是整数，因此这套接口不会在两个未知量相乘时错误地保留线性形式。

**[L249–267](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L249-L267)**　`sign_canonical` 优先看排序后首项的系数符号，只有常数时才看常数。若为负就尝试整个取反，用于不受整体变号影响的判断。极端值使取反失败时保留原项，可能少合并一次，但没有把失败当作证明。

**[L268–280](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L268-L280)**　`as_single_affine` 要求表里恰有一个原子，才交出 `(atom, scale, offset)`。这让只处理单变量索引的上层可以明示拒绝多变量形式。常数也返回 `None`，要用前面的 `as_constant` 识别它。

**[L281–292](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L281-L292)**　`eval` 从常数开始，让外部闭包逐个解析原子，先检查系数乘值，再检查累加。缺一项、乘积溢出或中间和溢出都会沿 `?` 返回 `None`。表达式能构造成功，也仍有可能在某组实参上求不出值。

**[L293–309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L293-L309)**　`Predicate` 把相等、不为零、严格为正与可整除分成四类。对可能为负的项，`Nonzero` 和 `Positive` 的含义明显不同，例如 −1 满足前者。整除变体还携带正除数，构造时必须维护这条前提。

**[L310–321](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L310-L321)**　`eq(a,b)` 先形成差再统一符号。因此只要受检运算成功，`a == b` 与 `b == a` 就能以同一个零判断参与匹配。`nonzero` 也允许整体变号。比较使用的是规范后的项，调用方无需存一对左右操作数。

**[L322–327](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L322-L327)**　`lt(a,b)` 以 `Positive(b-a)` 表示。反向比较会把差变号，决定真假的信息恰在符号里，因而不能复用等式的符号归一化。若 `a == b`，差为零，严格比较返回假。

**[L328–339](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L328-L339)**　整数上的 `a <= b` 改写成 `a < b + 1`，实现真的先给 b 加一。这样能复用严格正判断，代价是在 `b = i64::MAX` 时，即使另一个操作数很小，构造也会先溢出。目标比所需范围更大时允许通过，这点与相等判断不同。

**[L340–354](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L340-L354)**　`divisible_by` 拒绝非正除数，再按正除数取欧几里得余数。每个系数独立约简，余数为零就丢掉该变量。比如 `6a + 9` 除以 3 的余数不依赖 a，即使 a 原本要等设备运行时才能知道也一样。

**[L355–364](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L355-L364)**　常数同样约简，随后把结果和除数一起装回。这里保证按系数约去整倍数，没有穷尽所有等价的整除式。例如模 3 下，a 和 2a 能否整除的答案总相同，但对应系数 1、2 在表里保持不同。去重时可能保留两个条件。

**[L365–372](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L365-L372)**　四种判断都委托给内部项求阶段。`stage` 回答数据最早何时齐备，编译器还可通过[已有前提或常量真值](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/obligation.rs#L142-L192)直接证明一个目标。反过来，阶段为 `Jit` 的常量假命题也不会因此被当成成立。

**[L373–386](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L373-L386)**　`Predicate::eval` 在项求值成功后才做等零、非零、严格正或余数比较。`Some(false)` 说明条件已被否定，`None` 表示没有得出布尔值。整除分支依赖正除数约束，直接拼装公开变体不经过构造器时也必须维护它。

**[L387–397](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L387-L397)**　`LaunchCheck` 将谓词与诊断原因一起带到 [`Validator`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/device_context.rs#L82-L90)。[编译器收集端](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/compiler/launch_checks.rs#L39-L75)按谓词匹配并保留不同来源，生成的[启动代码](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-macro/src/kernel_launcher_generator.rs#L1034-L1068)先推断网格再检查。最终[主机解释器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile/src/tile_kernel.rs#L1363-L1418)只接受 `Some(true)`，假和未解析各报一种错误。这里的通用求值器没有自行决定是否允许入队。

**[L398–417](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L398-L417)**　测试辅助函数 `dim` 把参数号和轴号装成原子。第一组分别用 `a+b` 与 `b+a` 检查顺序无关性，用 `a+a` 与 `2a` 检查同类项合并。断言直接比较两份构造结果，无需抽样代入某个尺寸。

**[L418–425](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L418-L425)**　`a-a` 要和常数零相等，还显式检查系数表为空。若只用某一组值计算结果，保留着零系数的表达式也可能算出零，却会在后续阶段判断中引入无用依赖。

**[L426–445](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L426-L445)**　两条路径分别构造 `(2a+b)+3` 与 `(b+3)+2a`，最后检查结构相同。既交换了两个变量的出现顺序，也改变了并入常数的时机。样例使用小系数，不要求发生中间溢出的不同构造顺序也能得到同一个 `Some`。

**[L446–461](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L446-L461)**　`affine(a,3,5)` 与先构造原子、再乘、再加的结果相等。第二条断言把系数改成 0，直接与常数 7 比较，锁定简化发生在构造阶段。

**[L462–475](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L462-L475)**　单变量投影正例取回原子、3 和 5。常量 7 与双变量和分别因为键数为 0 和 2 返回 `None`。它们仍然是有效的 `Term`，只是超出了这项投影接受的形状。

**[L476–483](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L476-L483)**　三个断言分别覆盖无原子、仅尺寸、尺寸加归纳变量。第三个里主机能确定一个加数仍然不够，另一项 `Iv(7)` 使整体推迟到 `Device`。

**[L484–496](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L484-L496)**　常数 `MAX + 1` 和把系数 2 再乘 `MAX` 分别碰到常数域与系数域的上界。两项都要求 `None`，使测试能区分真正的受检算法与悄悄回绕的结果。

**[L497–509](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L497-L509)**　调换两个不同维度在等式两边的位置，要求两次构造的谓词相等。它检查的是同一个问题能否被识别成同一个键，未假定这两个维度的运行时长度相等。

**[L510–516](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L510-L516)**　对 a 和 −a 分别构造非零判断，得到相同代表。这里用变号保持非零性，若把相同规则用到严格正判断，方向就会被错误地抹掉。

**[L517–527](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L517-L527)**　模 3 时，`6a+9` 的系数和常数都约成零，断言直接与零项生成的整除谓词比较。另外用除数 0 确认构造器会拒绝，即使被除项本身恰好为零。

**[L528–550](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L528-L550)**　对同一条「轴长非零」给出 128 和 0 两个环境，分别得到真与假。再询问并未提供的第 9 个参数、第 9 条轴，得到 `None`。将「没有尺寸」当成「尺寸为 0」会丢掉这份诊断区别。

**[L551–562](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L551-L562)**　当前块号和块的总数虽然都能以设备特殊寄存器的形式出现，但总数在主机确定网格时已经知道。测试同时对 `Atom` 和包成 `Term` 的结果检查阶段，防止封装过程中把二者混成同类。

**[L563–575](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L563-L575)**　`TileBlockId(0) < NumTileBlocks(0)` 与逆向不等式必须不同，整个条件仍含设备变量。用例验证表达与阶段。[快照中的编译器](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/passes/obligation.rs#L129-L140)已明确不把这条硬件事实预置为视图越界检查的证明。要证明块号能用于访问，尚缺网格块数与实际视图分区数的关系。

**[L576–596](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L576-L596)**　解析器把块号与总数分别设为 3、4，严格小于成立。把块号改成 4，恰落在上界就失败。这个人为提供的边界值检验的是严格性，无需启动一个真的越界线程块。

**[L597–611](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L597-L611)**　`TileCount` 测试比较第 0 个参数的轴 1 与第 1 个参数的轴 0，两边都按 32 切。构造 `ta <= tb` 后先检查阶段为 `Launch`。只有参数位置、轴号与块长，不必等实际块号出现。

**[L612–626](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L612-L626)**　模拟环境按两个不同的身份匹配，分别用 `(extent+31)/32` 求正尺寸上的向上取整。缺少匹配项则返回 `None`。除法在环境中完成，系数表只操作两个原子，未把取整误当成可分配的线性运算。

**[L627–644](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L627-L644)**　`ceil(128/32)=4`，`ceil(100/32)=4`，所以第一组通过。目标改成 96 就只有 3 块，第二组失败。最后固定参数和轴，仅改变块长 32 与 16，断言原子不同。块数相同并不保证尾块的有效元素也一样多。

**[L645–667](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L645-L667)**　换回根长度比较。`64 <= 64` 与 `64 <= 256` 通过，`128 <= 96` 失败，改用等号则第二组也失败。最后 `a <= a` 约成 `Positive(1)`，即便解析器对所有输入都给 `None`，也能直接得出真。

**[L668–679](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L668-L679)**　固定根长度为 256，只换除数，除以 64 余 0，除以 100 余 56。这里验证具体环境下的最终真值，与前面只比较规范表示的整除测试互补。

</details>

<details>
<summary>按函数名查定义（40 项）</summary>

## 直接查定义

[`Atom::stage` L117](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L117-L125) · [`Term::constant` L142](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L142-L147) · [`Term::atom` L150](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L150-L157) · [`Term::affine` L162](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L162-L172) · [`Term::as_constant` L175](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L175-L177) · [`Term::coeffs` L180](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L180-L182) · [`Term::constant_part` L185](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L185-L187) · [`Term::stage` L192](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L192-L198) · [`Term::add` L202](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L202-L215) · [`Term::neg` L218](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L218-L227) · [`Term::sub` L230](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L230-L232) · [`Term::mul_const` L235](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L235-L247) · [`Term::sign_canonical` L253](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L253-L266) · [`Term::as_single_affine` L273](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L273-L279) · [`Term::eval` L283](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L283-L290) · [`Predicate::eq` L313](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L313-L315) · [`Predicate::nonzero` L318](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L318-L320) · [`Predicate::lt` L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L324-L326) · [`Predicate::le` L336](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L336-L338) · [`Predicate::divisible_by` L344](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L344-L363) · [`Predicate::stage` L366](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L366-L371) · [`Predicate::eval` L375](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L375-L384) · [`tests::dim` L402](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L402-L404) · [`tests::like_terms_combine_and_order_is_irrelevant` L409](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L409-L416) · [`tests::like_terms_cancel_to_drop_zero_coefficients` L419](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L419-L424) · [`tests::confluence_two_build_orders_agree` L427](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L427-L444) · [`tests::affine_consolidates_scale_var_offset` L447](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L447-L460) · [`tests::as_single_affine_projects_only_single_var_forms` L465](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L465-L474) · [`tests::stage_is_max_over_atoms` L477](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L477-L482) · [`tests::overflow_bails_to_none` L487](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L487-L495) · [`tests::equality_is_symmetric_after_canonicalization` L500](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L500-L508) · [`tests::nonzero_is_sign_invariant` L511](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L511-L515) · [`tests::divisibility_reduces_coefficients_mod_divisor` L518](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L518-L526) · [`tests::eval_resolves_atoms_and_decides` L531](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L531-L549) · [`tests::special_register_stages` L554](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L554-L561) · [`tests::lt_is_the_hardware_axiom_and_directional` L564](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L564-L574) · [`tests::lt_evaluates_strictly` L577](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L577-L595) · [`tests::tile_count_evaluates_ceil_div_in_the_root_frame` L598](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L598-L643) · [`tests::le_admits_equality_and_larger_and_rejects_smaller` L646](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L646-L666) · [`tests::eval_divisibility` L669](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-async/src/predicate.rs#L669-L678)

</details>
