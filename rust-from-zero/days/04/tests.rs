use super::*;

#[test]
fn equal_inputs() {
    assert_eq!(checked_add(&[1.0, 2.0], &[3.0, 4.0]), Ok(vec![4.0, 6.0]));
    assert_eq!(checked_add(&[], &[]), Ok(vec![]));
}

#[test]
fn left_is_shorter() {
    assert_eq!(
        checked_add(&[1.0], &[3.0, 4.0]),
        Err(AddError::LengthMismatch(Lengths { left: 1, right: 2 }))
    );
}

#[test]
fn right_is_shorter() {
    assert_eq!(
        checked_add(&[1.0, 2.0], &[]),
        Err(AddError::LengthMismatch(Lengths { left: 2, right: 0 }))
    );
}
