const std = @import("std");
const Allocator = std.mem.Allocator;

fn getIndex(c: u8) ?u8 {
    return switch (c) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => null,
    };
}

pub fn solve_first_part(input: []const u8) !u64 {
    var waypoint: i8 = 0;
    var total_dist: u64 = 0;
    for (input) |char| {
        const new_waypoint: i8 = @intCast(getIndex(char).?);
        const dist_travelled: u64 = @intCast(@mod(new_waypoint - waypoint, 6));
        waypoint = new_waypoint;

        if (dist_travelled == 0) {
            total_dist += 6;
        } else {
            total_dist += dist_travelled;
        }
    }
    return total_dist;
}

test "sample input 1" {
    const inputs = [_][]const u8{ "obbvb", "roygbv", "vbgyor", "vvvvvv" };
    const expected_ans: [4]u64 = .{ 16, 11, 30, 35 };
    var i: u8 = 0;
    while (i < 4) : (i += 1) {
        const ans = solve_first_part(inputs[i]);
        try std.testing.expectEqual(expected_ans[i], ans);
    }
}

pub fn solve_second_part(input: []const u8) !u64 {
    var char_count: [6]u64 = .{0} ** 6;
    for (input) |char| {
        const idx = getIndex(char).?;
        char_count[idx] += 1;
    }
    std.debug.print("\nInitial character counts: {any}\n", .{char_count});

    var total_dist: u64 = 0;
    var i: u8 = 0;
    var waypoint_pos: i8 = 0;
    var new_waypoint_pos: i8 = 0;

    while (i < 6) {
        const nwp_idx: usize = @intCast(new_waypoint_pos);
        std.debug.print(
            "\n--- Iteration {d} ---\n",
            .{i + 1},
        );
        std.debug.print(
            "Current waypoint: {d}\nCandidate waypoint: {d}\n",
            .{ waypoint_pos, new_waypoint_pos },
        );

        std.debug.print(
            "Character count at candidate: {d}\n",
            .{char_count[nwp_idx]},
        );

        if (char_count[nwp_idx] == 0) {
            std.debug.print("-> Skipping waypoint {d} (count is 0)\n", .{new_waypoint_pos});
            i += 1;
            new_waypoint_pos = @mod(new_waypoint_pos + 5, 6);
            std.debug.print(
                "Updated candidate waypoint: {d}\n",
                .{new_waypoint_pos},
            );

            continue;
        }

        var first_step: u64 = @intCast(@mod(new_waypoint_pos - waypoint_pos, 6));
        if (first_step == 0) first_step = 6;
        const next_step: u64 = (char_count[nwp_idx] - 1) * 6;
        std.debug.print("-> Processing waypoint {d}\n", .{new_waypoint_pos});
        std.debug.print("First step: {d}\n", .{first_step});
        std.debug.print("Remaining steps: {d}\n", .{next_step});
        total_dist += first_step + next_step;
        std.debug.print("Total distance: {d}\n", .{total_dist});
        char_count[nwp_idx] = 0;
        waypoint_pos = new_waypoint_pos;
        std.debug.print("Updated waypoint_pos: {d}\n", .{waypoint_pos});
        std.debug.print("Remaining character counts: {any}\n", .{char_count});
    }
    return total_dist;
}

test "sample input 2" {
    const input: []const u8 = "rybryb";
    const ans = try solve_second_part(input);
    try std.testing.expectEqual(32, ans);
}

test "more sample for part 2" {
    const inputs = [_][]const u8{ "vrvbvg", "groovyyoyo", "roygbvroygbvroygbv", "ygbvroygbvroygbvro" };
    const expected_ans: [4]u64 = .{ 33, 55, 103, 103 };
    var i: u8 = 0;
    while (i < 4) : (i += 1) {
        const ans = solve_second_part(inputs[i]);
        try std.testing.expectEqual(expected_ans[i], ans);
    }
}
