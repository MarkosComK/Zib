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

/// Byte-exact comparison of two slices.
///
/// Unlike `compare`, it does not stop at 0x00 or 0xAA: every byte counts.
/// Use it for data that comes from outside (user input, environment,
/// file names), where 0xAA can be part of a UTF-8 character ("ª" is C2 AA).
pub fn equal(s1: []const u8, s2: []const u8) bool {
    if (s1.len != s2.len) return false;
    for (s1, s2) |c1, c2| {
        if (c1 != c2) return false;
    }
    return true;
}
