const std = @import("std");
const DataStructureErrors = @import("datastructures").DataStructureErrors;

pub fn Queue(comptime Item: type) type {
    return struct {
        const Self = @This();
        const Node = struct {
            data: Item,
            next: ?*Node,
        };

        gpa: std.mem.Allocator,
        start: ?*Node,
        end: ?*Node,
        length: u32,

        pub fn init(gpa: std.mem.Allocator) Self {
            return Self{
                .gpa = gpa,
                .start = null,
                .end = null,
                .length = 0,
            };
        }

        pub fn enqueue(self: *Self, value: Item) !void {
            const node = try self.gpa.create(Node);
            node.* = .{ .data = value, .next = null };
            if (self.start) |start| {
                start.next = node;
            }
            self.start = node;
            if (self.end == null) {
                self.end = self.start;
            }
            self.length += 1;
        }

        pub fn dequeue(self: *Self) DataStructureErrors!Item {
            if (self.end) |end| {
                defer self.gpa.destroy(end);
                const next = end.next;
                self.end = next;
                self.length -= 1;
                return end.data;
            }
            return DataStructureErrors.NoItemLeft;
        }

        pub fn size(self: *Self) u32 {
            return self.length;
        }
    };
}

test "queue" {
    var int_queue = Queue(i32).init(std.testing.allocator);

    try int_queue.enqueue(25);
    try int_queue.enqueue(50);
    try int_queue.enqueue(75);
    try int_queue.enqueue(100);

    try std.testing.expectEqual(25, int_queue.dequeue());
    try std.testing.expectEqual(50, int_queue.dequeue());
    try std.testing.expectEqual(75, int_queue.dequeue());
    try std.testing.expectEqual(100, int_queue.dequeue());
    try std.testing.expectEqual(DataStructureErrors.NoItemLeft, int_queue.dequeue());

    try int_queue.enqueue(5);
    try std.testing.expectEqual(5, int_queue.dequeue());
    try std.testing.expectEqual(DataStructureErrors.NoItemLeft, int_queue.dequeue());
}
