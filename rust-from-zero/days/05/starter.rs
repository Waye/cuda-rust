/// 把两个已经编码好的 4 位数放进一个字节。
/// 这里选择拒绝过大的输入，避免悄悄丢掉高位。
fn pack(low: u8, high: u8) -> Result<u8, &'static str> {
    if low > 15 || high > 15 {
        return Err("每个输入都必须在 0 到 15 之间");
    }
    // TODO: 高半字节还没放进结果。
    Ok(low)
}

fn unpack(byte: u8) -> (u8, u8) {
    (byte & 0x0F, byte >> 4)
}

fn main() {
    let result = pack(3, 12);
    println!("打包 3 和 12 = {result:?}");
    if let Ok(byte) = result {
        println!("十六进制 0x{byte:02X}，二进制 {byte:08b}");
        println!("解包得到 {:?}", unpack(byte));
    }
    println!("输入超出范围时 {:?}", pack(16, 1));
}

#[cfg(test)]
mod tests;
