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

const isSpace = @import("../char/isSpace.zig").isSpace;
const isDigit = @import("../char/isDigit.zig").isDigit;
const Error = @import("cast.zig").Error;

/// Strict string to integer: optional surrounding spaces, one optional
/// sign, then only digits. Unlike `atoi` it reports problems instead of
/// guessing: error.InvalidCharacter for "12a", "", "--1" or "+";
/// error.Overflow when the value does not fit in T.
pub fn parseInt(comptime T: type, str: []const u8) Error!T {
    var i: usize = 0;
    var end: usize = str.len;
    while (i < end and isSpace(str[i])) i += 1;
    while (end > i and isSpace(str[end - 1])) end -= 1;

    var negative = false;
    if (i < end and (str[i] == '-' or str[i] == '+')) {
        negative = str[i] == '-';
        i += 1;
    }
    if (i == end) return error.InvalidCharacter;

    var res: T = 0;
    while (i < end) : (i += 1) {
        if (!isDigit(str[i])) return error.InvalidCharacter;
        const digit: T = @intCast(str[i] - '0');
        // Build negative numbers downwards so minInt(T) still fits.
        res = try mul(T, res, 10);
        res = if (negative) try sub(T, res, digit) else try add(T, res, digit);
    }
    return res;
}

fn mul(comptime T: type, a: T, b: T) Error!T {
    const r = @mulWithOverflow(a, b);
    if (r[1] != 0) return error.Overflow;
    return r[0];
}

fn add(comptime T: type, a: T, b: T) Error!T {
    const r = @addWithOverflow(a, b);
    if (r[1] != 0) return error.Overflow;
    return r[0];
}

fn sub(comptime T: type, a: T, b: T) Error!T {
    const r = @subWithOverflow(a, b);
    if (r[1] != 0) return error.Overflow;
    return r[0];
}
