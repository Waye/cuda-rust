/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 17 · 共享内存与异或重排 · #1337
// 按 32 个 bank、每个 4 字节的教学模型，返回 32 个 lane 分别读第 lane 行第 0 列时触及的不同 bank 数。参数 stride 按 f32 元素计，限制在 1 到 64。
// 画一张 bank 分布图，标注模型假设。不能只用 bank 数推断内核提速。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn banks(stride: usize) -> usize {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(banks(32), 1);
    assert_eq!(banks(33), 32);
}

#[test]
fn edge() {
    assert_eq!(banks(2), 16);
    assert_eq!(banks(4), 8);
}
