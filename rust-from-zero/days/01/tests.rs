use super::*;

#[test]
fn fruit_count() {
    assert_eq!(add(3, 2), 5);
}

#[test]
fn zero_changes_nothing() {
    assert_eq!(add(7, 0), 7);
}

#[test]
fn negative_numbers() {
    assert_eq!(add(-3, 2), -1);
    assert_eq!(add(3, -2), 1);
}
