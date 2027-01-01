/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 07 · 第一周验收 · 固定地址重放 · #107
// 写 replayable，在不更新图节点的保守模型中，只有地址相同且有效长度不超过容量时允许重放。
// 提交一页说明，画出参数槽、缓冲区、事件的寿命。50 次持平，超过 50 次才有净节省。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn replayable(old: usize, new: usize, len: usize, cap: usize) -> bool {
    todo!()
}

#[test]
fn sample() {
    assert!(replayable(1, 1, 32, 32));
    assert!(!replayable(1, 2, 32, 32));
}

#[test]
fn edge() {
    assert!(!replayable(1, 1, 33, 32));
}
