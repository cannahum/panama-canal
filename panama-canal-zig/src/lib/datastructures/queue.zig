const std = @import("std");
const DataStructureErrors = @import("errors.zig").DataStructureErrors;

pub fn Queue(comptime Item: type) type {
    return struct {
        const Self = @This();
        const Node = struct {
            data: Item,
            next: ?*Node,
        };

        gpa: std.mem.Allocator,
        head: ?*Node, // front (dequeue)
        tail: ?*Node, // back  (enqueue)
        len: usize,
        max_seen: usize,

        pub fn init(gpa: std.mem.Allocator) Self {
            return .{
                .gpa = gpa,
                .head = null,
                .tail = null,
                .len = 0,
                .max_seen = 0,
            };
        }

        pub fn deinit(self: *Self) void {
            var n = self.head;
            while (n) |cur| {
                const next = cur.next;
                self.gpa.destroy(cur);
                n = next;
            }
            self.* = .{
                .gpa = self.gpa,
                .head = null,
                .tail = null,
                .len = 0,
                .max_seen = 0,
            };
        }

        pub fn enqueue(self: *Self, value: Item) !void {
            const node = try self.gpa.create(Node);
            node.* = .{ .data = value, .next = null };

            if (self.tail) |t| {
                // non-empty: link old tail -> new node
                t.next = node;
            } else {
                // empty: head becomes this node too
                self.head = node;
            }
            self.tail = node;
            self.len += 1;
            if (self.len > self.max_seen) self.max_seen = self.len;
        }

        pub fn dequeue(self: *Self) DataStructureErrors!Item {
            const h = self.head orelse return DataStructureErrors.NoItemLeft;
            const next = h.next;
            const data = h.data;
            self.head = next;
            if (self.head == null) {
                // became empty: clear tail too (this was the missing piece)
                self.tail = null;
            }
            self.len -= 1;
            self.gpa.destroy(h);
            return data;
        }

        pub fn size(self: *Self) usize {
            return self.len;
        }

        pub fn printStatistics(self: *Self, writer: anytype) !void {
            try writer.print("Queue Statistics:\n", .{});
            try writer.print("Current size: {}\n", .{self.len});
            try writer.print("Max size (high-water mark): {}\n", .{self.max_seen});
        }

        fn check(self: *Self) void {
            // simple invariants to catch bugs fast
            var count: usize = 0;
            var last: ?*Node = null;
            var n = self.head;
            while (n) |p| {
                count += 1;
                if (p.next == null) last = p;
                n = p.next;
            }
            std.debug.assert(count == self.len);
            std.debug.assert((self.len == 0 and self.head == null and self.tail == null) or (self.len > 0 and self.head != null and self.tail == last));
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
