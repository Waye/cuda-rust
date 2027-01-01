/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 11 · 手写 Warp 蝶形归约 · #811
// 模拟非空、长度为 2 的幂且不超过 32 的整数 Warp，对每个 lane 返回归约和。非法长度返回 None。每轮用旧数组读、新数组写。
// 给出 496、1520、2544、3568 四个期望值，解释全 Warp 与子组路径为何不能无条件共用。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn butterfly(x: &[u32]) -> Option<Vec<u32>> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(butterfly(&[1, 2, 3, 4]).unwrap(), vec![10; 4]);
    assert!(butterfly(&[1, 2, 3]).is_none());
}

#[test]
fn edge() {
    assert_eq!(
        butterfly(&(0..32).collect::<Vec<_>>()).unwrap(),
        vec![496; 32]
    );
}
