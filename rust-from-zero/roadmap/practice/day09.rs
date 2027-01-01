/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 09 · 从三个切片追到六个参数槽 · #1977
// 把三个模拟地址、元素数元组平铺为 6 个槽，顺序为地址、长度。数字只作标记，不解引用。
// 交 Rust → 主机打包 → PTX 对照表。标明此布局适用的签名和目标。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn pack(args: [(u64, u64); 3]) -> [u64; 6] {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(pack([(10, 2), (20, 4), (30, 8)]), [10, 2, 20, 4, 30, 8]);
}

#[test]
fn edge() {
    assert_eq!(pack([(1, 1024), (2, 0), (3, 4)])[1], 1024);
}
