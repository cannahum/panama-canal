const std = @import("std");
const LinkedList = @import("linked_list.zig").LinkedList;
const DataStructureErrors = @import("errors.zig").DataStructureErrors;

pub fn HashSet(
    comptime Item: type,
    comptime hashFn: fn (Item) u64,
    comptime equalFn: fn (Item, Item) bool,
) type {
    return struct {
        const Self = @This();
        const Bucket = LinkedList(Item, equalFn, true);

        gpa: std.mem.Allocator,
        buckets: []Bucket,
        total_size: usize,
        times_grown: usize,
        max_number_of_items_in_a_bucket: usize,
        number_of_non_empty_buckets: usize,

        pub fn init(gpa: std.mem.Allocator, capacity_hint: usize) !Self {
            const cap0_needed = if (capacity_hint == 0) 8 else capacity_hint;
            const cap = @max(8, std.math.ceilPowerOfTwo(usize, cap0_needed) catch 8);
            const buckets = try gpa.alloc(Bucket, cap);
            std.debug.assert(buckets.len != 0 and (buckets.len & (buckets.len - 1)) == 0);
            for (buckets) |*bucket| {
                bucket.initInPlace(gpa);
            }
            return .{
                .gpa = gpa,
                .buckets = buckets,
                .total_size = 0,
                .times_grown = 0,
                .max_number_of_items_in_a_bucket = 0,
                .number_of_non_empty_buckets = 0,
            };
        }

        pub fn deinit(self: *Self) void {
            // free all bucket nodes, then the buckets array
            for (self.buckets) |*b| b.deinit();
            self.gpa.free(self.buckets);
            self.* = undefined;
        }

        pub fn put(self: *Self, value: Item) !void {
            // self.verify();
            if (self.has(value)) return;
            if (self.needGrow()) try self.rehash(self.buckets.len * 2);
            const idx = self.bucketIndex(value);
            // std.debug.print("[HashSet][put] idx={d} bucket@{x}\n", .{ idx, @intFromPtr(&self.buckets[idx]) });
            var bucket = &self.buckets[idx];
            const was_empty = bucket.size() == 0;
            try bucket.add(value);
            if (was_empty) self.number_of_non_empty_buckets += 1;
            if (bucket.size() > self.max_number_of_items_in_a_bucket) {
                self.max_number_of_items_in_a_bucket = bucket.size();
            }
            self.total_size += 1;
            // self.verify();
        }

        pub fn remove(self: *Self, value: Item) DataStructureErrors!void {
            const idx = self.bucketIndex(value);
            const bucket = &self.buckets[idx];
            try bucket.remove(value);
            if (bucket.size() == 0) self.number_of_non_empty_buckets -= 1;
            self.total_size -= 1;
            // self.verify();
        }

        pub fn size(self: *Self) usize {
            return self.total_size;
        }

        pub fn numberOfBuckets(self: *Self) usize {
            return self.buckets.len;
        }

        pub fn numberOfNonEmptyBuckets(self: *Self) usize {
            return self.number_of_non_empty_buckets;
        }

        pub fn maxNumberOfItemsInABucket(self: *Self) usize {
            return self.max_number_of_items_in_a_bucket;
        }

        pub fn has(self: *Self, value: Item) bool {
            const idx = self.bucketIndex(value);
            return self.buckets[idx].has(value);
        }

        pub fn printStatistics(self: *Self, writer: anytype) !void {
            try writer.print("HashSet Statistics:\n", .{});
            try writer.print("Total items: {}\n", .{self.total_size});
            try writer.print("Number of times it grew: {}\n", .{self.times_grown});
            try writer.print("Number of buckets: {}\n", .{self.numberOfBuckets()});
            try writer.print("Number of non-empty buckets: {}\n", .{self.numberOfNonEmptyBuckets()});
            try writer.print("Max number of items in any bucket: {}\n", .{self.maxNumberOfItemsInABucket()});
        }

        fn bucketIndex(self: *Self, x: Item) usize {
            const mask_u64: u64 = @intCast(self.buckets.len - 1); // usize -> u64
            const idx_u64 = hashFn(x) & mask_u64; // keep in-range first
            return @as(usize, @intCast(idx_u64));
        }

        fn needGrow(self: *Self) bool {
            return (self.total_size + 1) > self.buckets.len * 10;
        }

        fn rehash(self: *Self, new_cap: usize) !void {
            // std.debug.print("rehashing\n", .{});
            const new_buckets = try self.gpa.alloc(Bucket, new_cap);
            for (new_buckets) |*bucket| {
                bucket.initInPlace(self.gpa);
            }
            const mask_u64: u64 = @intCast(new_cap - 1);
            var new_max_number_of_items_in_a_bucket: usize = 0;
            var new_number_of_non_empty_buckets: usize = 0;
            for (self.buckets) |*old_bucket| {
                while (old_bucket.popFrontNode()) |node| {
                    std.debug.assert(node.next == null);
                    const idx_u64 = hashFn(node.value) & mask_u64;
                    const idx: usize = @as(usize, @intCast(idx_u64));
                    var new_bucket = &new_buckets[idx];
                    // std.debug.print("[rehash] old={x} -> new={x}\n", .{ @intFromPtr(old_bucket), @intFromPtr(new_bucket) });
                    if (new_bucket.size() == 0) new_number_of_non_empty_buckets += 1;
                    new_bucket.pushFrontNode(node);
                    const new_bucket_size = new_bucket.size();
                    if (new_bucket_size > new_max_number_of_items_in_a_bucket) {
                        new_max_number_of_items_in_a_bucket = new_bucket_size;
                    }
                } else |_| {}
                old_bucket.deinit();
            }
            // old buckets are now empty; just free their bucket array shell
            // (no nodes left to deinit)
            self.gpa.free(self.buckets);
            self.buckets = new_buckets;
            self.times_grown += 1;
            self.max_number_of_items_in_a_bucket = new_max_number_of_items_in_a_bucket;
            self.number_of_non_empty_buckets = new_number_of_non_empty_buckets;
            std.debug.assert(self.buckets.len != 0 and (self.buckets.len & (self.buckets.len - 1)) == 0);
        }

        fn verify(self: *Self) void {
            var sum: usize = 0;
            for (self.buckets) |*b| {
                // list-level check; if it fails we know the bucket index
                // std.debug.print("[HashSet][verify] check bucket {d} @ {x}\n", .{ i, @intFromPtr(b) });
                b.checkInvariants();
                sum += b.size();
            }
            std.debug.assert(sum == self.total_size);
        }
    };
}

