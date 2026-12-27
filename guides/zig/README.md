---
paths: "**/*.zig, **/build.zig.zon"
---

# Zig Style Guide

Put the four rules before everything else here, before the style of existing code and convenience. They hold for the code the task touches; name what breaks them elsewhere and leave it. Where one does not seem to fit, decide yourself, stay as close to it as the case allows, and say so in your report.

Read [versions](modernization.md) before the first line: most of the standard library you remember is gone. `zig version` names the release, `zig env` the directory of its library; read an API there. Read [async](async-io.md) before code that starts tasks, waits or serves requests. Check with `hk check --all`; without the zig package with `zig fmt --check --exclude zig-pkg .` and `zig build test --test-timeout 60s`, then also with `--release=safe`.

## 1. Model the domain in types and functions

- Give each id a type of its own. One that the program numbers is `const ParcelId = enum(u64) { _ };`, with `@enumFromInt` in its parser and `@intFromEnum` in its writer, which 0.17 renames; one that others hand out as text stays text, `struct { text: []const u8 }`, compared with `std.mem.eql`. `const ParcelId = u64` is an alias, and two of them mix. A quantity is a struct with one field.
- Put what decides into [a build module of its own](#the-check-of-a-core), its core. Features that work on the same states share one, and code that only passes data on has none.
- Call the function of a command where its arguments are parsed, without a union of commands.
- Call concrete types directly. Take a tagged union for a closed set, and a struct of function pointers only for a second implementation.
- Name functions, variables, fields and files in `snake_case`, and types, and functions that return one, in `PascalCase` with whole acronyms, `RequestID`. A unit comes last, `latency_ms`.

## 2. Make illegal states unrepresentable

- Write alternatives as a `union(enum)` whose variants carry exactly the data each state has, not booleans beside optionals. What every state has stands beside the union, `struct { id: ParcelId, state: State }`.
- Name every tag in a `switch` over your own union or enum. A plain `else` and `if (state == .queued)` hide a new one.
- Let a transition take the state by value and return the next one, or refuse with an error: the caller still has the old state. Only a refusal that changes the state, as a counted attempt does, or that carries data is a variant of a union.
- The copy shares its slices and lists: return the changed item alone, or change a `dupe`, not an item of the old state, and append to a new list.
- Build the new state first and assign it afterwards, `const next = start(parcel.stored); parcel.* = .{ .running = next };`. `parcel.* = .{ .running = start(parcel.stored) }` writes while it reads: a union panics, and a struct is wrong without a word. Use no `|*waiting|` after an assignment to its union.
- Every field is public. Say in the doc comment of a type whose fields depend on each other, or that proves an earlier step, which functions build it.
- Give a field a default only where leaving it out breaks nothing. A whole legal start value is a constant, `.init` or `.empty`.
- Write two modes as an enum, not as a `bool`. Take an options struct where two arguments of one type can be swapped.
- Store no fact twice.

```zig
pub const Stored = struct { id: ParcelId, code: PickupCode };

/// The code has matched, so the door may open: only `collect` makes one.
pub const Opening = struct { stored: Stored };

pub fn collect(stored: Stored, presented: PickupCode) error{WrongCode}!Opening {
    if (stored.code != presented) return error.WrongCode;
    return .{ .stored = stored };
}
```

## 3. Parse, don't validate

- Parse once, at the boundary, and return an error before you narrow, index, allocate or change state.
- Check input with `if` and an error, never with `assert` or `unreachable`. ReleaseFast takes both as true and drops the checks that follow. `assert` states what the code itself guarantees.
- Convert with the forms that return `null`: `std.math.cast(u16, n)`, `std.enums.fromInt(Kind, byte)`, `std.meta.stringToEnum(Kind, text)`. `@intCast` on input, and `@enumFromInt` into an enum of named tags, panic, or go on with garbage in ReleaseFast.
- Calculate with `std.math.add`, `sub` and `mul` where input can leave the range. Check `offset <= bytes.len`, then `length <= bytes.len - offset`, and slice afterwards.
- `std.fmt.parseInt` accepts `1_000` and `+5`: check the characters first where the format forbids them. `parseFloat` accepts `nan` and `1e999`, `std.json` the second and the string `"nan"`: refuse with `!std.math.isFinite(x)`.
- Read a file that only this program writes straight into the domain's types: `std.json` knows ids and unions and refuses an unknown or a missing key.
- Read what others write into one record of primitives with `.ignore_unknown_fields = true`, and convert it. A key that may be missing needs `= null`; `?T` alone is `error.MissingField`. Strings point into the input unless you pass `.allocate = .alloc_always`.
- Read a list from others as `[]std.json.Value`, convert each entry with `std.json.parseFromValueLeaky`, and report the one that does not parse: one wrong entry refuses a whole `[]Row`.
- Encode field by field with a byte order, `writer.writeInt(u16, n, .big)`, never a struct's memory.
- Give every read, queue, retry loop and batch a constant limit, check it before you allocate, and return an error at it. `readFileAlloc` and `allocRemaining` refuse exactly `n` bytes at `.limited(n)`: pass `size_max + 1`.

## 4. Functional core, imperative shell

- Hand a decision every value it needs, the current time, random values and bytes read included. It returns what to do, or what else it needs.
- Let a core import only other cores and take data and allocators only: no `std.Io`, reader or function pointer, and a `*std.Io.Writer` only in `format` and in an encoder. [A build for `wasm32-freestanding`](#the-check-of-a-core) finds hidden I/O, such as `std.debug.print`.
- Let the shell branch only on what the core returned, on whether its own I/O failed, and on `--dry-run` or the user's answer to a plan. The default and limits of a setting are decisions too.
- Make every decision that could call a write off before the write. Writes that belong together come out as one value; a `--dry-run` prints it.
- What was read can change before the write, after any call that takes `io` too. Hold a lock from the read to the write on a file of its own, `dir.createFile(io, "lock", .{ .truncate = false, .lock = .exclusive })`: a replacement takes the lock on the data file away. Try again on `error.FileNotFound`, which macOS returns at random when two processes create it. Never hold it while another program runs: read again under it afterwards.
- Create a file that must not replace another with `createFileAtomic(io, path, .{})` and `atomic.link(io)`, and match `error.PathAlreadyExists` instead of asking first.
- Validate and reserve first, then change state without a fallible call: `try list.ensureUnusedCapacity(gpa, 1)`, then `errdefer comptime unreachable;`, after which the compiler refuses a `try`, then `appendAssumeCapacity`. `errdefer` releases resources; it undoes no write.
- Where attempts are counted or something else arrives meanwhile, write [a core that waits](async-io.md#a-core-that-waits).

## Errors

- Write an explicit error set on the public functions of a core, never `anyerror`; the shell lets `!T` infer.
- Catch the one failure you expect: `open(…) catch |err| switch (err) { error.FileNotFound => null, else => |e| return e }`. Never write `catch {}`, `catch unreachable` or a default in place of a failure; only a `cancel` in a `defer` and the write of a problem may drop one: when nobody reads standard error, the work goes on.
- Name the operation and the path where the error is reported, once: `std.log.err("read {s}: {t}", .{ path, err })` in `main`. A test that reaches `std.log.err` fails, so below `main` write problems to a `*std.Io.Writer` of the caller.
- `error.ReadFailed` and `error.WriteFailed` hide the cause in the `.err` field of the file's reader or writer. An error carries no data: let the loop that knows the line report it. A problem that is only printed is a text beside its id, not an enum. Fill a `*Diagnostics` of the caller only where the parser itself walks the text.

## Memory

- Say in the doc comment what is borrowed and what is taken over, who frees the result, and which call invalidates it.
- Write `errdefer` right after each acquisition in a constructor. In the body of a loop it covers one turn only: free `all[0..built]` in one `errdefer` before the loop.
- End `deinit` with `self.* = undefined`, and call it once. An assignment moves a value that owns memory: use the old one no more.
- Keep no pointer or slice into a container that can grow or lose elements: keep an id that is never used again.
- Store an `arena`, not its `arena.allocator()`, which points at the arena it was called on. Build a value that has to point into itself, a buffer beside its writer, in place: `fn init(self: *Log) void`.
- Use an arena only where everything in it dies together.
- A `std.StringHashMap` keeps your slice as its key: copy the key, and free it on removal.

## Input and output

- Write to stdout with `writerStreaming(io, &buffer)`: `writer` starts at position 0 and overwrites the file it is redirected into. In a file you open yourself both start at 0; to append write `var out = file.writer(io, &buffer); try out.seekTo(try file.length(io));`.
- Pass `&file_writer.interface` on, never a copy of it: the copy builds and crashes.
- Flush before you report success, and return its error. Call `file.sync(io)` where the data must be on the disk. End quietly on `error.BrokenPipe`.
- Replace a file with `dir.createFileAtomic(io, path, .{ .replace = true })`: write, flush, `atomic.replace(io)`, with `defer atomic.deinit(io)`. For a file that others made, first resolve a link with `dir.realPathFile` and call `atomic.file.setPermissions(io, stat.permissions)`: the option `.permissions` loses what the umask takes.
- Copy a file with `reader.interface.streamExact64(&writer.interface, try source.length(io))`. On a full disk, macOS lets `streamRemaining` and 0.16's `dir.copyFile` store nothing and succeed.
- Read lines with `while (try reader.takeDelimiter('\n')) |line|`; `takeDelimiterExclusive` never passes the delimiter. Copy a line before you read on. One longer than the buffer is `error.StreamTooLong`.
- `openFile` follows `..` and takes an absolute path, whatever the directory. Walk a name from outside with `std.Io.Dir.path.componentIterator` and refuse both.
- `std.process.run` returns a failed command as a result: compare `term` with `.{ .exited = 0 }`, and set `stdout_limit`, `stderr_limit` and `timeout`: by default nothing is limited. Its timeout [does not end](async-io.md#programs) a program that ignores TERM.
- `{}` prints the fields of a type that has a `format` method; `{f}` calls the method. Print no value that holds a secret.
- A hash map has no order: sort, or take `std.array_hash_map` and `orderedRemove`.
- Draw tokens and keys with `try io.randomSecure(&bytes)`, and compare one that a stranger can time with `std.crypto.timing_safe.eql`, which takes arrays.

## Build and comptime

- Ship ReleaseSafe, `zig build --release=safe`, and leave `standardOptimizeOption(.{})` without a preferred mode, which removes `-Doptimize`. Take another mode only for a measured need.
- Pin the compiler in the project's `mise.toml`: `minimum_zig_version` refuses nothing.
- Take a type parameter only for a real family, `comptime T: type, items: []const T`, and refuse a wrong one with `@compileError`. `anytype` is for tuples and an adapter's reflection.

## Tests

- Give each module its own `b.addTest(.{ .root_module = parcel })` and run it in the `test` step: a test root runs no test of a module it imports by name. Inside a module name every file with tests in its root, `test { _ = @import("parcel.zig"); }`: one that nothing uses is not tested. What nothing calls is not even type-checked, so call each function, generic ones for each shape.
- Test the branches of a decision and both sides of each limit as rows of one table. Write the expected value out, for an encoder its bytes.
- Use `std.testing.allocator`, `std.testing.io`, `std.testing.tmpDir(.{})` and `std.testing`'s checks, not `assert`. Fail each allocation of a function that frees on its error path with `std.testing.checkAllAllocationFailures`.
- Test adapters with `std.testing.Reader`, which returns its input in the fragments you name, `std.Io.failing` and `std.Io.Writer.fixed(&buffer)`.
- Fuzz parsers with `std.testing.fuzz` and keep the inputs that failed in its `corpus`. Keep a file of every released format and read it with `@embedFile`.
- Write nothing to stdout in a test: `zig build test` hangs until `--test-timeout` ends it.
- Test the shell with real files and programs. Write a fake only for what a test cannot run, and let it fail when an effect stays undone.
- Run git in an environment made from nothing, passed on as `.environ_map = &environ` with `.cwd = .{ .dir = tmp.dir }`: a hook's `GIT_DIR` wins over the folder.

```zig
fn git_environ(gpa: std.mem.Allocator) !std.process.Environ.Map {
    var environ: std.process.Environ.Map = .init(gpa);
    errdefer environ.deinit();
    for ([_][2][]const u8{
        .{ "PATH", std.testing.environ.getPosix("PATH") orelse "/usr/bin:/bin" },
        .{ "GIT_CONFIG_GLOBAL", "/dev/null" },
        .{ "GIT_CONFIG_NOSYSTEM", "1" },
        .{ "GIT_AUTHOR_NAME", "Test" },
        .{ "GIT_AUTHOR_EMAIL", "test@example.invalid" },
        .{ "GIT_AUTHOR_DATE", "2026-01-01T00:00:00Z" },
        .{ "GIT_COMMITTER_NAME", "Test" },
        .{ "GIT_COMMITTER_EMAIL", "test@example.invalid" },
        .{ "GIT_COMMITTER_DATE", "2026-01-01T00:00:00Z" },
    }) |pair| try environ.put(pair[0], pair[1]);
    return environ;
}
```

## The check of a core

A core lies in a folder of its own, `src/parcel/root.zig`, so that an import by path cannot reach an adapter, and names only other cores in `.imports`. In `build.zig`, below the modules:

```zig
const freestanding = b.resolveTargetQuery(.{ .cpu_arch = .wasm32, .os_tag = .freestanding });
for ([_][]const u8{"parcel"}, [_]*std.Build.Module{parcel}) |name, core| {
    test_step.dependOn(&b.addRunArtifact(b.addTest(.{ .root_module = core })).step);
    const check = b.addObject(.{ .name = name, .root_module = b.createModule(.{
        .root_source_file = b.path("src/check.zig"),
        .target = freestanding,
        .imports = &.{.{ .name = "core", .module = core }},
    }) });
    test_step.dependOn(&check.step);
}
```

One `src/check.zig` serves every core. It names each public declaration, since the compiler skips what nothing uses. It misses a `var` at file level, a generic function, and what no public declaration names; `-freference-trace=20` shows the line of the core. On 0.17 `info.decls` is `info.decl_names`, and `function.params` is `function.param_types`, a list of types.

```zig
const std = @import("std");
const core = @import("core");

comptime {
    @setEvalBranchQuota(100_000);
    analyze(core, &.{});
}

fn analyze(comptime T: type, comptime above: []const type) void {
    for (above) |seen| if (seen == T) return;
    switch (@typeInfo(T)) {
        inline .@"struct", .@"enum", .@"union", .@"opaque" => |info| for (info.decls) |decl| {
            const value = &@field(T, decl.name);
            switch (@typeInfo(@TypeOf(value.*))) {
                .type => analyze(value.*, above ++ .{T}),
                .@"fn" => |function| for (function.params) |param| {
                    if (param.type == std.Io) @compileError(decl.name ++ " takes a std.Io");
                },
                else => {},
            }
        },
        else => {},
    }
}
```
