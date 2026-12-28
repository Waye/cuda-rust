use super::*;

#[test]
fn updates_original_storage() {
    let mut data = vec![1.0, -2.0, 0.5];
    scale_in_place(&mut data, 2.0);
    assert_eq!(data, vec![2.0, -4.0, 1.0]);
}

#[test]
fn only_the_borrowed_range_changes() {
    let mut data = [100.0, 2.0, 4.0, 200.0];
    scale_in_place(&mut data[1..3], -0.5);
    assert_eq!(data, [100.0, -1.0, -2.0, 200.0]);
}

#[test]
fn zero_and_empty() {
    let mut data = [1.0, -4.0];
    scale_in_place(&mut data, 0.0);
    assert_eq!(data, [0.0, 0.0]);
    scale_in_place(&mut [], 8.0);
}
