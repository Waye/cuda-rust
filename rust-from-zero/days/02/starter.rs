// 第 2 天 · 每次取一对数，向输出追加一个结果。只改 TODO 行。
fn add_pairs(a: &[f32], b: &[f32]) -> Vec<f32> {
    assert_eq!(a.len(), b.len(), "两组输入必须等长");
    let mut out = Vec::new();
    for (x, y) in a.iter().zip(b.iter()) {
        out.push(*x * *y); // TODO: 当前是乘法，改成逐元素相加。
    }
    out
}

fn main() {
    let a: [f32; 3] = [1.0, 2.0, 3.0];
    let b: [f32; 3] = [10.0, 20.0, 30.0];
    let result = add_pairs(&a, &b);
    println!("结果 = {result:?}");
}

#[cfg(test)]
mod tests;
