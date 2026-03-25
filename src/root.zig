//! By convention, root.zig is the root source file when making a library.
const std = @import("std");

/// Enum of all errors for this library.
const Error = error{
    UseAfterFree,
};

/// Unatomic, ref-counted, heap-allocated i64 value
pub const Rc = struct {
    /// The reference count. Do not modify manually. Modify only via `ref()` or `unref()`.
    count: usize,
    /// The pointer to the heap-allocated data. Do not modify. Read only via `ref_count()`.
    /// Is only ever null when the Rc has been destroyed, as a safety for use-after-free.
    data: ?*i64,
    /// The allocator used, or rather an opaque pointer thereto. Do not modify.
    allocator: std.mem.Allocator,

    const Self = @This();

    /// Creates a new Rc, allocating memory for it
    pub fn new(value: i64, allocator: std.mem.Allocator) std.mem.Allocator.Error!Self {
        const ptr = try allocator.create(@TypeOf(value));
        ptr.* = value;

        return Self{ .count = 1, .data = ptr, .allocator = allocator };
    }

    /// Increments the Rc's reference count and returns the pointer contained.
    pub fn ref(self: *Self) ?*i64 {
        self.count += 1;

        return self.data;
    }

    /// Decrements the Rc's reference count.
    ///
    /// If that leads to the reference count reaching zero, this method will free the allocation and destroy the Rc.
    /// Attempting to change the ref count afterwards will return errors.
    ///
    /// Continuing to use the Rc's pointer after unref-ing it risks use-after-free.
    /// Therefore, it is recommended to use mainly through `defer` in the same scope as `ref()` was run.
    pub fn unref(self: *Self) Error!void {
        const ptr = self.data orelse return Error.UseAfterFree;

        self.count -= 1;

        if (self.count == 0) {
            self.allocator.destroy(ptr);
            self.data = null;
        }
    }

    /// Returns the current reference count.
    pub fn ref_count(self: *Self) usize {
        // I suppose it's not *strictly* use-after-free, since then it will simply return 0...
        return self.count;
    }
};
