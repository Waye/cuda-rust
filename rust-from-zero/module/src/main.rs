use pair_layout::{pack_rows, unpack_rows, LayoutError};

fn main() -> Result<(), LayoutError> {
    let codes = [3, 12, 5, 1, 2, 7];
    for (rows, cols) in [(1, 6), (2, 3)] {
        let bytes = pack_rows(&codes, rows, cols)?;
        let restored = unpack_rows(&bytes, rows, cols)?;
        println!("{rows} × {cols} → {bytes:02X?} → {restored:?}");
        assert_eq!(restored, codes);
    }
    Ok(())
}
