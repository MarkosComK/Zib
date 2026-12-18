//==============================================================================
// |‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾‾|
// |                                                                           |
// | ███████╗██╗██████╗  ────────── ZIB LIBRARY ────────                       |
// | ╚══███╔╝██║██╔══██╗                                                       |
// |   ███╔╝ ██║██████╔╝  Created: 2025-01-20 20:41:10                         |
// |  ███╔╝  ██║██╔══██╗  Last Updated: 2025-01-20 20:20:19                    |
// | ███████╗██║██████╔╝                                                       |
// | ╚══════╝╚═╝╚═════╝                                                        |
// |___________________________________________________________________________|
//==============================================================================

const std = @import("std");
const length = @import("./length.zig").length;
const duplicate = @import("./duplicate.zig").duplicate;
const Error = @import("./string.zig").Error;

fn countWords(str: []const u8, delimiter: u8) usize {
    var words: usize = 0;
    var in_word: bool = false;

    for (str) |char| {
        if (char == delimiter) {
            in_word = false;
        } else if (!in_word) {
            words += 1;
            in_word = true;
        }
    }
    return words;
}

/// Split `str` on `delimiter`, skipping empty words ("a::b" gives "a", "b").
/// Caller owns the outer slice and every word.
pub fn split(allocator: std.mem.Allocator, str: []const u8, delimiter: u8) ![][]u8 {
    const len = length(str);
    if (len == 0) return Error.EmptyString;

    const words: usize = countWords(str[0..len], delimiter);
    const res: [][]u8 = try allocator.alloc([]u8, words);
    var done: usize = 0;
    errdefer {
        for (res[0..done]) |word| allocator.free(word);
        allocator.free(res);
    }

    var i: usize = 0;
    while (i < len) {
        if (str[i] == delimiter) {
            i += 1;
            continue;
        }
        const start = i;
        while (i < len and str[i] != delimiter) i += 1;
        // The last word used to be dropped when the string did not end
        // with the delimiter; copying at the end of each word fixes that.
        res[done] = try duplicate(allocator, str[start..i]);
        done += 1;
    }
    return res;
}
