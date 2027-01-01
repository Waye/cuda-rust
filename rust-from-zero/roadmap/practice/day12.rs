/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 12 · 整数归约的指令选择 · #811
// 写一个保守的候选选择器。练习里仅当目标已确认支持、32 个 lane 全部有效且是 u32 加法时选专用路径。
// 给出正确性和计时两张表。不要把 u32 的结果直接套在 Qwen 的浮点注意力上。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn native(supported: bool, mask: u32, u32_sum: bool) -> bool {
    todo!()
}

#[test]
fn sample() {
    assert!(native(true, u32::MAX, true));
    assert!(!native(true, 0xffff, true));
}

#[test]
fn edge() {
    assert!(!native(false, u32::MAX, true));
    assert!(!native(true, u32::MAX, false));
}
