/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 06 · 给租约跟踪做最小基准 · #1786
// 用遍历计数模拟同一缓冲区连续注册 N 次、每次完整检查旧条目的最坏情况。返回累计比较次数。
// 验证 512 次完整扫描共 130816 次比较，写出与 #1787 的差异及假设的失效场景。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn comparisons(n: usize) -> usize {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(comparisons(0), 0);
    assert_eq!(comparisons(3), 3);
}

#[test]
fn edge() {
    assert_eq!(comparisons(512), 130816);
}
