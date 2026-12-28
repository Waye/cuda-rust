//! Store two unsigned four-bit codes per byte, independently for each row.
//! This crate deals with storage only. It does not quantize floating-point data.
#![forbid(unsafe_code)]

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum LayoutError {
    SizeOverflow,
    WrongLength,
    InvalidCode { index: usize },
    NonZeroPadding { row: usize },
}

/// Bytes of one row. When cols is odd the final upper nibble is padding.
pub fn bytes_per_row(cols: usize) -> usize {
    cols.div_ceil(2)
}

pub fn storage_bytes(rows: usize, cols: usize) -> Option<usize> {
    rows.checked_mul(bytes_per_row(cols))
}

/// Pack each row independently. The first element uses the low bits.
///
/// ```
/// use pair_layout::{pack_rows, unpack_rows};
/// let data = [3,12,5, 1,2,7];
/// let packed = pack_rows(&data, 2, 3).unwrap();
/// assert_eq!(packed, [0xc3, 0x05, 0x21, 0x07]);
/// assert_eq!(unpack_rows(&packed, 2, 3).unwrap(), data);
/// ```
pub fn pack_rows(data: &[u8], rows: usize, cols: usize) -> Result<Vec<u8>, LayoutError> {
    let n = rows.checked_mul(cols).ok_or(LayoutError::SizeOverflow)?;
    if n != data.len() {
        return Err(LayoutError::WrongLength);
    }
    if let Some(index) = data.iter().position(|&x| x > 15) {
        return Err(LayoutError::InvalidCode { index });
    }
    if n == 0 {
        return Ok(Vec::new());
    }
    let mut out = Vec::with_capacity(storage_bytes(rows, cols).ok_or(LayoutError::SizeOverflow)?);
    for row in data.chunks_exact(cols) {
        for pair in row.chunks(2) {
            let high = pair.get(1).copied().unwrap_or(0);
            out.push(pair[0] | (high << 4));
        }
    }
    Ok(out)
}

/// Decode only the logical columns. Reject an invalid length or nonzero row padding.
pub fn unpack_rows(data: &[u8], rows: usize, cols: usize) -> Result<Vec<u8>, LayoutError> {
    let n = rows.checked_mul(cols).ok_or(LayoutError::SizeOverflow)?;
    if storage_bytes(rows, cols) != Some(data.len()) {
        return Err(LayoutError::WrongLength);
    }
    if n == 0 {
        return Ok(Vec::new());
    }
    let mut out = Vec::with_capacity(n);
    for (r, row) in data.chunks_exact(bytes_per_row(cols)).enumerate() {
        if cols % 2 != 0 && row[row.len() - 1] >> 4 != 0 {
            return Err(LayoutError::NonZeroPadding { row: r });
        }
        for i in 0..cols {
            out.push((row[i / 2] >> (4 * (i % 2))) & 15);
        }
    }
    Ok(out)
}
