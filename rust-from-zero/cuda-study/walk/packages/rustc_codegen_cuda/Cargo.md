# rustc_codegen_cuda · 为什么单独编一个 dylib

[逐段目录](../../README.md) · [`cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml`](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml) · 63 行 · 6 段 · 0 个 Rust 函数或声明

同包　[lib.rs](README.md)

## 按源码顺序

**[L1–17](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L1-L17)**　这个包的角色是供 rustc 加载的统一主机和设备后端。清单用 `dylib`，并放了一个空的 `[workspace]` 把依赖解析和构建隔离出来。查编译错误时要先辨认正在使用哪份锁文件。

**[L18–22](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L18-L22)**　Windows 写 COFF 需要树内实现。这里从这个图的根打补丁，让后端直接使用的 `oxide-artifacts` 与通过 mir-importer 到达的那份统一。清单注释提到 finalizer，但本快照中 cargo tree 显示 cuda-artifact-finalizer 自身没有到 oxide-artifacts 的依赖路径。见[补丁的解析实测](../../../map/cargo-lab.md)。与 [外层使用注册表](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/Cargo.toml#L115-L121) 对照，两处都在维护各自图里的类型一致性。

**[L23–38](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L23-L38)**　引入 MIR 导入、降低、方言、LLVM 导出和保留符号。Tile 描述从元数据函数的 MIR 读回。artifact 启用 object-write，最终编译策略交给能动态加载编译库的 finalizer，构建端不必链接 libcuda 驱动。

**[L39–50](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L39-L50)**　独立 workspace 不能直接继承外层依赖。Pliron 与其 derive 手写同一精确版本，周边 linkme、combine 等也要同步。这里实际支付的成本是升级时有第二处要改。

**[L51–57](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L51-L57)**　在 Cargo 依赖里找不到 rustc 内部包也合理。`extern crate`、工具链私有组件和 rust-analyzer 的 rustc_private 标记分别服务编译、加载和编辑体验。

**[L58–63](https://github.com/Waye/cuda-rust/blob/b6464743ab49bf4fc058e22fd180bc52c0556fcd/cuda-oxide/crates/rustc-codegen-cuda/Cargo.toml#L58-L63)**　注释把后端调试库量级写作约 207 MB。反复校验其内容时独立优化 sha2。Windows 构建配置需要另看实际驱动命令，这个注释限定了非 Windows 的 dev 路径。
