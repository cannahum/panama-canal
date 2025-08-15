const std = @import("std");

pub fn build(b: *std.Build) !void {
    //  Note:
    // 'b.createModule()' creates a private module.
    // 'b.addModule()' creates a public module that can be imported by other build scripts.
    _ = b.addModule("queue", .{ .root_source_file = b.path("queue.zig") });
    _ = b.addModule("stack", .{ .root_source_file = b.path("stack.zig") });
}
