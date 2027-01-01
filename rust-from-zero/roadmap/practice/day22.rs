/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 22 · cuTile 从 SAXPY 读起 · #1517
// 实现分块 y = a × x + y。两边等长且块宽非零时返回结果，尾块不得漏项。否则返回 None。
// 交逐线程与整块版本对照，解释为什么原例公式不同。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn saxpy(a: f32, x: &[f32], y: &[f32], tile: usize) -> Option<Vec<f32>> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(
        saxpy(3., &[1., 2., 3.], &[1.; 3], 2).unwrap(),
        [4., 7., 10.]
    );
}

#[test]
fn edge() {
    assert!(saxpy(1., &[], &[1.], 1).is_none());
    assert!(saxpy(1., &[], &[], 0).is_none());
}
