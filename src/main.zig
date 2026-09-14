const std = @import("std");
const Io = std.Io;
const ArrayList = std.ArrayList;
const allocator = std.heap.page_allocator;

const cp = @import("cp");

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var write_buf: [1024]u8 = undefined;

    var read_file = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
    defer read_file.close(io); // Passing 'io' context is mandatory for closing
    var file_reader = read_file.reader(io, &write_buf);

    const reader = &file_reader.interface;
    var final_ans: u64 = 0;

    while (reader.takeDelimiter(',') catch |err| switch (err) {
        else => return err, // Propagate any other actual errors
    }) |line| {
        // Use {s} to print the string slice cleanly
        var it = std.mem.splitScalar(u8, line, '-');
        var idx: u4 = 0;
        var lower_bound: u64 = 0;
        var upper_bound: u64 = 0;
        var lowest_half: u64 = 0;
        while (it.next()) |part| : (idx += 1) {
            // std.debug.print("Index: {}, Part: {s}\n", .{ idx, part });
            if (idx == 0) {
                if (part.len % 2 == 1) {
                    lowest_half = std.math.pow(u64, 10, @as(u64, @intCast(part.len)) / 2);
                    // std.debug.print("the lowest bound jing wei: {d} ", .{lowest_half});
                } else {
                    const len: u64 = @as(u64, @intCast(part.len)) / 2;
                    const slice = part[0..len];
                    lowest_half = std.fmt.parseInt(u64, slice, 10) catch |err| {
                        std.debug.print("Error: Cannot parse '{s}' as u64. Reason: {}\n", .{ part, err });
                        return err;
                    };
                    // std.debug.print("the lowest bound is {s} ", .{slice});
                }

                lower_bound = std.fmt.parseInt(u64, part, 10) catch |err| {
                    std.debug.print("Error: Cannot parse '{s}' as u64. Reason: {}\n", .{ part, err });
                    return err;
                };
            } else if (idx == 1) upper_bound = std.fmt.parseInt(u64, part, 10) catch |err| {
                std.debug.print("Error: Cannot parse '{s}' as u64. Reason: {}\n", .{ part, err });
                return err;
            };
        }
        std.debug.print("\nline: {s} length: {d}\n", .{ line, line.len });
        // std.debug.print("{d} {d} \n", .{ lower_bound, upper_bound });
        //while loop to solve the invalid ids
        var i: u16 = 0;
        while (true) : (i += 1) {
            var buf: [12]u8 = undefined;
            const str = try std.fmt.bufPrint(&buf, "{}", .{lowest_half});

            // Correct initialization for modern Zig
            var list: std.ArrayList(u8) = .empty;
            defer list.deinit(allocator);

            try list.appendSlice(allocator, str);
            try list.appendSlice(allocator, str);

            const combined_str = try list.toOwnedSlice(allocator);

            const ii = std.fmt.parseInt(u64, combined_str, 10) catch |err| {
                std.debug.print("Error: Cannot parse '{s}' as u64. Reason: {}\n", .{ combined_str, err });
                return err;
            };

            // std.debug.print("is invalid id({d}) bigger than upper bound({d})?\n", .{ ii, upper_bound });
            if (ii > upper_bound) break;
            lowest_half += 1;
            if (ii < lower_bound) continue;
            std.debug.print("invalid id is {d}, lowest half: {d}\n", .{ ii, lowest_half });

            final_ans += ii;
        }
    }

    var write_file = try std.Io.Dir.cwd().createFile(io, "output.txt", .{});
    defer write_file.close(io);
    var file_writer = write_file.writer(io, &write_buf);
    const writer = &file_writer.interface;
    try writer.print("Final sum: {d} \n", .{final_ans});

    try writer.flush();
}

test "simple test" {
    const gpa = std.testing.allocator;
    var list: std.ArrayList(i32) = .empty;
    defer list.deinit(gpa); // Try commenting this out and see if zig detects the memory leak!
    try list.append(gpa, 42);
    try std.testing.expectEqual(@as(i32, 42), list.pop());
}

test "fuzz example" {
    try std.testing.fuzz({}, testOne, .{});
}

fn testOne(context: void, smith: *std.testing.Smith) !void {
    _ = context;
    // Try passing `--fuzz` to `zig build test` and see if it manages to fail this test case!

    const gpa = std.testing.allocator;
    var list: std.ArrayList(u8) = .empty;
    defer list.deinit(gpa);
    while (!smith.eos()) switch (smith.value(enum { add_data, dup_data })) {
        .add_data => {
            const slice = try list.addManyAsSlice(gpa, smith.value(u4));
            smith.bytes(slice);
        },
        .dup_data => {
            if (list.items.len == 0) continue;
            if (list.items.len > std.math.maxInt(u64)) return error.SkipZigTest;
            const len = smith.valueRangeAtMost(u64, 1, @min(32, list.items.len));
            const off = smith.valueRangeAtMost(u64, 0, @intCast(list.items.len - len));
            try list.appendSlice(gpa, list.items[off..][0..len]);
            try std.testing.expectEqualSlices(
                u8,
                list.items[off..][0..len],
                list.items[list.items.len - len ..],
            );
        },
    };
}