// -------- helpers: hashes & equality --------
fn hashI32(x: i32) u64 {
    return std.hash.Wyhash.hash(0, std.mem.asBytes(&x));
}

fn eqlI32(a: i32, b: i32) bool {
    return a == b;
}

fn hashStr(s: []const u8) u64 {
    return std.hash.Wyhash.hash(0, s);
}
// equality for strings: std.mem.eql(u8)

// Terrible hash to force collisions (everything maps to same bucket)
fn badHashI32(_: i32) u64 {
    return 0;
}

// --------------------------------------------

test "HashSet<int>: init/deinit (no leaks)" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 0);
    defer set.deinit();

    try std.testing.expectEqual(0, set.size());
    try std.testing.expect(!set.has(123));
}

test "HashSet<int>: put/has/remove happy path" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 8);
    defer set.deinit();

    try set.put(10);
    try set.put(20);
    try set.put(30);

    try std.testing.expect(set.has(10));
    try std.testing.expect(set.has(20));
    try std.testing.expect(set.has(30));
    try std.testing.expectEqual(3, set.size());

    try set.remove(20);
    try std.testing.expect(!set.has(20));
    try std.testing.expectEqual(2, set.size());

    // removing again should be an error.
    try std.testing.expectError(DataStructureErrors.ItemNotFound, set.remove(20));
    try std.testing.expectEqual(2, set.size());
}

