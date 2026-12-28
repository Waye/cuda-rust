// 对每一行单独打包。只在行末补位，不把下一行的开头移过来。
fn bytes_per_row(cols: usize) -> usize {
    cols / 2 // TODO: 奇数列的最后一个值也需要存储。不要让 cols + 1 溢出。
}

fn storage_bytes(rows: usize, cols: usize) -> Option<usize> {
    rows.checked_mul(bytes_per_row(cols))
}

fn main() {
    for cols in [0, 1, 2, 3, 4, 5] {
        println!("2 行 × {cols} 列 → {:?} 字节", storage_bytes(2, cols));
    }
}

#[cfg(test)]
mod tests;
