# cutile-compiler · 外部库什么时候使旧代码失效

[逐段目录](../../README.md) · [`cutile-rs/cutile-compiler/src/tile_library.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs) · 563 行 · 15 段 · 29 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

库路径告诉工具去哪里链接，内容摘要用于识别版本，文件状态用于检查编译期间是否发生替换。　[L115–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L115-L131)

<details>
<summary>逐段核对原文（15 段）</summary>

问一个实际问题，同一份库从默认项和启动选项各出现一次，需要加载两份设备全局变量吗？沿路径规范化、依赖摘要、启动点检查读下来，可以看出这是身份和生命周期问题。还要看实际是否存在外部调用。

## 按源码顺序

**[L1–33](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L1-L33)**　外部声明只给函数名，具体 .tilelib 由宿主选择。进程默认值和本次附加项归并。代码提供者可在链接时动态生成代码，其读取的其他文件和设置也会影响结果。

**[L34–76](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L34-L76)**　`TileLibrarySpec::new` 只收路径，稍后相对编译时的工作目录解释。dependency 增加文件，setting 按键写入有序表。设置参与缓存身份，并不会自动作为参数交给 tileiras。

**[L77–114](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L77-L114)**　`set_default_tile_libraries` 整体替换并推进世代。add_default_tile_library 先用完整 spec 比较，已有项就返回。default_tile_libraries 在读锁内复制，读取世代只用一个原子操作。

**[L115–131](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L115-L131)**　`TileLibrary` 中的路径用于链接，摘要用于身份，stamps 用于之后验证读到和链到的是否仍一致。三者解决不同时间点的问题。

**[L132–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L132-L171)**　`FileStamp::of` 收集长度和修改时间。Unix 额外读取设备、inode 和状态变化时间。本机 Windows 的非 Unix 分支把后两项设为 None。保留时间和长度替换同一路径时，[实测有 127/128 项仍来自旧版本](../../tilelib-lab.md#replace)。

**[L172–190](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L172-L190)**　`settled` 检查距变更是否至少两秒。时间未知或在未来不算稳定。file_stamp 只取元数据。两秒门槛限制摘要缓存，启动点另有直接按文件戳比较的路径。

**[L191–236](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L191-L236)**　`hash_file` 拒绝非文件并给出配置线索。先取戳，在锁中查原始路径与戳是否命中。未命中才规范化路径，读取并求内容摘要。仅当文件稳定时记入表，避免持表锁做长时间读。

**[L237–269](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L237-L269)**　put 先写长度再放内容，防止相邻变长字段边界混淆。resolve_tile_libraries 按规范路径归并，依赖也单独规范化。原始路径与戳另外保留供后续检查。

**[L270–309](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L270-L309)**　同一库在两个 spec 中给同一设置不同取值会报错。按有序集合写入库内容、依赖路径与内容、设置键值。输入顺序和重复路径不应增加无谓特化。

**[L310–348](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L310-L348)**　`link_tile_libraries` 把解析动作作为闭包给 link。没有外部被调函数就返回空集合。有外部调用而没配库时列出函数名。已配库才求具体链接列表。

**[L349–382](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L349-L382)**　`tile_libraries_digest` 对有序库路径和单库摘要再归并，没库返回 None。TileLibraryStamps::unchanged 逐文件查元数据，缺一个即返回 false。

**[L383–427](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L383-L427)**　`TileLibrarySnapshot::new` 同时记默认库世代和解析结果，出错也先保存。digest 在没有有效列表时可返回 None，link 真需要库时才把具体错误暴露给调用者。

**[L428–454](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L428-L454)**　files_unchanged 看文件，unchanged 另比世代。without_files 丢去文件列表，保留默认库世代，使无外部调用的热路径不必逐文件查询。

**[L455–511](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L455-L511)**　测试只用临时文件。a、sub/../a、b 应归并为按名排列的两项。下一例把静态库改成含依赖和设置的提供者，再分别更改设置和依赖内容，摘要应改变。

**[L512–563](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L512-L563)**　双配置冲突、路径不存在和路径实际是目录各有诊断。默认项重复加入不改变世代，随后恢复原列表。最后分别改依赖和主文件，核对两个快照都能检测到变化。

</details>

<details>
<summary>按函数名查定义（29 项）</summary>

## 直接查定义

[`TileLibrarySpec::new` L52](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L52-L58) · [`TileLibrarySpec::dependency` L63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L63-L66) · [`TileLibrarySpec::setting` L71](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L71-L74) · [`set_default_tile_libraries` L87](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L87-L91) · [`add_default_tile_library` L96](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L96-L103) · [`default_tile_libraries` L106](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L106-L108) · [`default_tile_libraries_generation` L111](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L111-L113) · [`FileStamp::of` L153](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L153-L170) · [`FileStamp::settled` L174](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L174-L184) · [`file_stamp` L187](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L187-L189) · [`hash_file` L198](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L198-L235) · [`put` L237](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L237-L240) · [`resolve_tile_libraries` L247](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L247-L308) · [`link_tile_libraries` L314](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L314-L319) · [`link` L324](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L324-L347) · [`tile_libraries_digest` L351](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L351-L366) · [`TileLibraryStamps::unchanged` L376](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L376-L380) · [`TileLibrarySnapshot::new` L403](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L403-L408) · [`TileLibrarySnapshot::digest` L413](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L413-L418) · [`TileLibrarySnapshot::link` L421](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L421-L426) · [`TileLibrarySnapshot::files_unchanged` L431](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L431-L436) · [`TileLibrarySnapshot::unchanged` L440](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L440-L442) · [`TileLibrarySnapshot::without_files` L447](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L447-L452) · [`tests::scratch` L459](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L459-L465) · [`tests::libraries_are_canonicalized_sorted_and_merged` L468](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L468-L488) · [`tests::dependencies_and_settings_are_key_material` L491](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L491-L510) · [`tests::conflicting_settings_and_missing_files_are_errors` L513](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L513-L529) · [`tests::adding_a_default_library_twice_changes_nothing` L535](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L535-L547) · [`tests::stamps_notice_a_rebuilt_library` L550](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cutile-rs/cutile-compiler/src/tile_library.rs#L550-L562)

</details>
