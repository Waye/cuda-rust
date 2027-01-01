/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 28 · 提交前复核与面试演示 · #2034
// 处理配对时间，返回候选严格更快的对数。空输入、样本数不同或零耗时返回 None。不要将并列计作胜出。
// 一个最小可复现工程、一页报告和一份待人工复核的建议。上游已有修复时交补测结论。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn wins(base: &[u64], candidate: &[u64]) -> Option<usize> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(wins(&[10, 10, 10], &[9, 10, 11]), Some(1));
}

#[test]
fn edge() {
    assert!(wins(&[], &[]).is_none());
    assert!(wins(&[1], &[0]).is_none());
    assert!(wins(&[1], &[1, 2]).is_none());
}
