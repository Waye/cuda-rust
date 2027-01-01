/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 27 · 结课项目 · 两套写法同一基准 · #107
// 写稳定的 softmax 加权和参考，空输入、非有限输入或长度不同返回 None。使用 f64 和最大值平移。
// 交原始数据、误差、耗时中位数与四分位、峰值显存、不能比较的部分。不能把不同算子互相算提速。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn weighted(s: &[f64], v: &[f64]) -> Option<f64> {
    todo!()
}

#[test]
fn sample() {
    let y = weighted(&[1000., 1000. + 2f64.ln()], &[2., 8.]).unwrap();
    assert!((y - 6.).abs() < 1e-10);
}

#[test]
fn edge() {
    assert!(weighted(&[], &[]).is_none());
    assert!(weighted(&[0.], &[]).is_none());
    assert!(weighted(&[f64::NAN], &[1.]).is_none());
}
