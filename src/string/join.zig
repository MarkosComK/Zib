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

/// Join `parts` into one new string with `separator` between them.
/// join(a, &.{ "usr", "bin" }, "/") gives "usr/bin". Caller owns the result.
pub fn join(allocator: Allocator, parts: []const []const u8, separator: []const u8) Allocator.Error![]u8 {
    if (parts.len == 0) return allocator.alloc(u8, 0);

    var total: usize = separator.len * (parts.len - 1);
    for (parts) |part| total += part.len;

    const res = try allocator.alloc(u8, total);
    var pos: usize = 0;
    for (parts, 0..) |part, i| {
        if (i > 0) {
            @memcpy(res[pos..][0..separator.len], separator);
            pos += separator.len;
        }
        @memcpy(res[pos..][0..part.len], part);
        pos += part.len;
    }
    return res;
}
