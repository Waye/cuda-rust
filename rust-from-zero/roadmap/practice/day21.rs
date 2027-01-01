/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 21 · 第三周验收 · 跨块因果注意力 · #1337
// 按每块 64 项返回因果查询行可见的各块有效长度，输出按键块从早到晚排列。练习行号从零起，范围 0 至 4095。
// 提交最大值、分母、加权和三条轨迹和双缓冲时序图。解释第 64 行为何应看到 65 个位置。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn visible(row: usize) -> Vec<usize> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(visible(63), [64]);
    assert_eq!(visible(64), [64, 1]);
}

#[test]
fn edge() {
    assert_eq!(visible(130), [64, 64, 3]);
    assert_eq!(visible(0), [1]);
}
