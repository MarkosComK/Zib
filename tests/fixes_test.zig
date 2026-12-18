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

// Regression tests for bugs fixed while adding minishell support.
test "Bug Fix Regression Tests" {
    std.debug.print("\n{s}{s:^60}{s}\n\n", .{ Color.BLUE, "===== Bug Fix Regression Tests =====", Color.RESET });

    // char.isSpace pointed at isAscii.zig and failed to compile when used.
    try testing.expect(zib.char.isSpace(' '));
    try testing.expect(zib.char.isSpace('\t'));
    try testing.expect(!zib.char.isSpace('a'));

    // findR underflowed on a miss and on an empty string.
    try testing.expectEqual(@as(?usize, null), zib.str.findR("Hello", 'z'));
    try testing.expectEqual(@as(?usize, null), zib.str.findR("", 'z'));
    try testing.expectEqual(@as(?usize, 3), zib.str.findR("Hello", 'l'));
    try testing.expectEqual(@as(?usize, 0), zib.str.findR("Hello", 'H'));

    // contains refused a needle as long as the haystack.
    try testing.expectEqual(@as(?usize, 0), zib.str.contains("abc", "abc"));
    try testing.expectEqual(@as(?usize, null), zib.str.contains("ab", "abc"));

    // split dropped the last word when the string did not end with the delimiter.
    const words = try zib.str.split(testing.allocator, "/usr/bin:/bin::/sbin", ':');
    defer {
        for (words) |w| testing.allocator.free(w);
        testing.allocator.free(words);
    }
    try testing.expectEqual(@as(usize, 3), words.len);
    try testing.expectEqualStrings("/usr/bin", words[0]);
    try testing.expectEqualStrings("/bin", words[1]);
    try testing.expectEqualStrings("/sbin", words[2]);

    // atoi read past the end of all-space or sign-only strings.
    try testing.expectEqual(@as(i32, 0), zib.cast.atoi(""));
    try testing.expectEqual(@as(i32, 0), zib.cast.atoi("   "));
    try testing.expectEqual(@as(i32, 0), zib.cast.atoi("-"));
    try testing.expectEqual(@as(i32, -563), zib.cast.atoi("   --+563a2"));
}
