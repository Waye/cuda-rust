use super::*;

#[test]
fn writes_only_its_slice() {
    let mut out = [-1.0; 4];
    let a = [1., 2., 3., 4.];
    let b = [10., 20., 30., 40.];
    fill_tile(&a, &b, 1, &mut out[1..3]);
    assert_eq!(out, [-1., 22., 33., -1.]);
}

#[test]
fn handles_a_short_final_tile() {
    assert_eq!(
        add_tiled(&[1., 2., 3.], &[10., 20., 30.], 2),
        Ok(vec![11., 22., 33.])
    );
}

#[test]
fn matches_direct_sum_for_many_sizes() {
    for len in 0..=23 {
        let mut a = Vec::new();
        let mut b = Vec::new();
        let mut expected = Vec::new();
        for i in 0..len {
            a.push(i as f32);
            b.push((2 * i + 1) as f32);
            expected.push((3 * i + 1) as f32);
        }
        for width in 1..=12 {
            assert_eq!(add_tiled(&a, &b, width).unwrap(), expected);
        }
    }
}

#[test]
fn invalid_inputs_are_rejected_before_chunking() {
    assert!(add_tiled(&[1.], &[], 2).is_err());
    assert!(add_tiled(&[], &[], 0).is_err());
}