test "HashSet<int>: duplicate inserts don't increase size" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 8);
    defer set.deinit();

    try set.put(42);
    try set.put(42);
    try set.put(42);

    try std.testing.expect(set.has(42));
    try std.testing.expectEqual(1, set.size());
}

test "HashSet<int>: remove on empty / not found returns ItemNotFound error" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 8);
    defer set.deinit();

    try std.testing.expectError(DataStructureErrors.ItemNotFound, set.remove(999));
    try set.put(1);
    try std.testing.expectError(DataStructureErrors.ItemNotFound, set.remove(2));
}

test "HashSet<int>: heavy collisions via bad hash" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, badHashI32, eqlI32).init(a, 8);
    defer set.deinit();

    // All items collide into the same bucket; exercises chaining & remove
    const N = 200;
    var i: i32 = 0;
    while (i < N) : (i += 1) {
        try set.put(i);
    }
    try std.testing.expectEqual(N, set.size());

    // Spot check membership
    try std.testing.expect(set.has(0));
    try std.testing.expect(set.has(57));
    try std.testing.expect(set.has(199));

    // Remove a few from the middle / edges
    try set.remove(0);
    try set.remove(57);
    try set.remove(199);
    try std.testing.expectEqual(N - 3, set.size());

    try std.testing.expect(!set.has(0));
    try std.testing.expect(!set.has(57));
    try std.testing.expect(!set.has(199));
}

test "HashSet<int>: growth & rehash preserves membership" {
    const a = std.testing.allocator;
    var set = try HashSet(i32, hashI32, eqlI32).init(a, 8);
    defer set.deinit();

    // Insert enough to trigger at least a couple of rehashes
    const N = 2000;
    var i: i32 = 0;
    while (i < N) : (i += 1) {
        try set.put(i);
    }
    try std.testing.expectEqual(N, set.size());

    // Verify random samples still present after rehashing
    try std.testing.expect(set.has(0));
    try std.testing.expect(set.has(1));
    try std.testing.expect(set.has(123));
    try std.testing.expect(set.has(1024));
    try std.testing.expect(set.has(N - 1));

    // Remove a span and verify
    var j: i32 = 100;
    while (j < 200) : (j += 1) {
        try set.remove(j);
    }
    try std.testing.expectEqual(N - 100, set.size());
    try std.testing.expect(!set.has(150));
}

fn eqlStr(a: []const u8, b: []const u8) bool {
    return std.mem.eql(u8, a, b);
}

test "HashSet<string>: literals work; duplicates ignored" {
    const a = std.testing.allocator;
    var set = try HashSet([]const u8, hashStr, eqlStr).init(a, 4);
    defer set.deinit();

    try set.put("alpha");
    try set.put("beta");
    try set.put("alpha"); // duplicate
    try set.put("gamma");

    try std.testing.expect(set.has("alpha"));
    try std.testing.expect(set.has("beta"));
    try std.testing.expect(set.has("gamma"));
    try std.testing.expectEqual(3, set.size());
}

test "HashSet<string>: owned strings (remove then free to avoid leaks)" {
    const a = std.testing.allocator;
    var set = try HashSet([]const u8, hashStr, eqlStr).init(a, 8);
    defer set.deinit();

    const s1 = try a.dupe(u8, "coffee");
    const s2 = try a.dupe(u8, "matcha");
    const s3 = try a.dupe(u8, "espresso");

    // NOTE: The set does not own the strings; we control their lifetime.
    try set.put(s1);
    try set.put(s2);
    try set.put(s3);
    try std.testing.expectEqual(3, set.size());

    try std.testing.expect(set.has("coffee"));
    try std.testing.expect(set.has("matcha"));

    // Remove and then free to keep the test leak-free
    try set.remove("coffee");
    try set.remove("matcha");
    try set.remove("espresso");

    a.free(s1);
    a.free(s2);
    a.free(s3);

    try std.testing.expectEqual(0, set.size());
}
