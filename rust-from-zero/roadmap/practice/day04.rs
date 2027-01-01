/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 04 · 追踪借用与释放 · #1786
// 写 can_reuse，只有所有待等事件都完成且没有活跃写者才返回 true。空事件表表示无需等待。
// 给出一次错误复用时间线，指出简化布尔模型遗漏的跨流顺序。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn can_reuse(events: &[bool], writer: bool) -> bool {
    todo!()
}

#[test]
fn sample() {
    assert!(can_reuse(&[], false));
    assert!(!can_reuse(&[true], true));
}

#[test]
fn edge() {
    assert!(!can_reuse(&[true, false], false));
    assert!(can_reuse(&[true, true], false));
}
