/// 练习只枚举很小的一维网格，block 和 thread 均从 0 开始。
fn target(block: usize, thread: usize, width: usize, len: usize) -> Option<usize> {
    let i = block * width + thread;
    if i < len {
        Some(i)
    } else {
        None
    }
}

fn simulate_add(a: &[f32], b: &[f32], width: usize) -> Result<Vec<f32>, &'static str> {
    if width == 0 || a.len() != b.len() {
        return Err("块宽必须大于 0，且输入长度相同");
    }

    let mut out = vec![0.0; a.len()];
    let blocks = a.len().div_ceil(width);
    for block in 0..blocks {
        for thread in 0..width {
            if let Some(i) = target(block, thread, width, a.len()) {
                out[i] = a[i] + b[i];
            }
        }
    }
    Ok(out)
}

fn main() {
    let a = [1.0, 2.0, 3.0, 4.0, 5.0];
    let b = [10.0, 20.0, 30.0, 40.0, 50.0];
    let width = 4;
    for thread in 0..width {
        println!(
            "块 1，线程 {thread} -> {:?}",
            target(1, thread, width, a.len())
        );
    }
    println!("逐元素之和 {:?}", simulate_add(&a, &b, width));
}

#[cfg(test)]
mod tests;
