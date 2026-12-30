# oxide-tile-provider-sys · 何时重跑 bindgen

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider-sys/build.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs) · 171 行 · 9 段 · 4 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

默认构建读取仓库中的绑定。只有重新生成时才需要外部头文件，因此本地头文件版本不一定等于当前编入的 ABI。　[L1–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L1-L20)

<details>
<summary>逐段核对原文（9 段）</summary>

## 按源码顺序

**[L1–20](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L1-L20)**　文件顶部纠正了旧说明中的一个易错点。外部头用于再生绑定，缺省可以直接使用检入的 src/bindings.rs。

**[L21–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L21-L35)**　两个环境变量负责定位和验证策略。相对路径、受管理副本和生成警告集中定义，预发布 ABI 的风险会留在再生成的源文件里。

**[L36–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L36-L46)**　main 跟踪输入环境、锁、构建脚本和检入副本。即使不用新头，也先读锁拿 ABI 版本，输出统一放到本次构建目录。

**[L47–59](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L47-L59)**　头存在时先核对内容，再让 bindgen 按三个名字模式只生成暴露的 C 接口。所有枚举用 newtype。若对端发来未知整数，运行时仍有机会输出明确错误。

**[L60–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L60-L77)**　明确派生 Debug、Default、Copy 并请求布局测试。导出 include 路径供下游发现。没有传入头目录时复制绑定，同一 include! 路径对后续 Rust 代码透明。复制分支没有再次解析头或重新生成布局。

**[L78–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L78-L97)**　locate_header 把未设置和空字符串解释为使用默认副本。有值但找不到那份头时报错，避免本想测试新头却无声地退回旧绑定。

**[L98–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L98-L120)**　Lock::read 只提取 sha256 和 abi_version。它逐行找等号、取第一行同名键、去首尾空白和引号，不处理 TOML 表作用域或转义。锁中其他记录仅供追溯。

**[L121–140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L121-L140)**　check_pin 读原始字节计算指纹，默认不一致会终止。这里的保证是构建输入是否与记录一致，不覆盖运行中的汇编器与动态库是否配套。

**[L141–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L141-L171)**　逐行寻找以特定前缀开头的三段宏定义，去掉小写 u 再转成整数。拼出的版本与锁不同仍会报错。相同数值若换成脚本不认识的宏格式，也会在这里失败。

</details>
