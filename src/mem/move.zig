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

const Error = @import("mem.zig").Error;

/// Copy `src` to the start of `dest` even when they overlap (ft_memmove).
/// Returns the written part of `dest`.
pub fn move(dest: []u8, src: []const u8) Error![]u8 {
    if (dest.len < src.len) return error.BufferTooSmall;
    if (src.len == 0) return dest[0..0];

    const d = @intFromPtr(dest.ptr);
    const s = @intFromPtr(src.ptr);
    if (d < s) {
        // dest is before src: copy forwards so we read each byte before
        // overwriting it.
        var i: usize = 0;
        while (i < src.len) : (i += 1) dest[i] = src[i];
    } else if (d > s) {
        // dest is after src: copy backwards for the same reason.
        var i: usize = src.len;
        while (i > 0) {
            i -= 1;
            dest[i] = src[i];
        }
    }
    return dest[0..src.len];
}
