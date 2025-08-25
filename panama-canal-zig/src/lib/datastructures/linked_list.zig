const std = @import("std");
const DataStructureErrors = @import("errors.zig").DataStructureErrors;

const OOM = error{OutOfMemory};
const LinkedListErrors = DataStructureErrors || OOM;

pub fn LinkedList(comptime Item: type, comptime equalityFn: fn (Item, Item) bool, unique: ?bool) type {
    return struct {
        const Self = @This();
        const Node = struct {
            value: Item,
            next: ?*Node,
            owner_id: usize,
        };

        gpa: std.mem.Allocator,
        head: ?*Node,
        tail: ?*Node,
        length: u32,
        // DEBUG: ensure we never mutate a by-value copy
        self_id: usize,

        /// In-place initializer so we know our own address.
        pub fn initInPlace(self: *Self, gpa: std.mem.Allocator) void {
            self.* = .{
                .gpa = gpa,
                .head = null,
                .tail = null,
                .length = 0,
                .self_id = @intFromPtr(self),
            };
        }

        inline fn checkSelf(self: *const Self) void {
            std.debug.assert(self.self_id == @intFromPtr(self));
        }

        // If you still want the old init(), keep it for non-mutating use,
        // but prefer initInPlace() wherever the list will be mutated.
        pub fn init(gpa: std.mem.Allocator) Self {
            const tmp: Self = .{
                .gpa = gpa,
                .head = null,
                .tail = null,
                .length = 0,
                .self_id = 0, // no guard (copyable)
            };
            return tmp;
        }

        pub fn deinit(self: *Self) void {
            self.checkSelf();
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

        pub fn add(self: *Self, value: Item) LinkedListErrors!void {
            // std.debug.print("[LinkedList][add] is mentioned\n", .{});
            self.checkSelf();
            if ((unique orelse true) and self.has(value))
                return DataStructureErrors.UniquenessViolation;
            const node = try self.gpa.create(Node);
            node.* = .{ .value = value, .next = null, .owner_id = self.self_id };
            if (self.tail) |tail| {
                // std.debug.print("[LinkedList][add] self={x} self_id={x} tail={x} tail.owner={x}\n", .{ @intFromPtr(self), self.self_id, @intFromPtr(tail), tail.owner_id });
                std.debug.assert(tail.owner_id == self.self_id); // not someone else’s tail
                tail.next = node;
            } else {
                self.head = node;
            }
            self.tail = node;
            self.length += 1;
            self.checkInvariants();
        }

        pub fn remove(self: *Self, value: Item) DataStructureErrors!void {
            // std.debug.print("[LinkedList][remove] is mentioned\n", .{});
            self.checkSelf();
            // empty list?
            const h = self.head orelse return DataStructureErrors.ItemNotFound;

            // are we removing head?
            if (equalityFn(h.value, value)) {
                self.head = h.next;
                if (self.head == null) self.tail = null; // removing sole node.
                self.gpa.destroy(h);
                self.length -= 1;
                self.checkInvariants();
                return;
            }

            var prev = h;
            var current = h.next;
            while (current) |currentNode| {
                if (equalityFn(currentNode.value, value)) {
                    prev.next = currentNode.next;
                    if (prev.next == null) self.tail = prev;
                    self.gpa.destroy(currentNode);
                    self.length -= 1;
                    return;
                }
                prev = currentNode;
                current = currentNode.next;
                self.checkInvariants();
            }
            return DataStructureErrors.ItemNotFound;
        }

        pub fn popFrontNode(self: *Self) DataStructureErrors!*Node {
            // std.debug.print("[LinkedList][popFrontNode] is mentioned\n", .{});
            self.checkSelf();
            const node = self.head orelse return DataStructureErrors.ItemNotFound;
            std.debug.assert(node.owner_id == self.self_id);
            if (self.length == 1) std.debug.assert(node.next == null);
            self.head = node.next;
            if (self.head == null) self.tail = null;
            self.length -= 1;
            node.next = null;
            node.owner_id = 0;
            self.checkInvariants();
            return node;
        }

        pub fn pushFrontNode(self: *Self, node: *Node) void {
            // std.debug.print("[LinkedList][pushFrontNode] is mentioned\n", .{});
            self.checkSelf();
            std.debug.assert(node.next == null);
            std.debug.assert(node.owner_id == 0 or node.owner_id == self.self_id);
            // transfer ownership to this bucket.
            node.owner_id = self.self_id;
            node.next = self.head;
            self.head = node;
            if (self.tail == null) self.tail = node;
            self.length += 1;
            self.checkInvariants();
        }

        pub fn size(self: *Self) u32 {
            return self.length;
        }

        pub fn has(self: *Self, value: Item) bool {
            // read-only; keep allowed on copies too if you want
            var cur = self.head;
            while (cur) |n| {
                if (equalityFn(n.value, value)) return true;
                cur = n.next;
            }
            return false;
        }

        pub fn checkInvariants(self: *Self) void {
            var count: u32 = 0;
            var last: ?*Node = null;
            var n = self.head;
            while (n) |p| {
                // std.debug.print("[LinkedList][checkInvariants] p.owner_id: {}, self.self_id: {}\n", .{ p.owner_id, self.self_id });
                std.debug.assert(p.owner_id == self.self_id); // <--- key
                count += 1;
                if (p.next == null) last = p;
                n = p.next;
            }
            // std.debug.print("[LinkedList][checkInvariants] count is {} | self.length is {}\n", .{ count, self.length });
            std.debug.assert(count == self.length);
            std.debug.assert((count == 0 and self.tail == null) or (count > 0 and self.tail == last));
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
    const ListI32 = LinkedList(i32, eqlInt, true);
    const allocator = std.testing.allocator;
    var list: ListI32 = undefined; // reserve storage
    list.initInPlace(allocator); // initialize in place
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
    const ListStr = LinkedList([]const u8, eqlStr, true);
    const allocator = std.testing.allocator;
    var listA: ListStr = undefined; // reserve storage
    listA.initInPlace(allocator); // initialize in place
    defer listA.deinit();

    try listA.add("a");
    try listA.add("b");
    try listA.add("c");
    try std.testing.expectEqual(3, listA.size());

    var listB: ListStr = undefined; // reserve storage
    listB.initInPlace(allocator); // initialize in place
    defer listB.deinit();

    while (listA.popFrontNode()) |n| {
        listB.pushFrontNode(n);
    } else |_| {
        // Error is ignored here
    }
    try std.testing.expectEqual(0, listA.size());
    try std.testing.expectEqual(3, listB.size());
}
