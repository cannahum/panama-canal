const std = @import("std");
const DataStructureErrors = @import("datastructures").DataStructureErrors;

const OOM = error{OutOfMemory};
const LinkedListErrors = DataStructureErrors || OOM;

pub fn LinkedList(comptime Item: type, comptime equalityFn: fn (Item, Item) bool, unique: ?bool) type {
    return struct {
        const Self = @This();
        const Node = struct {
            value: Item,
            next: ?*Node,
        };

        gpa: std.mem.Allocator,
        head: ?*Node,
        tail: ?*Node,
        length: u32,

        pub fn init(gpa: std.mem.Allocator) Self {
            return Self{
                .gpa = gpa,
                .head = null,
                .tail = null,
                .length = 0,
            };
        }

        pub fn deinit(self: *Self) void {
            var cur = self.head;
            while (cur) |n| {
                const next = n.next;
                self.gpa.destroy(n);
                cur = next;
            }
            self.head = null;
            self.tail = null;
            self.length = 0;
        }

        pub fn has(self: *Self, value: Item) bool {
            var current = self.head;
            while (current != null) : (current = current.?.next) {
                if (equalityFn(current.?.value, value)) {
                    return true;
                }
            }
            return false;
        }

        pub fn add(self: *Self, value: Item) LinkedListErrors!void {
            if (unique orelse true and self.has(value)) {
                return DataStructureErrors.UniquenessViolation;
            }
            const node = try self.gpa.create(Node);
            node.* = Node{ .value = value, .next = null };
            if (self.tail) |tail| {
                tail.next = node;
            } else {
                self.head = node;
            }
            self.tail = node;
            self.length += 1;
        }

        pub fn remove(self: *Self, value: Item) DataStructureErrors!void {
            var current = self.head;
            while (current != null) : (current = current.?.next) {
                if (std.meta.eql(current, self.head)) {
                    if (equalityFn(current.?.value, value)) {
                        defer self.gpa.destroy(current.?);
                        self.head = current.?.next;
                        self.length -= 1;
                        return;
                    }
                }
                const next = current.?.next;
                if (next == null) {
                    // `current` must be the tail then.
                    // But we should have caught this in the else if clause
                    // during the last iteration.
                    // Then we conclude that this is head = tail, the only item left.
                    if (equalityFn(current.?.value, value)) {
                        defer self.gpa.destroy(current.?);
                        self.head = null;
                        self.tail = null;
                        self.length = 0;
                        return;
                    }
                } else if (equalityFn(next.?.value, value)) {
                    defer self.gpa.destroy(next.?);
                    current.?.next = next.?.next;
                    // reassign tail, if necessary
                    if (current.?.next == null) {
                        self.tail = current;
                    }
                    self.length -= 1;
                    return;
                }
            }
            return DataStructureErrors.ItemNotFound;
        }

        pub fn popFrontNode(self: *Self) DataStructureErrors!*Node {
            const node = self.head orelse return DataStructureErrors.NoItemLeft;
            self.head = node.next;
            self.length -= 1;
            node.next = null;
            return node;
        }

        pub fn pushFrontNode(self: *Self, node: *Node) void {
            node.next = self.head;
            self.head = node;
            if (self.tail == null) {
                self.tail = node;
            }
            self.length += 1;
        }

        pub fn size(self: *Self) u32 {
            return self.length;
        }
    };
}

pub fn eqlInt(a: i32, b: i32) bool {
    return a == b;
}

pub fn eqlStr(a: []const u8, b: []const u8) bool {
    return std.mem.eql(u8, a, b);
}

test "linked list" {
    const allocator = std.testing.allocator;
    var list = LinkedList(i32, eqlInt, true).init(allocator);
    defer list.deinit();

    try list.add(1);
    try list.add(2);
    try list.add(3);
    try std.testing.expectEqual(3, list.size());

    // uniqueness test
    try std.testing.expectEqual(DataStructureErrors.UniquenessViolation, list.add(1));
    try std.testing.expectEqual(3, list.size());

    // Test for existence of items
    try std.testing.expectEqual(true, list.has(1));
    try std.testing.expectEqual(true, list.has(2));
    try std.testing.expectEqual(true, list.has(3));
    try std.testing.expectEqual(false, list.has(4)); // Not added

    // Test removal of a middle item
    try list.remove(2);
    try std.testing.expectEqual(2, list.size());

    // Test removal of the tail
    try list.remove(3);
    try std.testing.expectEqual(1, list.size());

    // Test removal of the head while there is another node left.
    try list.add(4);
    try std.testing.expectEqual(2, list.size());
    // Test removal of the head while it's the only item.
    try list.remove(1);
    try std.testing.expectEqual(1, list.size());

    try list.remove(4);
    try std.testing.expectEqual(0, list.size());

    // Test removal of a non-existing item.
    try std.testing.expectEqual(DataStructureErrors.ItemNotFound, list.remove(4));
    try std.testing.expectEqual(0, list.size());

    // Test for existence after removal
    try std.testing.expectEqual(false, list.has(1));
    try std.testing.expectEqual(false, list.has(2));
    try std.testing.expectEqual(false, list.has(3));
}

test "popFrontNode and pushFrontNode" {
    const allocator = std.testing.allocator;
    var listA = LinkedList([]const u8, eqlStr, true).init(allocator);
    defer listA.deinit();
    try listA.add("a");
    try listA.add("b");
    try listA.add("c");
    try std.testing.expectEqual(3, listA.size());
    var listB = LinkedList([]const u8, eqlStr, true).init(allocator);
    defer listB.deinit();
    while (listA.popFrontNode()) |n| {
        listB.pushFrontNode(n);
    } else |_| {
        // Error is ignored here
    }
    try std.testing.expectEqual(0, listA.size());
    try std.testing.expectEqual(3, listB.size());
}
