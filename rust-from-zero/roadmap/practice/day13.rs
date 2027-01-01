/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 13 · 给 f64 设计归约与扫描测试 · #2034
// 写 inclusive，用 f64 累加每一个包含当前项的前缀。另写 to_bits 和 from_bits 的负零往返断言。
// 交 f32 与 f64 的类型检查结果、CPU 参考和待验证的设备用例。位级搬运与数值转换要区分。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn inclusive(x: &[f64]) -> Vec<f64> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(inclusive(&[0.5, -1., 2.]), [0.5, -0.5, 1.5]);
    assert!(inclusive(&[]).is_empty());
}

#[test]
fn edge() {
    assert_eq!(inclusive(&vec![1.; 64])[63], 64.);
    assert_eq!(inclusive(&[16777216., 1.])[1], 16777217.);
}
