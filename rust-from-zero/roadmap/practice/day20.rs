/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 20 · 把低精度尺度与浮点误差拆开 · #1914
// 给等长非空有限 f64 数组，返回最大绝对误差和首个达到该误差的位置。拒绝非有限值、差值溢出、空输入和长度不等。
// 记录误差坐标与放大倍数。写明完整 Qwen 模型是否验证。不得据此宣称上游存在同一故障。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn peak(a: &[f64], b: &[f64]) -> Option<(usize, f64)> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(peak(&[1., 2.], &[64., 128.]), Some((1, 126.)));
    assert_eq!(peak(&[1., 2.], &[0., 1.]), Some((0, 1.)));
}

#[test]
fn edge() {
    assert!(peak(&[0.], &[]).is_none());
    assert!(peak(&[f64::NAN], &[0.]).is_none());
    assert!(peak(&[], &[]).is_none());
}
