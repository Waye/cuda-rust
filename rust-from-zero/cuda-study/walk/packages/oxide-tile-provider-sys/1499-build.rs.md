# provider-sys 构建 · 只读 README 会多装什么

[逐段目录](../../README.md) · [`cuda-oxide/crates/oxide-tile-provider-sys/build.rs`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs) · 171 行 · 9 段 · 4 个 Rust 函数或声明

同包　[Cargo.toml](Cargo.md) · [lib.rs](README.md)

## 按源码顺序

**[L1–14](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L1-L14)**　文件开头先点明两种模式。环境变量为非空时，从编译器头重新生成。未设时直接使用树内的 src/bindings.rs。两者都面向相同 OUT_DIR 文件。

**[L15–35](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L15-L35)**　集中保存两个环境名、相对头路径和已有绑定路径。生成横幅明确预发布 0.0.1 的兼容风险，不能把名字稳定等同于字段布局稳定。

**[L36–46](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L36-L46)**　`main` 通知 Cargo 环境、锁、已有绑定和构建脚本的变化都应触发重跑。两种模式都先读锁，输出目的路径也相同。

**[L47–70](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L47-L70)**　找到头后先验 pin，bindgen 只选择 TileIR 类型、tileir_ 函数和 TILEIR_ 常量。枚举用 newtype 以容纳未知编号，开启布局测试，并把头的父目录作为构建信息输出。

**[L71–77](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L71-L77)**　无头配置时复制已有绑定，既不会重新生成也没有调用 check_pin 重新核对外部头。两条路径最后都把锁里的 ABI 版本作为构建信息报告。

**[L78–97](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L78-L97)**　`locate_header` 把空环境值当作未配置。一旦显式给出目录却找不到目标文件就 panic。错误配置不会悄悄切回旧绑定。

**[L98–120](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L98-L120)**　`Lock::read` 逐行按第一个等号切分，取名字匹配的首个值，去空白与引号。只读 sha256、abi_version，未按 TOML 表作用域解析，也没有读取 header_revision 作为判断依据。

**[L121–140](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L121-L140)**　`check_pin` 先算头文件原始字节摘要。不一致通常中止，显式 unpinned 才把这一步降为警告。即使内容只变了换行，也应意识到这是原始字节比较。

**[L141–171](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/oxide-tile-provider-sys/build.rs#L141-L171)**　再按固定宏前缀解析三段版本，去掉末尾 u，格式化成版本字符串。缺任何一项或版本不同都中止。前缀匹配严格，不能假设能解析任意合法 C 预处理写法。
