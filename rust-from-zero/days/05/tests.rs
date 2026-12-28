use super::*;

#[test]
fn first_value_is_the_low_nibble() {
    assert_eq!(pack(3, 12), Ok(0xC3));
    assert_eq!(pack(12, 3), Ok(0x3C));
}

#[test]
fn accepts_boundary_values() {
    assert_eq!(pack(0, 0), Ok(0));
    assert_eq!(pack(15, 15), Ok(255));
}

#[test]
fn rejects_values_that_do_not_fit() {
    assert!(pack(16, 1).is_err());
    assert!(pack(1, 255).is_err());
}

#[test]
fn round_trip_every_byte() {
    for byte in 0..=u8::MAX {
        let (low, high) = unpack(byte);
        assert_eq!(pack(low, high), Ok(byte), "原始字节 {byte}");
    }
}
