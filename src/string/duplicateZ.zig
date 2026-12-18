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

/// Copy `str` into new memory followed by a 0 byte, for C APIs
/// (execve, open, chdir...). The returned slice excludes the 0.
/// Copies every byte; it does not stop at 0xAA like `duplicate`.
pub fn duplicateZ(allocator: Allocator, str: []const u8) Allocator.Error![:0]u8 {
    const res = try allocator.allocSentinel(u8, str.len, 0);
    @memcpy(res[0..str.len], str);
    return res;
}
