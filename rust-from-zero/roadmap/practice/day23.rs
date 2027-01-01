/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 23 · 扫描与稳定排名 · #1658
// 返回每个原元素的零起始稳定名次。同键按原位置从小到大分配，结果为逆映射。
// 给出原下标、排序名次、专家槽三张表。另报补齐开销，不能只报排序核心。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn rank(k: &[u32]) -> Vec<usize> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(rank(&[2, 0, 2, 1, 0]), [3, 0, 4, 2, 1]);
}

#[test]
fn edge() {
    assert_eq!(rank(&[7; 3]), [0, 1, 2]);
    assert!(rank(&[]).is_empty());
}
