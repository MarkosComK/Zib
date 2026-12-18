//==============================================================================
// |‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾|
// |                                                                           |
// | ███████╗██╗██████╗  ────────── ZIB LIBRARY ────────                       |
// | ╚══███╔╝██║██╔══██╗                                                       |
// |   ███╔╝ ██║██████╔╝  Created: 2026-12-18 08:46:51                         |
// |  ███╔╝  ██║██╔══██╗  Last Updated: 2026-12-18 08:46:51                    |
// | ███████╗██║██████╔╝                                                       |
// | ╚══════╝╚═╝╚═════╝                                                        |
// |___________________________________________________________________________|
//==============================================================================

const std = @import("std");
const zib = @import("zib");
const Color = @import("main_test.zig").Color;
const testing = std.testing;

test "Memory Function Tests" {
    std.debug.print("\n{s}{s:^60}{s}\n\n", .{ Color.BLUE, "===== Memory Function Tests =====", Color.RESET });

    var buf: [8]u8 = undefined;
    _ = zib.mem.set(&buf, 'x');
    try testing.expectEqualStrings("xxxxxxxx", &buf);

    const copied = try zib.mem.copy(&buf, "abc");
    try testing.expectEqualStrings("abc", copied);
    try testing.expectError(error.BufferTooSmall, zib.mem.copy(buf[0..2], "abc"));

    // Overlapping moves in both directions.
    var data = "123456789".*;
    _ = try zib.mem.move(data[2..], data[0..5]);
    try testing.expectEqualStrings("121234589", &data);
    var data2 = "123456789".*;
    _ = try zib.mem.move(data2[0..], data2[2..7]);
    try testing.expectEqualStrings("345676789", &data2);

    try testing.expectEqual(std.math.Order.eq, zib.mem.compare("abcX", "abcY", 3));
    try testing.expectEqual(std.math.Order.lt, zib.mem.compare("abcX", "abcY", 4));
    try testing.expectEqual(std.math.Order.gt, zib.mem.compare("b", "a", 1));

    try testing.expectEqual(@as(?usize, 2), zib.mem.find("ab\xaacd", 0xaa));
    try testing.expectEqual(@as(?usize, null), zib.mem.find("abc", 'z'));
}
