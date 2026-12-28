// 第 1 天 · 参考解
fn add(left: i32, right: i32) -> i32 {
    left + right
}

fn main() {
    println!("Hello, Rust!");
    let apples: i32 = 3;
    let pears: i32 = 2;
    let mut count = add(apples, pears);
    println!("第一次数量 = {count}");
    count += 1;
    println!("再加一个 = {count}");
}

#[cfg(test)]
mod tests;
