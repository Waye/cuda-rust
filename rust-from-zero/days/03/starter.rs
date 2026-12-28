// 第 3 天 · 原地修改数据，不创建新向量。只改 TODO 行。
fn scale_in_place(data: &mut [f32], factor: f32) {
    for value in data.iter_mut() {
        *value += factor; // TODO: 每个元素乘以 factor。
    }
}

fn main() {
    let mut data = vec![1.0_f32, -2.0, 0.5];
    println!("修改前 = {data:?}");
    scale_in_place(&mut data, 2.0);
    println!("修改后 = {data:?}");
}

#[cfg(test)]
mod tests;
