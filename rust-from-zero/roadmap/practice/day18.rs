/*
 * SPDX-FileCopyrightText: Copyright (c) 2027 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// Day 18 · 异步复制与 CTA 地址语义 · #1337
// 模拟 16 字节目标槽，只允许拷贝源中有效的前缀，其余填零。长度超过源或槽容量返回 None。
// 交前缀测试和一张地址证据表。无法证实 CTA 本地性时不改写指令。禁止直接编辑 generated 文件。
// 只改函数体并加一个自己的边界测试。输入数值按讲义范围提供。

#[allow(unused_variables)]
pub fn copy16(src: &[u8], n: usize) -> Option<[u8; 16]> {
    todo!()
}

#[test]
fn sample() {
    assert_eq!(copy16(&[], 0), Some([0; 16]));
    let v = copy16(&[9; 16], 15).unwrap();
    assert_eq!((v[14], v[15]), (9, 0));
}

#[test]
fn edge() {
    assert_eq!(copy16(&[3; 16], 16), Some([3; 16]));
    assert!(copy16(&[0; 17], 17).is_none());
    assert!(copy16(&[], 1).is_none());
}
