const std = @import("std");
const expect = std.testing.expect;

// 1. Extract core logic into a pure function
pub fn solve(input: []const u8) !u64 {
    var final_ans: u64 = 0;

    // Split by comma instead of using a file reader for the logic
    var line_it = std.mem.splitScalar(u8, input, ',');

    while (line_it.next()) |line| {
        if (line.len == 0) continue; // Handle trailing commas safely

        var range_it = std.mem.splitScalar(u8, line, '-');
        var idx: u4 = 0;
        var lower_bound: u64 = 0;
        var upper_bound: u64 = 0;
        var lowest_half: u64 = 0;

        while (range_it.next()) |part| : (idx += 1) {
            if (idx == 0) {
                if (part.len % 2 == 1) {
                    lowest_half = std.math.pow(u64, 10, @as(u64, @intCast(part.len)) / 2);
                } else {
                    const len: u64 = @as(u64, @intCast(part.len)) / 2;
                    const slice = part[0..len];
                    lowest_half = std.fmt.parseInt(u64, slice, 10) catch |err| {
                        std.debug.print("Error parsing slice '{s}': {}\n", .{ slice, err });
                        return err;
                    };
                }

                lower_bound = std.fmt.parseInt(u64, part, 10) catch |err| {
                    std.debug.print("Error parsing lower_bound '{s}': {}\n", .{ part, err });
                    return err;
                };
            } else if (idx == 1) {
                upper_bound = std.fmt.parseInt(u64, part, 10) catch |err| {
                    std.debug.print("Error parsing upper_bound '{s}': {}\n", .{ part, err });
                    return err;
                };
            }
        }

        // Inner loop to find invalid IDs
        var i: u16 = 0;
        var current_lowest = lowest_half; // Use a local copy to avoid mutating outer state unexpectedly

        while (true) : (i += 1) {
            // MAX u64 is 20 digits. Doubled is 40 digits. 64 is a safe fixed buffer size.
            var buf: [64]u8 = undefined;
            const str1 = try std.fmt.bufPrint(&buf, "{}", .{current_lowest});
            const str2 = try std.fmt.bufPrint(buf[str1.len..], "{}", .{current_lowest});
            const combined_str = buf[0 .. str1.len + str2.len];

            const ii = std.fmt.parseInt(u64, combined_str, 10) catch |err| {
                std.debug.print("Error parsing combined '{s}': {}\n", .{ combined_str, err });
                return err;
            };

            if (ii > upper_bound) break;
            current_lowest += 1;
            if (ii < lower_bound) continue;

            // std.debug.print("invalid id is {d}, lowest half: {d}\n", .{ ii, current_lowest - 1 });
            final_ans += ii;
        }
    }

    return final_ans;
}

test "example input" {
    const input: []const u8 = "11-22,95-115,998-1012,1188511880-1188511890,222220-222224,1698522-1698528,446443-446449,38593856-38593862,565653-565659,824824821-824824827,2121212118-2121212124";
    const res = try solve(input);
    try std.testing.expectEqual(@as(u64, 1227775554), res);
}
