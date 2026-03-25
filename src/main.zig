const std = @import("std");
const assert = std.debug.assert;
const debug_print = std.debug.print;

const lib = @import("hello_zig");

pub fn main() !void {
    var dbga = std.heap.DebugAllocator(.{}) // Pass empty struct literal to use defaults
        .init; // Need the init to turn a type into a value
    defer _ = dbga.deinit(); // Needed to detect leaks

    // Turn the allocator into a dynamically dispatched "standard memory allocation interface"
    // Sorta like Rust's trait objects; i.e. `let allocator = &dyn Allocator`.
    const allocator = dbga.allocator();

    // `try value` = sugar for `value catch |err| return err`
    // Sorta like Rust's `?` operator
    var rc = try lib.Rc.new(12, allocator);

    // Sorta like Rust's `.unwrap()` - assumed not to be an error
    defer rc.unref() catch unreachable; // Should destroy the Rc

    {
        // `value.?` = sugar for `value orelse unreachable`
        // Sorta like Rust's `.unwrap()` too
        const ptr = rc.ref().?;
        defer rc.unref() catch unreachable; // Comment this out to cause a memory leak

        // Wrap the values to be formatted into a struct (to mimic variadicity)
        debug_print("Rc ref count: {}\nRc value: {}\n", .{ rc.ref_count(), ptr.* });
    }
}
