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

/// Remove every leading and trailing byte that appears in `set`
/// (libft's ft_strtrim). Returns a slice of `str`; nothing is allocated.
pub fn trim(str: []const u8, set: []const u8) []const u8 {
    var start: usize = 0;
    var end: usize = str.len;

    while (start < end and inSet(str[start], set)) start += 1;
    while (end > start and inSet(str[end - 1], set)) end -= 1;
    return str[start..end];
}

fn inSet(c: u8, set: []const u8) bool {
    for (set) |s| {
        if (c == s) return true;
    }
    return false;
}
