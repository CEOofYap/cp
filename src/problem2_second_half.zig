const std = @import("std");
const expect = std.testing.expect;
const allocator = std.heap.page_allocator;

// pub fn main(init: std.process.Init) !void {
//     const io = init.io;

//     var write_buf: [1024]u8 = undefined;

//     var read_file = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
//     defer read_file.close(io); // Passing 'io' context is mandatory for closing
//     var file_reader = read_file.reader(io, &write_buf);

//     const reader = &file_reader.interface;
//     const file_content = try reader.allocRemaining(allocator, .unlimited);
//     defer allocator.free(file_content);

//     const final_ans: u64 = try p2.solve(file_content);

//     var write_file = try std.Io.Dir.cwd().createFile(io, "output.txt", .{});
//     defer write_file.close(io);
//     var file_writer = write_file.writer(io, &write_buf);
//     const writer = &file_writer.interface;
//     try writer.print("Final sum: {d} \n", .{final_ans});

//     try writer.flush();
// }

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
        var total_len: u16 = undefined;
        var set = std.AutoHashMap(u64, void).init(allocator);
        defer set.deinit();

        while (range_it.next()) |part| : (idx += 1) {
            if (idx == 0) {
                lower_bound = std.fmt.parseInt(u64, part, 10) catch |err| {
                    std.debug.print("Error parsing lower_bound '{s}': {}\n", .{ part, err });
                    return err;
                };
            } else if (idx == 1) {
                upper_bound = std.fmt.parseInt(u64, part, 10) catch |err| {
                    std.debug.print("Error parsing upper_bound '{s}': {}\n", .{ part, err });
                    return err;
                };
                total_len = @as(u16, @intCast(part.len));
            }
        }
        std.debug.print("\nRange {d}-{d}\n", .{ lower_bound, upper_bound });
        // Inner loop to find invalid IDs
        var repeat_times: u16 = total_len;
        var i: u64 = 1;
        while (repeat_times > 1) {
            var invalid: u64 = 0;
            // while loop to create invalid num
            var j = repeat_times;
            const n_len = std.math.log10(i) + 1;
            // std.debug.print("repeating ({d}) {d} times, ", .{ i, j });
            while (j > 0) : (j -= 1) {
                invalid += i * std.math.pow(u64, 10, (j - 1) * n_len);
            }
            if (invalid <= upper_bound and invalid >= lower_bound and !set.contains(invalid)) {
                final_ans += invalid;
                try set.put(invalid, {});
                std.debug.print("invalid is {d}\n", .{invalid});
            }
            if (invalid > upper_bound) {
                repeat_times -= 1;
            } else {
                i += 1;
            }
        }
    }
    return final_ans;
}

test "example input" {
    const input: []const u8 = "11-22,95-115,998-1012,1188511880-1188511890,222220-222224,1698522-1698528,446443-446449,38593856-38593862,565653-565659,824824821-824824827,2121212118-2121212124";
    const res = try solve(input);
    try std.testing.expectEqual(@as(u64, 4174379265), res);
}
