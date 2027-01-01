/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 10 · 追踪 LLVM 导出和平台差异 · #1977
// 为向外部工具传递的空输出文件名写平台选择函数，分别用 Windows 与 Unix 测试。
// 记录工具版本、路径、退出码、标准错误。没有 llvm-as 时只提交选择逻辑与待测步骤。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn null_target(windows: bool) -> &'static str {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(null_target(true), "NUL");
}

#[test]
fn edge() {
    assert_eq!(null_target(false), "/dev/null");
}
