const std = @import("std");
const allocator = std.heap.page_allocator;

pub fn solve_first_half(input: []const u8) !u64 {
    var nums = std.mem.splitScalar(u8, input, '\n');
    var final_ans: u64 = 0;
    while (nums.next()) |num| {
        std.debug.print("num: {s}\n", .{num});
        const clean_num = std.mem.trimEnd(u8, num, "\r");
        var biggest: u8 = 0;
        var biggest_second: u8 = 0;
        var biggest_location: u64 = 0;
        for (clean_num, 0..) |digit, i| {
            if (!std.ascii.isDigit(digit)) {
                // std.debug.print("culprit is {any}\n", .{digit});
                continue;
            }
            const value: u8 = digit - '0';
            if (value > biggest and i != clean_num.len - 1) {
                biggest = value;
                biggest_location = @intCast(i);
            }
        }
        // std.debug.print("biggest is {d} at {d}\n", .{ biggest, biggest_location });
        for (clean_num[biggest_location + 1 ..]) |digit| {
            // std.debug.print("digit {c} ", .{digit});
            const value: u8 = digit - '0';
            if (value > biggest_second) {
                biggest_second = value;
            }
        }
        const jolt = biggest * 10 + biggest_second;
        final_ans += jolt;
        std.debug.print("Biggest jolt is {d}\n\n", .{jolt});
    }
    return final_ans;
}

pub fn solve_second_half(input: []const u8) !u64 {
    var nums = std.mem.splitScalar(u8, input, '\n');
    var final_ans: u64 = 0;
    while (nums.next()) |num| {
        const clean_num = std.mem.trimEnd(u8, num, "\r");

        std.debug.print("num: {s} len: {d}\n", .{ clean_num, clean_num.len });

        // std.debug.print("biggest is {d} at {d}\n", .{ biggest, biggest_location });
        var biggest_twelve = [_]u8{0} ** 12;
        var biggest_locations = [_]usize{0} ** 13;
        var i: u8 = 0;
        while (i < 12) : (i += 1) {
            for (clean_num, 0..) |digit, j| {
                // std.debug.print("i: {d} j: {d} digit: {c} \n", .{ i, j, digit });
                if (!std.ascii.isDigit(digit)) {
                    // std.debug.print("culprit is {any}\n", .{digit});
                    continue;
                }
                const value: u8 = digit - '0';
                if (j <= biggest_locations[i] and i != 0) continue;
                if (clean_num.len - j < 12 - i) break;
                if (value > biggest_twelve[i] and (j > biggest_locations[i] or (i == 0 and j == 0))) {
                    biggest_twelve[i] = value;
                    biggest_locations[i + 1] = j;
                    std.debug.print("biggest is {d} at {d}\n", .{ biggest_twelve[i], biggest_locations[i + 1] });
                }
            }
        }
        var jolt: u64 = 0;
        for (biggest_twelve) |d| {
            // std.debug.print("d: {d}, ", .{d});
            jolt = jolt * 10 + d;
        }
        // std.debug.print("\n", .{});
        final_ans += jolt;
        std.debug.print("Biggest jolt is {d}\n\n", .{jolt});
    }
    return final_ans;
}

test "first half example" {
    const input = "987654321111111\n811111111111119\n234234234234278\n818181911112111";
    const res = try solve_first_half(input);
    try std.testing.expectEqual(357, res);
}

test "second half example" {
    const input = "987654321111111\n811111111111119\n234234234234278\n818181911112111";
    const res = try solve_second_half(input);
    try std.testing.expectEqual(3121910778619, res);
}
