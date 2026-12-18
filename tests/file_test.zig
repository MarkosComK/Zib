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

fn pipeWith(content: []const u8) ![2]std.posix.fd_t {
    var fds: [2]std.posix.fd_t = undefined;
    if (std.c.pipe(&fds) != 0) return error.PipeFailed;
    _ = std.c.write(fds[1], content.ptr, content.len);
    _ = std.c.close(fds[1]);
    return fds;
}

test "File Function Tests" {
    std.debug.print("\n{s}{s:^60}{s}\n\n", .{ Color.BLUE, "===== File Function Tests =====", Color.RESET });

    const fds = try pipeWith("first\n\nthird\nno newline at end");
    defer _ = std.c.close(fds[0]);

    var reader = zib.file.LineReader.init(fds[0]);
    const expected = [_][]const u8{ "first", "", "third", "no newline at end" };
    for (expected) |want| {
        const line = (try reader.getLine(testing.allocator)).?;
        defer testing.allocator.free(line);
        try testing.expectEqualStrings(want, line);
    }
    try testing.expectEqual(@as(?[]u8, null), try reader.getLine(testing.allocator));

    // A line longer than the internal 4096-byte buffer.
    const long = "a" ** 10000 ++ "\n";
    const fds2 = try pipeWith(long);
    defer _ = std.c.close(fds2[0]);
    var reader2 = zib.file.LineReader.init(fds2[0]);
    const line = (try reader2.getLine(testing.allocator)).?;
    defer testing.allocator.free(line);
    try testing.expectEqual(@as(usize, 10000), line.len);

    const content = try zib.file.getFile(testing.allocator, "build.zig.zon");
    defer testing.allocator.free(content);
    try testing.expect(std.mem.indexOf(u8, content, ".name = .zib") != null);
}
