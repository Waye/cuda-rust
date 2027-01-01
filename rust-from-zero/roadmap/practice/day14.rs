/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 14 · 第二周验收 · 归约小工程 · #2034
// 写分组求和，每 32 项一组，保留最后不足一组的值。空数组不产生组。
// 交一个 main、正确性报告、设备限制和一张线程分工图。选 #811 或 #2034 写五句技术总结。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn groups(x: &[i32]) -> Vec<i32> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(groups(&[1; 33]), [32, 1]);
    assert!(groups(&[]).is_empty());
}

#[test]
fn edge() {
    assert_eq!(groups(&[2; 32]), [64]);
    assert_eq!(groups(&[-1; 31]), [-31]);
}
