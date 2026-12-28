// 第 1 天 · 先读 main，再看 add。只改下一行带 TODO 的表达式。
fn add(left: i32, right: i32) -> i32 {
    left - right // TODO: 把两个输入相加。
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
