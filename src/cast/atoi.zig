//==============================================================================
// |‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾|
// |                                                                           |
// | ███████╗██╗██████╗  ────────── ZIB LIBRARY ────────                       |
// | ╚══███╔╝██║██╔══██╗                                                       |
// |   ███╔╝ ██║██████╔╝  Created: 2025-01-19 16:31:14                         |
// |  ███╔╝  ██║██╔══██╗  Last Updated: 2025-01-19 16:31:14                    |
// | ███████╗██║██████╔╝                                                       |
// | ╚══════╝╚═╝╚═════╝                                                        |
// |___________________________________________________________________________|
//==============================================================================

const isSpace = @import("../char/isSpace.zig").isSpace;
const isDigit = @import("../char/isDigit.zig").isDigit;

/// libft-style atoi: skips leading spaces, reads signs, then digits, and
/// stops at the first non-digit. Overflow wraps like the C version instead
/// of panicking. See `cast.parseInt` for a strict version.
pub fn atoi(str: []const u8) i32 {
    var i: usize = 0;
    var neg: i32 = 1;
    var res: i32 = 0;

    while (i < str.len and isSpace(str[i])) i += 1;
    while (i < str.len and (str[i] == '-' or str[i] == '+')) : (i += 1) {
        if (str[i] == '-') neg = -1;
    }
    while (i < str.len and isDigit(str[i])) : (i += 1) {
        res = res *% 10 +% @as(i32, str[i] - '0');
    }
    return (res *% neg);
}
