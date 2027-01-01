/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 19 · 从 FragmentC 追到写回 · #1914
// 写一个教学用 2×8 槽位覆盖检查，只有 16 个槽各写一次才通过。越界、漏写、重复都要拒绝。
// 列 NVFP4 与 MXF4 的来源信息、结果类型、写回方式。槽位通过不能证明真实寄存器布局正确。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn covers(slots: &[usize]) -> bool {
    todo!()
}

#[test]
fn sample() {
    let mut s = (0..16).rev().collect::<Vec<_>>();
    assert!(covers(&s));
    s[0] = 0;
    assert!(!covers(&s));
}

#[test]
fn edge() {
    assert!(!covers(&[16]));
    assert!(!covers(&[]));
}
