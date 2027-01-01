/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 05 · 取消等待之后谁持有内存 · #1786
// 写 lease，返回未提交、等待设备、可回收三种状态。前两个布尔量分别表示已提交和已完成。
// 提交日志与所有权图。解释取消等待与设备完成之间的间隔。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn lease(submitted: bool, done: bool) -> &'static str {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(lease(false, false), "new");
}

#[test]
fn edge() {
    assert_eq!(lease(true, false), "wait");
    assert_eq!(lease(true, true), "free");
}
