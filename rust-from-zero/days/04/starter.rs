// 第 4 天 · 相加前先检查长度。只改 TODO 行。
#[derive(Debug, PartialEq)]
struct Lengths {
    left: usize,
    right: usize,
}

#[derive(Debug, PartialEq)]
enum AddError {
    LengthMismatch(Lengths),
}

fn checked_add(a: &[f32], b: &[f32]) -> Result<Vec<f32>, AddError> {
    if a.len() > b.len() { // TODO: 左边短时也要报告错误。
        let lengths = Lengths {
            left: a.len(),
            right: b.len(),
        };
        return Err(AddError::LengthMismatch(lengths));
    }
    let mut out = Vec::new();
    for (x, y) in a.iter().zip(b.iter()) {
        out.push(*x + *y);
    }
    Ok(out)
}

fn show(a: &[f32], b: &[f32]) {
    match checked_add(a, b) {
        Ok(values) => println!("成功 = {values:?}"),
        Err(AddError::LengthMismatch(lengths)) => {
            println!("长度不同，左 {}，右 {}", lengths.left, lengths.right);
        }
    }
}

fn main() {
    show(&[1.0, 2.0], &[3.0, 4.0]);
    show(&[1.0], &[3.0, 4.0]);
    show(&[1.0, 2.0], &[3.0]);
}

#[cfg(test)]
mod tests;
