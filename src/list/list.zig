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

/// A growable list of `T` (the Zig answer to libft's t_list).
///
/// Elements live next to each other in one buffer, so `items` is a normal
/// slice you can loop over, sort or pass around. When the buffer is full it
/// doubles in size.
///
///     var names = zib.list.List([]const u8).new(allocator);
///     defer names.deinit();
///     try names.add("hello");
///     for (names.items) |name| { ... }
pub fn List(comptime T: type) type {
    return struct {
        const Self = @This();

        /// The elements in use. Valid until the next call that adds.
        items: []T = &.{},
        capacity: usize = 0,
        allocator: Allocator,

        pub fn new(allocator: Allocator) Self {
            return .{ .allocator = allocator };
        }

        /// Free the buffer. Elements that own memory must be freed first.
        pub fn deinit(self: *Self) void {
            if (self.capacity > 0) self.allocator.free(self.items.ptr[0..self.capacity]);
            self.* = undefined;
        }

        pub fn size(self: Self) usize {
            return self.items.len;
        }

        pub fn get(self: Self, index: usize) T {
            return self.items[index];
        }

        pub fn last(self: Self) ?T {
            if (self.items.len == 0) return null;
            return self.items[self.items.len - 1];
        }

        /// Append one element at the end.
        pub fn add(self: *Self, item: T) Allocator.Error!void {
            try self.ensureCapacity(self.items.len + 1);
            self.items.len += 1;
            self.items[self.items.len - 1] = item;
        }

        /// Append every element of `slice` at the end.
        pub fn addSlice(self: *Self, slice: []const T) Allocator.Error!void {
            try self.ensureCapacity(self.items.len + slice.len);
            const old = self.items.len;
            self.items.len += slice.len;
            @memcpy(self.items[old..], slice);
        }

        /// Put `item` at `index`, shifting the following elements right.
        pub fn insert(self: *Self, index: usize, item: T) Allocator.Error!void {
            std.debug.assert(index <= self.items.len);
            try self.ensureCapacity(self.items.len + 1);
            self.items.len += 1;
            var i = self.items.len - 1;
            while (i > index) : (i -= 1) self.items[i] = self.items[i - 1];
            self.items[index] = item;
        }

        /// Take out the element at `index`, keeping the order of the rest.
        pub fn remove(self: *Self, index: usize) T {
            const item = self.items[index];
            var i = index;
            while (i + 1 < self.items.len) : (i += 1) self.items[i] = self.items[i + 1];
            self.items.len -= 1;
            return item;
        }

        /// Take out the last element, or null when empty.
        pub fn pop(self: *Self) ?T {
            if (self.items.len == 0) return null;
            const item = self.items[self.items.len - 1];
            self.items.len -= 1;
            return item;
        }

        /// Forget every element but keep the buffer for reuse.
        pub fn clear(self: *Self) void {
            self.items.len = 0;
        }

        /// Hand the elements to the caller as an exactly-sized slice and
        /// leave the list empty. Caller frees it with the same allocator.
        pub fn toOwnedSlice(self: *Self) Allocator.Error![]T {
            const res = try self.allocator.alloc(T, self.items.len);
            @memcpy(res, self.items);
            const allocator = self.allocator;
            self.deinit();
            self.* = new(allocator);
            return res;
        }

        fn ensureCapacity(self: *Self, needed: usize) Allocator.Error!void {
            if (needed <= self.capacity) return;
            var new_capacity: usize = if (self.capacity == 0) 8 else self.capacity;
            while (new_capacity < needed) new_capacity *= 2;

            const buffer = try self.allocator.alloc(T, new_capacity);
            @memcpy(buffer[0..self.items.len], self.items);
            if (self.capacity > 0) self.allocator.free(self.items.ptr[0..self.capacity]);
            self.items = buffer[0..self.items.len];
            self.capacity = new_capacity;
        }
    };
}
