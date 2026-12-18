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

const std = @import("std");
const Allocator = std.mem.Allocator;
const posix = std.posix;

/// Reads a file descriptor line by line (libft's get_next_line).
///
/// get_next_line kept its leftover bytes in a static variable, so it could
/// only follow one fd at a time. Here the leftover lives in the struct, so
/// every reader is independent.
///
///     var reader = zib.file.LineReader.init(0); // stdin
///     while (try reader.getLine(allocator)) |line| {
///         defer allocator.free(line);
///         ...
///     }
pub const LineReader = struct {
    fd: posix.fd_t,
    buf: [4096]u8 = undefined,
    start: usize = 0,
    end: usize = 0,
    eof: bool = false,

    pub fn init(fd: posix.fd_t) LineReader {
        return .{ .fd = fd };
    }

    /// Next line without its '\n', or null at end of input. The last line
    /// is returned even if it has no '\n'. Caller owns the line.
    pub fn getLine(self: *LineReader, allocator: Allocator) !?[]u8 {
        var line: std.ArrayList(u8) = .empty;
        errdefer line.deinit(allocator);

        while (true) {
            if (self.start == self.end) {
                if (self.eof) break;
                const n = try posix.read(self.fd, &self.buf);
                if (n == 0) {
                    self.eof = true;
                    break;
                }
                self.start = 0;
                self.end = n;
            }
            const pending = self.buf[self.start..self.end];
            if (std.mem.indexOfScalar(u8, pending, '\n')) |nl| {
                try line.appendSlice(allocator, pending[0..nl]);
                self.start += nl + 1;
                return try line.toOwnedSlice(allocator);
            }
            try line.appendSlice(allocator, pending);
            self.start = self.end;
        }
        if (line.items.len == 0) {
            line.deinit(allocator);
            return null;
        }
        return try line.toOwnedSlice(allocator);
    }
};

/// One-shot helper: next line of `reader`, see `LineReader.getLine`.
pub fn getLine(reader: *LineReader, allocator: Allocator) !?[]u8 {
    return reader.getLine(allocator);
}
