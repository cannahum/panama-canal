const std = @import("std");
const DataStructureErrors = @import("errors.zig").DataStructureErrors;

pub fn Stack(comptime Item: type) type {
    return struct {
        const Self = @This();
        const Node = struct {
            data: Item,
            next: ?*Node,
        };

        gpa: std.mem.Allocator,
        start: ?*Node,
        length: u32,

        pub fn init(gpa: std.mem.Allocator) Self {
            return Self{
                .gpa = gpa,
                .start = null,
                .length = 0,
            };
        }

        pub fn deinit(self: *Self) void {
            var n = self.start;
            while (n) |cur| {
                const next = cur.next;
                self.gpa.destroy(cur);
                n = next;
            }
            self.start = null;
            self.length = 0;
        }

        pub fn push(self: *Self, value: Item) !void {
            const node = try self.gpa.create(Node);
            node.* = .{ .data = value, .next = null };
            if (self.start) |start| {
                node.next = start;
            }
            self.start = node;
            self.length += 1;
        }

        pub fn pop(self: *Self) DataStructureErrors!Item {
            if (self.start) |start| {
                defer self.gpa.destroy(start);
                const next = start.next;
                self.start = next;
                self.length -= 1;
                return start.data;
            }
            return DataStructureErrors.NoItemLeft;
        }

        pub fn size(self: *Self) u32 {
            return self.length;
        }
    };
}

test "stack" {
    var int_stack = Stack(i32).init(std.testing.allocator);

    try int_stack.push(25);
    try int_stack.push(50);
    try int_stack.push(75);
    try int_stack.push(100);

    try std.testing.expectEqual(100, int_stack.pop());
    try std.testing.expectEqual(75, int_stack.pop());
    try std.testing.expectEqual(50, int_stack.pop());
    try std.testing.expectEqual(25, int_stack.pop());
    try std.testing.expectEqual(DataStructureErrors.NoItemLeft, int_stack.pop());

    try int_stack.push(5);
    try std.testing.expectEqual(5, int_stack.pop());
    try std.testing.expectEqual(DataStructureErrors.NoItemLeft, int_stack.pop());
}
