/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 16 · 跟踪 CuTe 翻译器的公共逻辑 · #2023
// 写兼容性检查，比较两组有序的操作名与结果类型对，返回首处差异下标。一边先结束也算差异。
// 对照 #2024，列出重构前后必须保持的行为。只有代码复用证据时不报性能提升。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn first_diff(a: &[(&str, &str)], b: &[(&str, &str)]) -> Option<usize> {
    todo!()
}

#[test]
fn sample() {
    let x = [("add", "i32")];
    assert_eq!(first_diff(&x, &x), None);
    assert_eq!(first_diff(&x, &[]), Some(0));
}

#[test]
fn edge() {
    assert_eq!(
        first_diff(&[("a", "i32"), ("b", "f32")], &[("a", "i32"), ("b", "i32")]),
        Some(1)
    );
}
