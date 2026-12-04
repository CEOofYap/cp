const std = @import("std");
const Allocator = std.mem.Allocator;
const test_alloc = std.testing.allocator;
const Pair = struct {
    key: u64,
    count: u64,
};

fn descending(_: void, a: Pair, b: Pair) bool {
    return a.count > b.count;
}

fn ascending(_: void, a: Pair, b: Pair) bool {
    return a.count < b.count;
}

pub fn solve(input: []const u8, alloc: Allocator) !u64 {
    var it = std.mem.splitScalar(u8, input, '\n');
    var freq = std.AutoHashMap(u64, u64).init(alloc);
    defer freq.deinit();

    var pairs: std.ArrayList(Pair) = .empty;
    defer pairs.deinit(alloc);

    while (it.next()) |raw_num| {
        const trimmed = std.mem.trim(u8, raw_num, " \t\r\n");
        const num: u64 = try std.fmt.parseInt(u64, trimmed, 10);

        const prev_freq = freq.get(num) orelse 0;
        try freq.put(num, prev_freq + 1);
    }

    var iter = freq.iterator();
    while (iter.next()) |entry| {
        try pairs.append(alloc, .{ .key = entry.key_ptr.*, .count = entry.value_ptr.* });
    }
    std.mem.sort(Pair, pairs.items, {}, descending);

    const k = @min(3, pairs.items.len);
    var product: u64 = 1;
    for (pairs.items[0..k]) |pair| {
        std.debug.print("Key: {d}, Occurrences: {d}\n", .{
            pair.key,
            pair.count,
        });
        product *= pair.key;
    }
    return product;
}

test "sample input" {
    const input =
        \\ 57
        \\ 57
        \\ 55
        \\ 57
        \\ 76
        \\ 78
        \\ 57
        \\ 45
        \\ 43
        \\ 78
        \\ 43
        \\ 76
        \\ 43
        \\ 78
        \\ 57
        \\ 45
        \\ 57
        \\ 76
        \\ 43
        \\ 43
        \\ 76
    ;
    const result = try solve(input, test_alloc);
    try std.testing.expectEqual(186276, result);
}

pub fn solve_second_part(input: []const u8, alloc: Allocator) !u64 {
    var it = std.mem.splitScalar(u8, input, '\n');
    var freq = std.AutoHashMap(u64, u64).init(alloc);
    defer freq.deinit();

    var pairs: std.ArrayList(Pair) = .empty;
    defer pairs.deinit(alloc);

    while (it.next()) |raw_num| {
        const trimmed = std.mem.trim(u8, raw_num, " \t\r\n");
        const num: u64 = try std.fmt.parseInt(u64, trimmed, 10);

        const prev_freq = freq.get(num) orelse 0;
        try freq.put(num, prev_freq + 1);
    }

    var iter = freq.iterator();
    while (iter.next()) |entry| {
        try pairs.append(alloc, .{ .key = entry.key_ptr.*, .count = entry.value_ptr.* });
    }
    std.mem.sort(Pair, pairs.items, {}, ascending);

    const k = @min(3, pairs.items.len);
    var product: u64 = 1;
    for (pairs.items[0..k]) |pair| {
        std.debug.print("Key: {d}, Occurrences: {d}\n", .{
            pair.key,
            pair.count,
        });
        product *= pair.key;
    }
    return product;
}

test "sample input 2" {
    const input =
        \\ 57
        \\ 57
        \\ 55
        \\ 57
        \\ 76
        \\ 78
        \\ 57
        \\ 45
        \\ 43
        \\ 78
        \\ 43
        \\ 76
        \\ 43
        \\ 78
        \\ 57
        \\ 45
        \\ 57
        \\ 76
        \\ 43
        \\ 43
        \\ 76
    ;
    const result = try solve_second_part(input, test_alloc);
    try std.testing.expectEqual(193050, result);
}
