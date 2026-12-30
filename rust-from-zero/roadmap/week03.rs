/*
 * SPDX-FileCopyrightText: Copyright (c) 2026 NVIDIA CORPORATION & AFFILIATES. All rights reserved.
 * SPDX-License-Identifier: Apache-2.0
 */

// 第 3 周自测。只改 add_into 的函数体，保留参数和已有测试。
// 三份切片等长时，写入逐项和并返回 Ok(())，空切片也应成功。
// 任意长度不符时，返回 Err("长度不同")，out 须保持原样。
// 给定的起点故意拒绝全部请求。先猜哪几个测试会通过。

fn add_into(a: &[f32], b: &[f32], out: &mut [f32]) -> Result<(), &'static str> {
    let _ = (a, b, out);
    Err("长度不同")
}

#[cfg(test)]
mod tests {
    use super::add_into;

    #[test]
    fn add_and_overwrite() {
        let a = [1.0, -4.0, 0.5];
        let b = [10.0, 3.0, 1.5];
        let mut out = [98.0; 3];
        assert_eq!(add_into(&a, &b, &mut out), Ok(()));
        assert_eq!(out, [11.0, -1.0, 2.0]);
    }

    #[test]
    fn empty_input_is_valid() {
        assert_eq!(add_into(&[], &[], &mut []), Ok(()));
    }

    #[test]
    fn fill_only_the_borrowed_window() {
        let mut buf = [91.0; 4];
        assert_eq!(add_into(&[2.0, 4.0], &[1.0, 2.0], &mut buf[1..3]), Ok(()));
        assert_eq!(buf, [91.0, 3.0, 6.0, 91.0]);
    }

    fn rejects_without_writes(a: &[f32], b: &[f32], out: &mut [f32]) {
        let before = out.to_vec();
        assert_eq!(add_into(a, b, out), Err("长度不同"));
        assert_eq!(out, before.as_slice());
    }

    #[test]
    fn shorter_left() {
        rejects_without_writes(&[1.0], &[3.0, 4.0], &mut [91.0, 92.0]);
    }

    #[test]
    fn shorter_right() {
        rejects_without_writes(&[1.0, 2.0], &[3.0], &mut [91.0, 92.0]);
    }

    #[test]
    fn wrong_destination_length() {
        let a = [1.0, 2.0];
        let b = [3.0, 4.0];
        rejects_without_writes(&a, &b, &mut [91.0]);
        rejects_without_writes(&a, &b, &mut [91.0, 92.0, 93.0]);
    }
}
