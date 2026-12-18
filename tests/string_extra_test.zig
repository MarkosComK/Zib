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

test "String Extra Function Tests" {
    std.debug.print("\n{s}{s:^60}{s}\n\n", .{ Color.BLUE, "===== String Extra Function Tests =====", Color.RESET });

    // equal counts every byte, 0xAA included ("ª" is C2 AA in UTF-8).
    try testing.expect(zib.str.equal("abc", "abc"));
    try testing.expect(!zib.str.equal("abc", "abd"));
    try testing.expect(!zib.str.equal("ab", "abc"));
    try testing.expect(!zib.str.equal("\xc2\xaa", "\xc2"));

    try testing.expectEqual(std.math.Order.lt, zib.str.order("abc", "abd"));
    try testing.expectEqual(std.math.Order.lt, zib.str.order("ab", "abc"));
    try testing.expectEqual(std.math.Order.gt, zib.str.order("b", "abc"));
    try testing.expectEqual(std.math.Order.eq, zib.str.order("", ""));

    try testing.expect(zib.str.startsWith("PATH=/bin", "PATH="));
    try testing.expect(!zib.str.startsWith("PA", "PATH"));
    try testing.expect(zib.str.endsWith("file.zig", ".zig"));
    try testing.expect(!zib.str.endsWith("zig", ".zig"));

    try testing.expectEqualStrings("ls -l", zib.str.trim("  \tls -l \t ", " \t"));
    try testing.expectEqualStrings("", zib.str.trim("    ", " "));
    try testing.expectEqualStrings("x", zib.str.trim("x", " "));

    const joined = try zib.str.join(testing.allocator, &.{ "usr", "local", "bin" }, "/");
    defer testing.allocator.free(joined);
    try testing.expectEqualStrings("usr/local/bin", joined);
    const empty = try zib.str.join(testing.allocator, &.{}, "/");
    defer testing.allocator.free(empty);
    try testing.expectEqualStrings("", empty);

    const z = try zib.str.duplicateZ(testing.allocator, "echo");
    defer testing.allocator.free(z);
    try testing.expectEqualStrings("echo", z);
    try testing.expectEqual(@as(u8, 0), z[z.len]);
}
