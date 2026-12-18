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

test "List Function Tests" {
    std.debug.print("\n{s}{s:^60}{s}\n\n", .{ Color.BLUE, "===== List Function Tests =====", Color.RESET });

    var list = zib.list.List(i32).new(testing.allocator);
    defer list.deinit();

    try testing.expectEqual(@as(usize, 0), list.size());
    try testing.expectEqual(@as(?i32, null), list.last());

    // Enough elements to grow the buffer a few times.
    var i: i32 = 0;
    while (i < 100) : (i += 1) try list.add(i);
    try testing.expectEqual(@as(usize, 100), list.size());
    try testing.expectEqual(@as(i32, 42), list.get(42));
    try testing.expectEqual(@as(?i32, 99), list.last());

    try testing.expectEqual(@as(i32, 0), list.remove(0));
    try testing.expectEqual(@as(i32, 1), list.get(0));
    try testing.expectEqual(@as(usize, 99), list.size());

    try list.insert(0, -1);
    try testing.expectEqual(@as(i32, -1), list.get(0));
    try testing.expectEqual(@as(i32, 1), list.get(1));

    try testing.expectEqual(@as(?i32, 99), list.pop());
    try list.addSlice(&.{ 7, 8, 9 });
    try testing.expectEqual(@as(?i32, 9), list.last());

    list.clear();
    try testing.expectEqual(@as(usize, 0), list.size());

    try list.add(5);
    try list.add(6);
    const owned = try list.toOwnedSlice();
    defer testing.allocator.free(owned);
    try testing.expectEqualSlices(i32, &.{ 5, 6 }, owned);
    try testing.expectEqual(@as(usize, 0), list.size());

    // Works with any element type.
    var words = zib.list.List([]const u8).new(testing.allocator);
    defer words.deinit();
    try words.add("echo");
    try words.add("hi");
    try testing.expectEqualStrings("hi", words.get(1));
}
