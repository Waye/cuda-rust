// 只看 1 个字节。比较两种从位模式取出低四位和高四位的办法。
fn pair_bytes(byte: u8) -> (u8, u8) {
    (byte & 0x0f, byte >> 4)
}

fn first_mismatch() -> Option<u8> {
    for byte in 0..=u8::MAX {
        let (low, high) = pair_bytes(byte);
        if low != byte % 16 || high != byte / 16 {
            return Some(byte);
        }
    }
    None
}

fn main() {
    println!("0xC3 → {:?}", pair_bytes(0xc3));
    println!("第一个反例 → {:?}", first_mismatch());
}

#[cfg(test)]
mod tests;
