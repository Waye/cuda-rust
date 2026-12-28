use super::*;

#[test]
fn orientation_matters() {
    assert_eq!(pair_bytes(0xc3), (3, 12));
    assert_eq!(pair_bytes(0x10), (0, 1));
}

#[test]
fn exhaustive() {
    assert_eq!(first_mismatch(), None);
    for b in 0..=u8::MAX {
        let (low, high) = pair_bytes(b);
        assert_eq!(low, b % 16);
        assert_eq!(high, b / 16);
        assert_eq!(16 * high + low, b);
    }
}

#[test]
fn edges() {
    assert_eq!(pair_bytes(0), (0, 0));
    assert_eq!(pair_bytes(255), (15, 15));
}
