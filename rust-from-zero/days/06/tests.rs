use super::*;

#[test]
fn one_thread_owns_one_index() {
    assert_eq!(target(0, 2, 4, 5), Some(2));
    assert_eq!(target(1, 0, 4, 5), Some(4));
    assert_eq!(target(1, 1, 4, 5), None);
    assert_eq!(target(2, 1, 3, 9), Some(7));
}

#[test]
fn covers_every_valid_position_once() {
    for len in 0usize..=23 {
        for width in 1..=9 {
            let mut hits = vec![0; len];
            for block in 0..len.div_ceil(width) {
                for thread in 0..width {
                    if let Some(i) = target(block, thread, width, len) {
                        hits[i] += 1;
                    }
                }
            }
            assert_eq!(hits, vec![1; len], "len={len}, width={width}");
        }
    }
}

#[test]
fn adds_partial_final_block() {
    assert_eq!(
        simulate_add(&[1., 2., 3.], &[4., 5., 6.], 2),
        Ok(vec![5., 7., 9.])
    );
    assert_eq!(simulate_add(&[], &[], 4), Ok(vec![]));
}

#[test]
fn rejects_invalid_launch_inputs() {
    assert!(simulate_add(&[1.], &[], 2).is_err());
    assert!(simulate_add(&[1.], &[2.], 0).is_err());
}
