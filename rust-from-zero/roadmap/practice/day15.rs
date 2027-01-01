/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 15 · CuTe 坐标到物理地址 · #2023
// 给行列坐标、二维形状和步幅，返回合法元素偏移，越界或算术溢出返回 None。
// 交地址表和一个别名反例，说明逻辑元素数与需要的存储跨度。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn offset(p: (usize, usize), shape: (usize, usize), s: (usize, usize)) -> Option<usize> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(offset((1, 1), (2, 3), (1, 2)), Some(3));
    assert_eq!(offset((1, 1), (2, 3), (3, 1)), Some(4));
}

#[test]
fn edge() {
    assert_eq!(offset((2, 0), (2, 3), (3, 1)), None);
    assert_eq!(offset((1, 1), (2, 3), (usize::MAX, 1)), None);
}
