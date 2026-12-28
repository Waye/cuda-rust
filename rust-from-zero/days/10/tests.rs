use super::*;

#[test]
fn odd_and_even() {
    assert_eq!(bytes_per_row(1), 1);
    assert_eq!(bytes_per_row(4), 2);
    assert_eq!(bytes_per_row(5), 3);
}

#[test]
fn rows_are_independent() {
    assert_eq!(storage_bytes(2, 3), Some(4));
    assert_eq!(storage_bytes(1, 6), Some(3));
}

#[test]
fn empty_rows_and_columns() {
    assert_eq!(storage_bytes(0, 7), Some(0));
    assert_eq!(storage_bytes(4, 0), Some(0));
}

#[test]
fn avoids_integer_overflow() {
    assert_eq!(bytes_per_row(usize::MAX), usize::MAX / 2 + 1);
    assert_eq!(storage_bytes(2, usize::MAX), None);
}
