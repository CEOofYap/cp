const std = @import("std");
const Allocator = std.mem.Allocator;
const test_alc = std.testing.allocator;
const expectEqual = std.testing.expectEqual;
const test_io = std.testing.io;

pub fn solve_first_half(inputs: []const u8, alloc: Allocator, io: std.Io) !u64 {
    const start = std.Io.Clock.awake.now(io);

    var it = std.mem.splitScalar(u8, inputs, '\n');
    var tree_map: std.ArrayList([]const u8) = .empty;
    defer tree_map.deinit(alloc);
    while (it.next()) |line| {
        const trimmed = std.mem.trim(u8, line, " \t\r");
        try tree_map.append(alloc, trimmed);
    }
    for (tree_map.items) |line| {
        std.debug.print("{s}\n", .{line});
    }
    std.debug.print("\n", .{});
    var total: u64 = 0;
    const max_size = tree_map.items.len;
    for (tree_map.items, 0..) |row, row_num| {
        var i: usize = 0;
        while (i < max_size - 1) : (i += 1) {
            if (row[i] != '#') continue;
            var j: usize = i + 1;
            while (j < max_size) : (j += 1) {
                if (row[j] != '#') continue;
                const len = j - i;
                // check if bottom 2 corner is out of bound
                if (row_num + len >= max_size) continue;
                // check if a square with corner is found
                if (tree_map.items[row_num + len][i] == '#' and tree_map.items[row_num + len][j] == '#') total += 1;
            }
        }
    }
    const elapsed = start.untilNow(io, .awake);
    std.debug.print(
        "Time taken: {d} ns ({d:.3} ms)\n\n",
        .{
            elapsed.toNanoseconds(),
            @as(f64, @floatFromInt(elapsed.toNanoseconds())) / 1_000_000.0,
        },
    );
    return total;
}

test "only 1 square" {
    const inputs = [_][]const u8{
        \\ #...#
        \\ .....
        \\ .....
        \\ .....
        \\ #...#
        ,
        \\ .#..#
        \\ .....
        \\ .....
        \\ .#..#
        \\ .....
        ,
        \\ #.###
        \\ .##.#
        \\ ##.##
        \\ .#.#.
        \\ .##.#
    };
    for (inputs) |question| {
        const ans: u64 = try solve_first_half(question, test_alc, test_io);
        try expectEqual(1, ans);
    }
}

test "only 2 square" {
    const inputs = [_][]const u8{
        \\ #..#
        \\ .##.
        \\ .##.
        \\ #..#
        ,
        \\ #...#
        \\ .....
        \\ ..#.#
        \\ .....
        \\ #.#.#
        ,
        \\ #...#..
        \\ .......
        \\ ..#...#
        \\ .......
        \\ #...#..
        \\ .......
        \\ ..#...#
        ,
        \\ .##..
        \\ .##.#
        \\ .....
        \\ #.##.
        \\ ..##.
    };
    for (inputs) |question| {
        const ans: u64 = try solve_first_half(question, test_alc, test_io);
        try expectEqual(2, ans);
    }
}

test "5 square" {
    const input =
        \\ #.#.#
        \\ .....
        \\ #.#.#
        \\ .....
        \\ #.#.#
    ;
    const ans: u64 = try solve_first_half(input, test_alc, test_io);
    try expectEqual(5, ans);
}

test "30 square" {
    const input =
        \\ #####
        \\ #####
        \\ #####
        \\ #####
        \\ #####
    ;
    const ans: u64 = try solve_first_half(input, test_alc, test_io);
    try expectEqual(30, ans);
}

pub fn solve_second_half(inputs: []const u8, alloc: Allocator, io: std.Io) !u64 {
    const start = std.Io.Clock.awake.now(io);

    var it = std.mem.splitScalar(u8, inputs, '\n');
    var tree_map: std.ArrayList([]const u8) = .empty;
    defer tree_map.deinit(alloc);
    while (it.next()) |line| {
        const trimmed = std.mem.trim(u8, line, " \t\r");
        try tree_map.append(alloc, trimmed);
    }

    for (tree_map.items) |line| {
        std.debug.print("{s}\n", .{line});
    }

    var total: u64 = 0;
    const max_size = tree_map.items.len;
    for (tree_map.items, 0..) |row, row_num| {
        for (row, 0..) |cell, col_num| {
            if (cell != '#') continue;
            var i: usize = row_num;
            while (i < max_size) : (i += 1) {
                var j: usize = col_num + 1;
                while (j < max_size) : (j += 1) {
                    if (tree_map.items[i][j] != '#') continue;
                    const height = i - row_num;
                    const width = j - col_num;
                    // check if sidelength greater than the square map itself
                    if (width * width + height * height > max_size * max_size) continue;
                    // check leftmost corner
                    if (row_num + width >= max_size or col_num < height) continue;
                    //check most bottom corner
                    // dont need to check col cuz it's always between j and col_num. (col_num - height + width)
                    if (row_num + width + height >= max_size) continue;
                    if (tree_map.items[row_num + width][col_num - height] == '#' and tree_map.items[row_num + width + height][col_num - height + width] == '#') total += 1;
                }
            }
        }
    }

    const elapsed = start.untilNow(io, .awake);
    std.debug.print(
        "Time taken: {d} ns ({d:.3} ms)\nFound {d} squares\n\n",
        .{
            elapsed.toNanoseconds(),
            @as(f64, @floatFromInt(elapsed.toNanoseconds())) / 1_000_000.0,
            total,
        },
    );

    return total;
}

test "second part one square" {
    const inputs = [_][]const u8{
        \\ #...#
        \\ .....
        \\ .....
        \\ .....
        \\ #...#
        ,
        \\ .#...
        \\ ....#
        \\ .....
        \\ #....
        \\ ...#.
        ,
        \\ ..#..
        \\ .....
        \\ #...#
        \\ .....
        \\ ..#..
        ,
        \\ ....#..
        \\ .......
        \\ #......
        \\ .......
        \\ ......#
        \\ .......
        \\ ..#....
    };
    for (inputs) |question| {
        const ans: u64 = try solve_second_half(question, test_alc, test_io);
        try expectEqual(1, ans);
    }
}

test "second part 6 square" {
    const inputs = [_][]const u8{
        \\ #..#..#
        \\ .......
        \\ .......
        \\ #..#..#
        \\ .......
        \\ .......
        \\ #..#..#
        ,
        \\ ..#....
        \\ ....#..
        \\ .#....#
        \\ ...#...
        \\ #....#.
        \\ ..#....
        \\ ....#..
    };
    for (inputs) |question| {
        const ans: u64 = try solve_second_half(question, test_alc, test_io);
        try expectEqual(6, ans);
    }
}

test "second part 5 square" {
    const input =
        \\ #.###
        \\ .##.#
        \\ ##.##
        \\ .#.#.
        \\ .##.#
    ;
    const ans: u64 = try solve_second_half(input, test_alc, test_io);
    try expectEqual(5, ans);
}

test "second part 196 square" {
    const input =
        \\ #######
        \\ #######
        \\ #######
        \\ #######
        \\ #######
        \\ #######
        \\ #######
    ;
    const ans: u64 = try solve_second_half(input, test_alc, test_io);
    try expectEqual(196, ans);
}
