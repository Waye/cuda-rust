use pair_layout::{bytes_per_row, pack_rows, storage_bytes, unpack_rows, LayoutError::*};

#[test]
fn all_pairs_have_the_expected_order() {
    for byte in 0..=255u8 {
        let codes = [byte % 16, byte / 16];
        assert_eq!(pack_rows(&codes, 1, 2).unwrap(), [byte]);
        assert_eq!(unpack_rows(&[byte], 1, 2).unwrap(), codes);
    }
}
#[test]
fn cross_row_padding_must_be_zero() {
    assert_eq!(
        unpack_rows(&[1, 0xf2], 2, 1),
        Err(NonZeroPadding { row: 1 })
    );
    assert_eq!(pack_rows(&[1, 2], 2, 1).unwrap(), [1, 2]);
}
#[test]
fn invalid_inputs() {
    assert_eq!(pack_rows(&[2, 16], 1, 2), Err(InvalidCode { index: 1 }));
    assert_eq!(pack_rows(&[1], 1, 2), Err(WrongLength));
    assert_eq!(unpack_rows(&[3], 3, 1), Err(WrongLength));
    assert_eq!(pack_rows(&[], 2, usize::MAX), Err(SizeOverflow));
    assert_eq!(unpack_rows(&[], 2, usize::MAX), Err(SizeOverflow));
}
#[test]
fn extremes() {
    assert_eq!(bytes_per_row(usize::MAX), usize::MAX / 2 + 1);
    assert_eq!(storage_bytes(usize::MAX, 3), None);
    assert!(pack_rows(&[], usize::MAX, 0).unwrap().is_empty());
}
#[test]
fn roundtrip_many_shapes() {
    for rows in 0..=8 {
        for cols in 0..=65 {
            let codes = (0..rows * cols).map(|i| (i % 16) as u8).collect::<Vec<_>>();
            let bytes = pack_rows(&codes, rows, cols).unwrap();
            assert_eq!(bytes.len(), rows * ((cols + 1) / 2));
            assert_eq!(unpack_rows(&bytes, rows, cols).unwrap(), codes);
        }
    }
}
