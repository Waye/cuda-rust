/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 08 · 一个线程负责哪个元素 · #811
// 写 grid，返回覆盖 n 个元素所需的块数。块宽 0 返回 None。避免上取整时加法溢出。
// 说明为什么 1025 项发 4 块、每块 256 个线程会漏掉最后一项，越界检查却可能通过。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn grid(n: usize, b: usize) -> Option<usize> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(grid(1025, 256), Some(5));
    assert_eq!(grid(256, 256), Some(1));
}

#[test]
fn edge() {
    assert_eq!(grid(3, 0), None);
    assert_eq!(grid(0, 8), Some(0));
    assert_eq!(grid(usize::MAX, 1), Some(usize::MAX));
}
