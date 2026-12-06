const std = @import("std");
const Io = std.Io;
const ArrayList = std.ArrayList;
// const allocator = std.heap.page_allocator;
const p2 = @import("problem2_second_half.zig");
const p3 = @import("problem3.zig");
const aoc_2026_p1 = @import("./advent-of-code2026//problem1.zig");
const aoc_2026_p2 = @import("./advent-of-code2026//problem2.zig");
const aoc_2026_p3 = @import("./advent-of-code2026///problem3.zig");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;
    var write_buf: [1024]u8 = undefined;

    var read_file = try std.Io.Dir.cwd().openFile(io, "input.txt", .{});
    defer read_file.close(io); // Passing 'io' context is mandatory for closing
    var file_reader = read_file.reader(io, &write_buf);

    const reader = &file_reader.interface;
    const file_content = try reader.allocRemaining(allocator, .unlimited);
    defer allocator.free(file_content);

    const final_ans: u64 = try aoc_2026_p3.solve_second_half(file_content, allocator, io);

    var write_file = try std.Io.Dir.cwd().createFile(io, "output.txt", .{});
    defer write_file.close(io);
    var file_writer = write_file.writer(io, &write_buf);
    const writer = &file_writer.interface;
    try writer.print("Final ans: {d} \n", .{final_ans});

    try writer.flush();
}
