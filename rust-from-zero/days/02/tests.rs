use super::*;

#[test]
fn three_pairs_in_order() {
    let result = add_pairs(&[1.0, 2.0, 3.0], &[10.0, 20.0, 30.0]);
    assert_eq!(result, vec![11.0, 22.0, 33.0]);
}

#[test]
fn empty_inputs() {
    assert!(add_pairs(&[], &[]).is_empty());
}

#[test]
fn fractions_and_signs() {
    assert_eq!(add_pairs(&[0.5, -1.0], &[-1.5, 1.0]), vec![-1.0, 0.0]);
}

#[test]
#[should_panic(expected = "两组输入必须等长")]
fn rejects_length_mismatch() {
    let _ = add_pairs(&[1.0], &[2.0, 3.0]);
}
