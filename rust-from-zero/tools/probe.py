#!/usr/bin/env python3
"""第 9 天。只在临时目录编译上游源码片段和测试，不改动快照。"""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
UPSTREAM = ROOT / "upstream"
DTYPE = "cuda-core/src/dtype.rs"
REPR = "cuda-repr/src/lib.rs"
EXE = ".exe" if os.name == "nt" else ""


def snapshot_file(name, manifest):
    # Git blob IDs cover the object header and contents. Undo Windows checkout CRLF.
    data = (UPSTREAM / name).read_bytes().replace(b"\r\n", b"\n")
    header = f"blob {len(data)}\0".encode("ascii")
    if hashlib.sha1(header + data).hexdigest() != manifest["blobs"][name]:
        raise ValueError(f"快照校验失败，请恢复上游原件 {name}")
    return data


def excerpt(source):
    """Copy real definitions and tests verbatim, excluding half and bytemuck."""
    def region(start, stop):
        left = source.index(start)
        return source[left:source.index(stop, left)]

    return "\n".join([
        region("use std::fmt", "// -----"),
        region("/// FP4 E2M1FN format", "/// 4-bit signless"),
        region("/// Runtime identifier", "/// A primitive type"),
        region("#[cfg(test)]\nmod tests", "    #[test]\n    fn dtype_trait_associated_constants"),
        region("    #[test]\n    fn packed_f4_pair_nibble_order", "    // Compile-time verification"),
        "}\n",
    ])


def run_tests(work, label, code, count, expect_failure=False):
    print(f"\n{label}", flush=True)
    (work / "dtype.rs").write_bytes(code.encode("utf-8"))
    binary = work / ("probe" + EXE)
    subprocess.run(["rustc", "--edition=2021", "--test", "dtype.rs", "-o", binary],
                   cwd=work, check=True)
    result = subprocess.run([binary, "--test-threads=1"], cwd=work,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            encoding="utf-8", errors="replace")
    if expect_failure:
        if (result.returncode == 101 and "low nibble of 0x42" in result.stdout
                and f"{count - 1} passed; 1 failed" in result.stdout):
            print("新测试捕获 0x42 的错误。低四位应为 2，故障版本读到了 4。")
            return
    elif result.returncode == 0 and f"{count} passed; 0 failed" in result.stdout:
        print(result.stdout.strip())
        return
    raise RuntimeError(f"测试结果与预期不符。\n{result.stdout}")


def main():
    os.environ["PATH"] = str(Path.home() / ".cargo" / "bin") + os.pathsep + os.environ.get("PATH", "")
    os.environ.setdefault("RUSTUP_TOOLCHAIN", "stable")
    manifest = json.loads((UPSTREAM / "SNAPSHOT.json").read_text(encoding="utf-8"))
    original = snapshot_file(DTYPE, manifest)
    representation = snapshot_file(REPR, manifest)
    patch = (ROOT / "contribution/1503.patch").read_bytes().replace(b"\r\n", b"\n")
    print(f'上游 {manifest["commit"][:12]} 的两个源文件校验通过。', flush=True)
    with tempfile.TemporaryDirectory(prefix="cuda-rust-probe-") as name:
        work = Path(name)
        (work / "lib.rs").write_bytes(representation)
        subprocess.run(["rustc", "--edition=2021", "--crate-name=cuda_repr",
                        "--crate-type=lib", "lib.rs"], cwd=work, check=True)
        print("cuda-repr 原始库编译通过。")
        target = work / DTYPE
        target.parent.mkdir(parents=True)
        target.write_bytes(original)
        for flags in (["--check"], []):
            subprocess.run(["git", "apply", *flags, "--include=" + DTYPE, "-"],
                           cwd=work, input=patch, check=True)
        print("git apply --check 通过，已在临时副本应用 1503.patch。")
        before = excerpt(original.decode("utf-8"))
        after = excerpt(target.read_text(encoding="utf-8"))
        run_tests(work, "上游原始片段", before, 6)
        run_tests(work, "加入候选补丁，覆盖全部 256 种字节", after, 7)

        # Negative control: the two original samples (0xC3, 0xAB) miss this fault.
        def inject_fault(code):
            correct = "f4e2m1fn(self.0 & 0x0F)"
            if code.count(correct) != 1:
                raise ValueError("找不到唯一的 low() 片段，请检查快照。")
            return code.replace(correct, "if self.0 == 0x42 { self.high() } else { " + correct + " }")

        run_tests(work, "模拟故障时只在 0x42 读错低四位。旧测试仍会通过。", inject_fault(before), 6)
        run_tests(work, "同一故障交给新测试，预期能检出。", inject_fault(after), 7, True)
    print("完成。仅验证选取的 CPU 逻辑，未构建完整 cuda-core，也未运行 GPU。")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, RuntimeError, subprocess.CalledProcessError) as error:
        print(f"实验中止，请检查 Git、Rust stable 与快照。\n{error}", file=sys.stderr)
        sys.exit(1)
