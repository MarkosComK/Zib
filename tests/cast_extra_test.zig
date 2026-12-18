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

test "Cast Extra Function Tests" {
    std.debug.print("\n{s}{s:^60}{s}\n\n", .{ Color.BLUE, "===== Cast Extra Function Tests =====", Color.RESET });

    var buf: [40]u8 = undefined;
    try testing.expectEqualStrings("0", try zib.cast.itoa(&buf, 0));
    try testing.expectEqualStrings("42", try zib.cast.itoa(&buf, @as(u8, 42)));
    try testing.expectEqualStrings("-130", try zib.cast.itoa(&buf, @as(i32, -130)));
    try testing.expectEqualStrings("-128", try zib.cast.itoa(&buf, @as(i8, -128)));
    try testing.expectEqualStrings("-9223372036854775808", try zib.cast.itoa(&buf, @as(i64, std.math.minInt(i64))));
    var small: [2]u8 = undefined;
    try testing.expectError(error.BufferTooSmall, zib.cast.itoa(&small, @as(i32, 123)));

    const s = try zib.cast.itoaAlloc(testing.allocator, @as(i32, 255));
    defer testing.allocator.free(s);
    try testing.expectEqualStrings("255", s);

    try testing.expectEqual(@as(i64, 42), try zib.cast.parseInt(i64, "42"));
    try testing.expectEqual(@as(i64, -42), try zib.cast.parseInt(i64, "  -42 "));
    try testing.expectEqual(@as(i64, 7), try zib.cast.parseInt(i64, "+7"));
    try testing.expectEqual(@as(i64, std.math.maxInt(i64)), try zib.cast.parseInt(i64, "9223372036854775807"));
    try testing.expectEqual(@as(i64, std.math.minInt(i64)), try zib.cast.parseInt(i64, "-9223372036854775808"));
    try testing.expectError(error.Overflow, zib.cast.parseInt(i64, "9223372036854775808"));
    try testing.expectError(error.Overflow, zib.cast.parseInt(i64, "-9223372036854775809"));
    try testing.expectError(error.InvalidCharacter, zib.cast.parseInt(i64, ""));
    try testing.expectError(error.InvalidCharacter, zib.cast.parseInt(i64, "-"));
    try testing.expectError(error.InvalidCharacter, zib.cast.parseInt(i64, "12a"));
    try testing.expectError(error.InvalidCharacter, zib.cast.parseInt(i64, "--1"));
    try testing.expectError(error.Overflow, zib.cast.parseInt(u8, "256"));
}
