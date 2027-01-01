/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 25 · 为不同形状保存调优结果 · #1517
// 给出若干配置的奇数个微秒样本，忽略空组、偶数组和含 0 的组。返回最小中位数的原配置下标，平局取首项。
// 找到一组单次最快却输掉中位数的输入，解释为什么自动调优记录不同于编译缓存。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn winner(samples: &[Vec<u64>]) -> Option<usize> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(winner(&[vec![1, 99, 98], vec![5, 4, 6]]), Some(1));
}

#[test]
fn edge() {
    assert_eq!(winner(&[vec![], vec![0], vec![1, 2]]), None);
    assert_eq!(winner(&[vec![2], vec![2]]), Some(0));
}
