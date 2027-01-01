/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 26 · Oxide × cuTile 设备互调 · #811
// 实现按 32 项分组求和的查询。只处理完整分组，越界或落在不足 32 项的末组时返回 None。
// 讲清第 37 项属于第 1 组 lane 5，为什么对输入 0..128 得到 1520。保存一个错组反例。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn at(x: &[u32], p: usize) -> Option<u32> {
    todo!()
}

#[test]
fn sample() {
    let x = (0..128).collect::<Vec<_>>();
    assert_eq!(at(&x, 37), Some(1520));
    assert_eq!(at(&x, 31), Some(496));
}

#[test]
fn edge() {
    assert!(at(&[1; 33], 32).is_none());
    assert!(at(&[1; 32], 32).is_none());
}
