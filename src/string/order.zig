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

/// Lexicographic order of two strings, byte by byte (like strcmp).
/// Returns .lt, .eq or .gt; handy as a sort comparator.
pub fn order(s1: []const u8, s2: []const u8) Order {
    const n = @min(s1.len, s2.len);
    for (s1[0..n], s2[0..n]) |c1, c2| {
        if (c1 < c2) return .lt;
        if (c1 > c2) return .gt;
    }
    if (s1.len < s2.len) return .lt;
    if (s1.len > s2.len) return .gt;
    return .eq;
}
