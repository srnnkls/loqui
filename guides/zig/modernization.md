---
paths: "**/*.zig, **/build.zig, **/build.zig.zon"
---

# Zig: versions

The project's pin decides, and one release only. What you remember is mostly older than 0.16: the left column does not build there. `zig env` prints `.std_dir`; look a name up in it.

| Remembered | 0.16.0 |
| --- | --- |
| `pub fn main() !void` with I/O (builds) | `pub fn main(init: std.process.Init) !void`: `init.io`, `init.gpa`, `init.arena` |
| `std.io.getStdOut().writer()` | `std.Io.File.stdout().writerStreaming(io, &buffer)`, then `.interface` and `.flush()`; `std.io` is gone |
| `std.fs.cwd()`, `std.fs.File` | `std.Io.Dir.cwd()`, `std.Io.File`; every call takes `io`, `close(io)` too |
| `dir.makeDir`, `dir.makePath` | `dir.createDir(io, path, .default_dir)`, `dir.createDirPath(io, path)` |
| `file.readToEndAlloc(gpa, n)` | `dir.readFileAlloc(io, path, gpa, .limited(n + 1))` |
| `file.writeAll(bytes)` | `file.writeStreamingAll(io, bytes)`, or a writer |
| `std.io.fixedBufferStream`, `GenericWriter`, `AnyWriter`, `bufferedWriter` | `std.Io.Writer.fixed(&buffer)`, `std.Io.Reader.fixed(bytes)`, `*std.Io.Writer` |
| `list.writer(gpa)` | `var text: std.Io.Writer.Allocating = .init(gpa);`, then `text.writer` and `text.written()` |
| `std.time.timestamp()`, `milliTimestamp`, `Timer`, `Instant` | `std.Io.Clock.real.now(io).toSeconds()`; for a duration `std.Io.Timestamp.now(io, .awake)` and `start.untilNow(io, .awake)` |
| `std.Thread.sleep(ns)`, `std.time.sleep` | `try io.sleep(.fromMilliseconds(5), .awake)` |
| `std.Thread.Mutex`, `Condition`, `ResetEvent`, `WaitGroup`, `Pool` | `std.Io.Mutex`, `Io.Condition`, `Io.Event`, `Io.Group` |
| `std.process.argsAlloc`, `args`, `getEnvVarOwned`, `getEnvMap`, `std.posix.getenv` | `init.minimal.args.toSlice(arena)`, `init.environ_map.get("HOME")` |
| `std.process.Child.run(.{ … })`, `.init`, `env_map`, `.Exited` | `std.process.run(gpa, io, .{ .argv, .environ_map })`, `std.process.spawn(io, .{ … })`, `.exited` |
| `std.net` | `std.Io.net` |
| `std.crypto.random`, `std.rand` | `io.random(&bytes)`, `try io.randomSecure(&bytes)`, `std.Random`, from `std.Random.IoSource{ .io = io }` |
| `std.heap.GeneralPurposeAllocator(.{})` | `init.gpa`, or `std.heap.DebugAllocator(.{})` |
| `std.ArrayList(T).init(gpa)`, `.{}`, `list.append(x)` | `var list: std.ArrayList(T) = .empty;`, `list.append(gpa, x)`, `list.deinit(gpa)`; `std.array_list.Managed(T)` is deprecated |
| `std.AutoArrayHashMap(K, V).init(gpa)` | `std.array_hash_map.Auto(K, V)` with `.empty`; `std.AutoHashMap(K, V).init(gpa)` still builds |
| `std.BoundedArray(T, n)` | `std.ArrayList(T).initBuffer(&storage)` and `appendBounded` |
| `std.meta.intToEnum` | `std.enums.fromInt`, returns `null` |
| `std.mem.copy`, `copyForwards` (builds, deprecated) | `@memcpy`, `@memmove` |
| `std.mem.split`, `tokenize`, `trimLeft` | `splitScalar`, `splitSequence`, `tokenizeScalar`, `trimStart` |
| `std.mem.indexOf` (builds, deprecated) | `std.mem.find`, `findScalar` |
| `std.json.stringifyAlloc` | `std.json.Stringify.valueAlloc(gpa, value, .{})`, `{f}` with `std.json.fmt(value, .{})` |
| `format(self, comptime fmt, options, writer)` | `pub fn format(self: T, writer: *std.Io.Writer) std.Io.Writer.Error!void`, called by `{f}` |
| `@typeInfo(T).Struct` | `@typeInfo(T).@"struct"` |
| `@Type`, `usingnamespace`, `async`, `await`, `@fence`, `@setCold` | `@Struct`, `@Union`, `@Int`, `@Enum`; explicit names; `io.async`; an atomic operation; `@branchHint(.cold)` as the first statement |
| `addExecutable(.{ .root_source_file = … })` | `.root_module = b.createModule(.{ .root_source_file, .target, .optimize, .imports })`, for `addTest` too |

From 0.17 on:

| 0.16.0 | 0.17.1 |
| --- | --- |
| `[_]u8{0} ** n` | does not parse; `@splat(0)` builds on both |
| `for (info.fields) \|field\|` over `@typeInfo` | `info.field_names`, `info.field_types`, `info.field_attrs`; `info.decls` is `info.decl_names`; `std.meta.fields` is an error |
| `errdefer \|err\|` | gone |
| `@cImport` | gone; translate the header in the build |
| `std.meta.Int(.unsigned, 12)` | `@Int(.unsigned, 12)`, on both |
| `std.builtin` | an alias of `std.lang` |
| `.Debug`, `.ReleaseSafe`, `.ReleaseFast`, `.ReleaseSmall` | `.debug`, `.safe`, `.fast`, `.small`; `mode == .Debug` does not build |
| `@enumFromInt`, `@intFromEnum`, `@intFromFloat` | `@fromBackingInt`, `@backingInt`, `@trunc`; `zig fmt --check` refuses the old ones, and the integer must have the exact type |
| `if (b.args) \|args\| run.addArgs(args)`, `b.build_root` | `run.addPassthruArgs()`, `b.root` |
| `std.heap.stackFallback` | `std.heap.BufferFirstAllocator` |
