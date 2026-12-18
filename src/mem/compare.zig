//==============================================================================
// |‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾|
// |                                                                           |
// | ███████╗██╗██████╗  ────────── ZIB LIBRARY ────────                       |
// | ╚══███╔╝██║██╔══██╗                                                       |
// |   ███╔╝ ██║██████╔╝  Created: 2026-12-18 08:46:09                         |
// |  ███╔╝  ██║██╔══██╗  Last Updated: 2026-12-18 08:46:09                    |
// | ███████╗██║██████╔╝                                                       |
// | ╚══════╝╚═╝╚═════╝                                                        |
// |___________________________________________________________________________|
//==============================================================================

const Order = @import("std").math.Order;

/// Compare the first `n` bytes of `s1` and `s2` (ft_memcmp).
/// Slices shorter than `n` compare as if they ended there.
pub fn compare(s1: []const u8, s2: []const u8, n: usize) Order {
    const a = s1[0..@min(n, s1.len)];
    const b = s2[0..@min(n, s2.len)];
    for (a[0..@min(a.len, b.len)], b[0..@min(a.len, b.len)]) |x, y| {
        if (x < y) return .lt;
        if (x > y) return .gt;
    }
    if (a.len < b.len) return .lt;
    if (a.len > b.len) return .gt;
    return .eq;
}
