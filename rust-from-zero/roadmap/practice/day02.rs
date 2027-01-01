/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 02 · 先校验再写入 · #1538
// 写 fill_ids，只在流数大于零时按轮转顺序写入调用者给出的窗口，失败返回 Err，窗口外保持不变。
// 保存失败前后缓冲区。说明借用、可变借用、Result 三者各自保证什么。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn fill_ids(dst: &mut [usize], streams: usize) -> Result<(), &'static str> {
    todo!()
}

#[test]
fn sample() {
    let mut a = [9; 5];
    fill_ids(&mut a[1..4], 2).unwrap();
    assert_eq!(a, [9, 0, 1, 0, 9]);
}

#[test]
fn edge() {
    let mut a = [7; 2];
    assert!(fill_ids(&mut a, 0).is_err());
    assert_eq!(a, [7, 7]);
}
