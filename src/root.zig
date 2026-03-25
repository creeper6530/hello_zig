//! By convention, root.zig is the root source file when making a library.
const std = @import("std");

const Vec = struct {
    data: ?*i64,
    len: usize,
    cap: usize,

    allocator: std.mem.Allocator,

    const Self = @This();

    fn new(allocator: std.mem.Allocator) Self {
        return Self{ null, 0, 0, allocator };
    }

    fn with_capacity(allocator: std.mem.Allocator, capacity: usize) Self {
        const alloc = allocator.alloc(capacity);

        return Self{ .data = alloc, .len = 0, .capacity = capacity };
    }
};
