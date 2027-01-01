/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 03 · 穷举 FP4 打包顺序 · #1503
// 写 unpack，按低位、高位返回两个 4 位整数。用位运算实现，用除法和取余构造独立参考。
// 交一个最小反例，说明只验证往返可能遗漏成对错误。区分 FP4 子问题与布尔值策略。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn unpack(b: u8) -> (u8, u8) {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(unpack(0x42), (2, 4));
}

#[test]
fn edge() {
    for b in 0..=255u8 {
        assert_eq!(unpack(b), (b % 16, b / 16));
    }
}
