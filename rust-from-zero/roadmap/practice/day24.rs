/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 24 · 磁盘命中为什么仍会编译 · #1811
// 实现教学缓存匹配。元组为源码标识、目标架构、选项、前端版本、形状。仅逐字段相同才命中。
// 交三列启动时间和命中证据。模拟汇编器记录单列，不外推到真实 GPU。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn hit(a: (&str, u32, &str, u32, usize), b: (&str, u32, &str, u32, usize)) -> bool {
    todo!()
}

#[test]
fn sample() {
    let a = ("v", 120, "opt", 1, 32);
    assert!(hit(a, a));
    assert!(!hit(a, ("v", 120, "opt", 1, 33)));
}

#[test]
fn edge() {
    assert!(!hit(("v", 120, "opt", 1, 32), ("v", 120, "opt", 2, 32)));
}
