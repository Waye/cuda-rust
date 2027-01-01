/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 01 · 从 Vec 到设备切片 · #1503
// 写 shifted，输入 &[i32] 和偏移量，返回新 Vec。输入与结果都要能在调用后独立使用。
// 画清谁拥有输出。加一条原输入保持不变的测试。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn shifted(x: &[i32], k: i32) -> Vec<i32> {
    todo!()
}

#[test]
fn sample() {
    let x = vec![-1, 2];
    assert_eq!(shifted(&x, 3), [2, 5]);
    assert_eq!(x, [-1, 2]);
}

#[test]
fn edge() {
    assert!(shifted(&[], 1).is_empty());
}
