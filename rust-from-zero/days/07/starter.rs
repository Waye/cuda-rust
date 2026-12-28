/// 输入是完整的只读切片，tile 是当前块独占的输出片段。
fn fill_tile(a: &[f32], b: &[f32], start: usize, tile: &mut [f32]) {
    for j in 0..tile.len() {
        // TODO: 用 start 和 j 找到输入中的位置，再写入两数之和。
        let _ = (a, b, start);
        tile[j] = 0.0;
    }
}

fn add_tiled(a: &[f32], b: &[f32], width: usize) -> Result<Vec<f32>, &'static str> {
    if width == 0 || a.len() != b.len() {
        return Err("分块宽度必须大于 0，且输入长度相同");
    }

    let mut out = vec![0.0; a.len()];
    for (tile_id, tile) in out.chunks_mut(width).enumerate() {
        let start = tile_id * width;
        fill_tile(a, b, start, tile);
    }
    Ok(out)
}

fn main() {
    let a = [1.0, 2.0, 3.0, 4.0, 5.0];
    let b = [10.0, 20.0, 30.0, 40.0, 50.0];
    for width in [2, 4, 8] {
        println!("块宽 {width} -> {:?}", add_tiled(&a, &b, width));
    }
}

#[cfg(test)]
mod tests;
