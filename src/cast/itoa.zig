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

const Allocator = @import("std").mem.Allocator;
const Error = @import("cast.zig").Error;

/// Write the decimal form of any integer into `buf` and return the used part.
/// An i64 needs at most 20 bytes, a u64 20, an i128 40.
pub fn itoa(buf: []u8, value: anytype) Error![]u8 {
    const T = @TypeOf(value);
    const info = @typeInfo(T);
    if (info != .int and info != .comptime_int) @compileError("itoa expects an integer, got " ++ @typeName(T));

    // Work in a wide unsigned type so minInt (e.g. -128 for i8) has a magnitude.
    const negative = value < 0;
    var n: u128 = if (negative) @intCast(-@as(i129, value)) else @intCast(value);

    var tmp: [40]u8 = undefined;
    var i: usize = tmp.len;
    while (true) {
        i -= 1;
        tmp[i] = @as(u8, @intCast(n % 10)) + '0';
        n /= 10;
        if (n == 0) break;
    }
    if (negative) {
        i -= 1;
        tmp[i] = '-';
    }
    const digits = tmp[i..];
    if (buf.len < digits.len) return error.BufferTooSmall;
    @memcpy(buf[0..digits.len], digits);
    return buf[0..digits.len];
}

/// Same as `itoa`, but returns newly allocated memory. Caller owns it.
pub fn itoaAlloc(allocator: Allocator, value: anytype) (Error || Allocator.Error)![]u8 {
    var buf: [40]u8 = undefined;
    const digits = try itoa(&buf, value);
    const res = try allocator.alloc(u8, digits.len);
    @memcpy(res, digits);
    return res;
}
