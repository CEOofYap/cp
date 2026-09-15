const std = @import("std");
const allocator = std.heap.page_allocator;

pub fn solve_first_half(input: []const u8) !u64 {
    var nums = std.mem.splitScalar(u8, input, '\n');
    while (nums.next()) |num| {
        std.debug.print("num: {s}\n", .{num});
    }
}

test "first half example" {
    const input = "987654321111111\n811111111111119\n234234234234278\n818181911112111";
    const res = try solve_first_half(input);
    try std.testing.expectEqual(357, res);
}
