# learn-zig/cp

A Zig code practice repository containing solutions to various problems.

## Repository Structure

```
cp/
├── build.zig           # Zig build script - configures module, executable, tests, and run steps
├── build.zig.zon       # Zig package configuration (name, version, dependencies, paths)
├── input.txt           # Input file read by the program
├── output.txt          # Output file written by the program
├── zig-out/            # Build output directory
└── src/
    ├── main.zig        # Entry point - reads input.txt, runs solve_second_half, writes output.txt
    ├── root.zig        # Root module with utility functions (add, printAnotherMessage) and tests
    ├── problem2_first_half.zig  # Problem 2 - first half solution with `solve()` function
    ├── problem2_second_half.zig # Problem 2 - second half solution with `solve()` function
    └── problem3.zig    # Problem 3 - first and second half solutions with `solve_first_half()` and `solve_second_half()`
```

## Build System

Uses Zig's build system (`build.zig`) with:
- One module (`cp`) exposing `root.zig`
- One executable (`cp`) built from `main.zig`
- Test executables for both module and executable root modules
- `zig build` - build the project
- `zig build run` - run the executable
- `zig build test` - run tests

## Dependencies

No external dependencies - pure Zig standard library only.