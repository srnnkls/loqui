# Sources of the Zig Rules

Look here when a rule is in doubt or about to change; writing Zig does not need this page. Every line of the pages has a row, named by its opening words. A line without a published source says what it rests on. A probe ran with Zig 0.16.0 on macOS, most also with 0.17.1.

- `langref` is the language reference of 0.17.1 under the heading named, `langref 0.16` that of 0.16.0, `notes` the release notes of the version, `devlog` the development log with its date, `guide` the build system guide, all on https://ziglang.org.
- `std/` is a file below `lib/std` of 0.16.0 with the declaration quoted, `init/` the template of `zig init`, `post` is Andrew Kelley's text on async I/O.
- Other names are resolved in [the last section](#names-of-the-sources); a number behind one is the line at that revision.

## Where the sources differ

| Source | Says | The pages |
| --- | --- | --- |
| `langref`, Names; ghostty, bun, h3 | functions in `camelCase`, `RequestId` | `snake_case` for functions, `RequestID`, as tiger-style has it |
| zwanzig, lightpanda | `MyType.zig` for a file that is a struct | every file in `snake_case` |
| mk-constant | a flat struct with a tag | a union: here the states do not lie in one large array |
| quic-conn, vsr, h3-conn | a transition writes through a pointer | it returns the next state |
| hashimoto-patterns | a build option picks the implementation | a tagged union, or a struct of function pointers for a second one |
| roc | `unreachable` in release builds for what the code guarantees | `@panic`, where it has to stop in every mode |
| tb-static, More concretely | cast bytes into an `extern` struct | field by field with a byte order |
| ghostty-snapshot | read a damaged snapshot as far as it goes | an error, or a report of the entry |
| quic, Design | no allocator in a core either | an allocator is data's memory and allowed |
| std-tls | a handshake that pulls through a reader | the bytes come in as arguments |
| mk-error-codes | details through a diagnostic sink | only where the parser itself walks the text |
| `post`, Example 6 | `defer a.cancel(io) catch {}` | the same, and only there |
| native:65, `init/src/main.zig` | stdout through `writer` | `writerStreaming`: the other overwrites a redirected file |
| native:185, `notes 0.15.1` | a loop over `takeDelimiterExclusive` | `takeDelimiter`: that loop never ends on 0.16 |
| cro-asserts | ship ReleaseFast | ReleaseSafe |
| vsr | time as a count of ticks | the time as an argument |

## README.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Put the four rules before everything else | buzz:125, Style | Keep patches minimal and localized. |
| Read [versions] before the first line: most | quic-zig:25, Checking the Zig stdlib; h3:29, Gates; native:15, opening; 3 more | Never answer a stdlib question from memory or from an older habit |

### 1. Model the domain in types and functions

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Give each id a type of its | mk-index:102; mk-index:49; kelley-dod, indexes instead of pointers; 4 more | is a way to spell "`u32`, but a distinct type |
| Put what decides into [a build module | ghostty-compress:60, Benchmarking; fcis, description; `init/build.zig`; 2 more | keep codecs dependent only on `std` so a standalone harness can build them directly |
| Call the function of a command where | probe: a union of commands names each one in the type, in its parser and in the branch that runs it | |
| Call concrete types directly. Take a tagged | tiger-style:91, Safety; bvisor:172, Zig Guidelines; drift:35, Code Patterns; 2 more | Use **only a minimum of excellent abstractions** but only if they make the best sense of the domain. |
| Name functions, variables, fields and files in | tiger-style:278, Naming Things; tiger-style:287, Naming Things; tiger-style:291, Naming Things; 1 more | Use `snake_case` for function, variable, and file names. |

### 2. Make illegal states unrepresentable

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write alternatives as a `union(enum)` whose variants | king-parse:235, Parsing, not validating, in practice; quic:139, Style; quic:140, Style; 2 more | Use a data structure that makes illegal states unrepresentable. |
| Name every tag in a `switch` over | hashimoto-subset, The Case for Union Subsets; ghostty-c:99, Enums From C; mk-matching:76; 1 more | when there is a catch-all case, the compiler can't error if I add a new action |
| Let a transition take the state by | mk-error-codes:96; langref, Error Set Type | the symbolic name is all you get out of the error value |
| The copy shares its slices and lists | probe: a transition that marks an item changes the old state, and one that appends frees the old list | |
| Build the new state first and assign | langref, Result Locations | Zig desugars the assignment `foo = .{ .a = x, .b = y }` to the two statements `foo.a = x; foo.b = y;` |
| Every field is public. Say in the | mk-index:103; mk-aphorisms:65; king-names:170, Newtypes as tokens; 1 more | Zig just doesn't provide language-enforced encapsulation mechanisms. |
| Give a field a default only where | tiger-style:226, Safety; langref, Faulty Default Field Values; `notes 0.14.0`, Decl Literals; 1 more | Explicitly pass options to library functions at the call site, instead of relying on the defaults |
| Write two modes as an enum, not | tiger-style:350, Naming Things; mk-pub:37; `std/Io.zig`, `CancelProtection`; 1 more | A function taking two `u64` must use an options struct. |
| Store no fact twice. | tiger-style:374, Cache Invalidation; `notes 0.14.0`, Embracing "Unmanaged"-Style Containers; hashimoto-leak, The Bug | Don't duplicate variables or take aliases to them. This will reduce the probability that state gets out of sync. |

### 3. Parse, don't validate

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Parse once, at the boundary, and return | king-parse:203, The danger of validation; mk-zig-rust:97 | Late-discovered errors in an input stream will result in some portion of invalid input having been processed |
| Check input with `if` and an error | tiger-style:104, Safety; tiger-style:123, Safety; h3:91, Policies; 3 more | Unlike operating errors, which are expected and which must be handled, assertion failures are unexpected. |
| Convert with the forms that return `null` | ghostty-c:86, Enums From C; `std/math.zig`, `cast`; `std/meta.zig`, `stringToEnum`; 2 more | every enum value that comes from C must be checked in every build mode |
| Calculate with `std.math.add`, `sub` and `mul` where | h3-review:101, Checklist; quic:92, Design; langref, Standard Library Math Functions; 1 more | Check that a peer-supplied length is validated before it is used to slice |
| `std.fmt.parseInt` accepts `1_000` and `+5`: check the | `std/fmt.zig`, `parseInt` | Ignores '_' character in `buf`. |
| Read a file that only this program | probe: `std.json` writes and reads `union(enum)` and `enum(u64) { _ }`, and refuses an unknown or missing key | |
| Read what others write into one record | `std/json/static.zig`, `ParseOptions` | If false, finding an unknown field returns `error.UnknownField`. |
| Read a list from others as `[]std.json.Value` | probe: a missing price in one entry refuses the whole `[]Row` | |
| Encode field by field with a byte | tiger-style:102, Safety; quic:137, Style; mk-index:47; 1 more | Use explicitly-sized types like `u32` for everything, avoid architecture-specific `usize`. |
| Give every read, queue, retry loop and | tiger-style:97, Safety; h3:98, Policies; `std/Io/Dir.zig`, `readFileAlloc` | all loops and all queues must have a fixed upper bound |

### 4. Functional core, imperative shell

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Hand a decision every value it needs | mk-zig-rust:104; tb-time, The Time Is Now; h3:84, Policies; 2 more | _All_ inputs are passed in explicitly, there's no ambient influences from the environment. |
| Let a core import only other cores | h3:79, Policies; h3-review:90, Checklist; ghostty-compress:26, Testing; 1 more | **No I/O types in the seam.** No `std.Io`, `std.posix`, `std.os`, `std.net`, `std.fs` under `src/`, lint-enforced. |
| Let the shell branch only on what | fcis, description; tiger-style:170, Safety; `notes 0.16.0`, Environment Variables and Process Arguments Become Non-Global | It also leads to an imperative shell with few conditionals |
| Make every decision that could call a | fcis, description | all based on values produced by the functional core |
| What was read can change before the | tiger-style:420, Cache Invalidation; mk-mutexes:11; `std/Io/Dir.zig`, `CreateFileOptions` | reduce the probability of a POCPOU (place-of-check to place-of-use) |
| Create a file that must not replace | `std/Io/File/Atomic.zig`, `link` | probe: the second `link` returns `error.PathAlreadyExists` |
| Validate and reserve first, then change state | mk-reserve:137; mk-reserve:204; quic:130, Style; 2 more | First, _reserve_ enough memory for operation, without applying any changes to the data structure |
| Where attempts are counted or something else | h3-design:86, The seam | a PTO that fires after a real second is a test nobody runs |

### Errors

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write an explicit error set on the | mk-convergence:106; mk-types:213; drift:27, Zig Conventions; 2 more | public API doesn't leak any extra surprise error conditions |
| Catch the one failure you expect: `open(…)` | mk-minimize:398; tiger-style:213, Safety; guillotine:77, Zero Tolerance; 2 more | very often I want to discharge just a single error from the error set |
| Name the operation and the path where | mk-context:92; mk-threaded:111; `notes 0.15.1`, New Formatted Printing Specifiers; 1 more | the error message is logged, even if the error is subsequently handled |
| `error.ReadFailed` and `error.WriteFailed` hide the cause in | mk-context:92; mk-threaded:111; `notes 0.15.1`, New Formatted Printing Specifiers; 1 more | the error message is logged, even if the error is subsequently handled |

### Memory

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Say in the doc comment what is | langref, Lifetime and Ownership; bun:145, `bun.path`; quic-conn:2385, `Datagram.next`; 1 more | the documentation for the function should explain who \"owns\" the pointer. |
| Write `errdefer` right after each acquisition in | lodestar:308, Memory and ownership; lodestar:309, Memory and ownership; hashimoto-tripwire, opening; 1 more | Pair every allocation with `defer` or `errdefer` immediately. |
| End `deinit` with `self.* = undefined`, and | `std/testing.zig`, `TmpDir.cleanup` | self.* = undefined; |
| Keep no pointer or slice into a | lodestar:312, Memory and ownership; lightpanda:39, Conventions; zwanzig:302, return-local-ptr; 1 more | Avoid retaining pointers into growable collections across operations that may reallocate them. |
| Store an `arena`, not its `arena.allocator()`, which | `langref`, Result Locations; tiger-style:383, In-place initializations | which can be important for types which must have a fixed memory address ("pinned" types). |
| Use an arena only where everything in | langref, Choosing an Allocator; mk-zig-rust:161; drift:22, Zig Conventions | If the allocations can all be freed at once, at the end of the cycle |
| A `std.StringHashMap` keeps your slice as its | `std/hash_map.zig`, `StringHashMap` | Key memory is managed by the caller. Keys and values will not automatically be freed. |

### Input and output

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write to stdout with `writerStreaming(io, &buffer)`: `writer` | `std/Io/File/Writer.zig` | mode: Mode = .positional, |
| Pass `&file_writer.interface` on, never a copy of | native:80, writers; langref, @fieldParentPtr; `init/src/root.zig` | Functions that accept a writer take `*std.Io.Writer`, not `anytype` |
| Flush before you report success, and return | mk-threaded:113; native:71, writers; `notes 0.15.1`, Upgrading std.io.getStdOut().writer().print(); 1 more | don't forget to flush |
| Replace a file with `dir.createFileAtomic(io, path, .{` | `std/Io/File/Atomic.zig`, `replace` | Atomically materializes the file into place, replacing any file that already exists there. |
| Copy a file with `reader.interface.streamExact64(&writer.interface, try source.length(io))`. | std 0.16.0, `Io/Threaded.zig:11393-11419`; probe on a full 5 MB disk image, 0.16.0 and 0.17.1 | else => |err| posix.unexpectedErrno(err), |
| Read lines with `while (try reader.takeDelimiter('\n')) \|line\|` | `std/Io/Reader.zig`, `takeDelimiterExclusive` | advancing the seek position up to (but not past) the delimiter. |
| `openFile` follows `..` and takes an absolute | `std/Io/Dir.zig`, `OpenFileOptions` | If unsupported, this option is ignored. |
| `std.process.run` returns a failed command as a | `std/process.zig`, `RunOptions`; mk-minimize:526 | stdout_limit: Io.Limit = .unlimited, |
| `{}` prints the fields of a type | native:104, format methods; nullclaw:105, Secure by Default; `notes 0.15.1`, "{f}" Required to Call format Methods | it prints the default field dump silently |
| A hash map has no order: sort | `std/hash_map.zig`, `HashMap`; `std/array_hash_map.zig`, `Custom` | No order is guaranteed and any modification invalidates live iterators. |
| Draw tokens and keys with `try io.randomSecure(&bytes)` | quic:43, Design; h3-style:90, Randomness is a parameter; `std/Io.zig`, `randomSecure`; 1 more | No hand-rolled cipher, MAC, or constant-time comparison, ever. |

### Build and comptime

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Ship ReleaseSafe, `zig build --release=safe`, and leave | cro-asserts, In conclusion; river:78, Coding style; langref, Optimization Mode; 1 more | When the time comes, I’ll publish ReleaseSafe builds |
| Pin the compiler in the project's `mise.toml` | mk-zig-rust:209; `init/build.zig.zon` | bundle a particular version of `./zig` with a project |
| Take a type parameter only for a | hashimoto-patterns, `@Type`; native:80, writers; `notes 0.15.1`, Motivation; 1 more | it harms readability and slows down compilation |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Give each module its own `b.addTest(.{ .root_module` | bvisor:150, Testing; hashimoto-patterns, comptime interfaces; native:15, opening; 1 more | Zig only runs tests from files imported by the test root. |
| Test the branches of a decision and | tiger-style:139, Safety; mk-snapshot:172; h3:101, Policies | not only with valid data but also with invalid data, and as valid data becomes invalid |
| Use `std.testing.allocator`, `std.testing.io`, `std.testing.tmpDir(.{})` and `std.testing`'s checks | lightpanda:21, Build and tests; lightpanda:23, Build and tests; native:192, Tests; 4 more | **A test that allocates without freeing fails** |
| Test adapters with `std.testing.Reader`, which returns its | `std/testing.zig`, `Reader`; `std/Io.zig`, `failing`; native:71, writers | A `Io.Reader` that writes a predetermined list of buffers during `stream`. |
| Fuzz parsers with `std.testing.fuzz` and keep the | quic:90, Design; tb-swarm, Time for Reflection; mk-bugs:60; 1 more | A codec with a loop gets a `std.testing.fuzz` target with a corpus. |
| Write nothing to stdout in a test | `guide`, Testing | it will interfere with this communication channel |
| Test the shell with real files and | mk-pub:68 | You shouldn't be mocking your methods, you should mock your IO. |
| Run git in an environment made from | probe | |

### The check of a core

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| A core lies in a folder of | quic:23, Environment; langref, Compilation Model | `quic` never imports crypto |
| One `src/check.zig` serves every core. It names | langref, File and Declaration Discovery; ghostty:22, libghostty-vt; `std 0.17.1/lang.zig`, `Type.Struct` | whether the compiler \"looks at\" it. |

## async-io.md

### Tasks

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Use `io.async` and `Group.async` where running the | cro-async, Asynchrony, Concurrency, Parallelism; kelley-io, Example 9; quic-sketch:99, Concurrency; 3 more | Asynchrony: the possibility for tasks to run out of order and still be correct. |
| Write `defer _ = task.cancel(io) catch {};` | kelley-io, Example 6; mk-cancel:42; `notes 0.16.0`, Cancelation; 1 more | cancel is your best friend, because it's going to prevent you from leaking the resource |
| `await` and `cancel` return the same result | kelley-io, Example 6; post, Example 6; `notes 0.16.0`, Cancelation | Both cancel and await are idempotent with respect to themselves and each other. |
| Copy no running future, and call its | std-io:1190, `Future.await`; `std/Io.zig`, `Future.await` | Idempotent. Not threadsafe. |
| Hold several tasks of one owner in | `std/Io.zig`, `Group`; quic-sketch:85, Concurrency | An unordered set of tasks which can only be awaited or canceled as a whole. |
| Use `std.Io.Mutex`, `Condition`, `Event` and `Queue`. Hold | mk-mutexes:9; `notes 0.16.0`, Sync Primitives; quic-core:9, module comment | mutual exclusion is a property of the logic itself, not of the runtime |

### Cancellation and deadlines

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Return `error.Canceled`, and never retry it. The | mk-context:95; std-io:1185, `Future.cancel`; `notes 0.16.0`, Cancelation; 2 more | is intended to be handled, rather than reported |
| Call `try io.checkCancel()` between pieces of a | mk-cancel:48; `std/Io.zig`, `checkCancel` | split the buffer into reasonably-sized chunks, and check the cancelation status after every chunk |
| Cancelling undoes nothing: what was written stays | `std/Io.zig`, `CancelProtection`; std-io:1332, `swapCancelProtection` | In rare cases, it is desirable to completely block cancelation notification |
| Write a deadline once and pass it | tb-clock:25, `Time`; `std/Io.zig`, `Clock.real`; libxev:86, `CallbackAction.rearm` | Always use a monotonic timestamp if the goal is to measure elapsed time. |
| Free the losers of a race, which | cro-io, The new I/O Interface; std-io:1498, `Select.cancel`; std-io:1494, `Select.cancel`; 1 more | Canceling an already completed Future is the same as awaiting it, meaning any unwanted resources must be immediately deallocated. |

### Programs

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| `std.process.run` ends with `error.StreamTooLong` beyond a limit. | std 0.16.0, `process.zig:520-528` | return error.StreamTooLong; |
| `child.kill(io)` and the timeout of `run` send | std 0.16.0, `Io/Threaded.zig:15325`; std 0.16.0, `process.zig:396` | while (true) switch (posix.errno(posix.system.kill(pid, .TERM))) { |

### A core that waits

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Also called sans-I/O. Where attempts are counted | tb-time, The Time Is Now; ghostty-parser:49, `Action` | you can pass a now: Instant to methods that need time |
| Give each request an id, let its | quic-sketch:58, What the types hold | so a stale handle cannot name a recycled stream |
| Return the count of consumed bytes from | quic:83, Design; std-head:14, `feed` | A decoder distinguishes `Truncated` (the buffer ended inside a field) from a protocol violation |
| Bound the work of each turn of | tiger-style:183, Safety; tiger-style:99, Safety; vsr:4428, `commit_dispatch` | this makes it easier to maintain bounds on work done per time period |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Compare the state machine with a small | quic:90, Design; tb-swarm, Time for Reflection; mk-bugs:60; 1 more | A codec with a loop gets a `std.testing.fuzz` target with a corpus. |
| Run tasks on `std.Io.Threaded.init(gpa, .{ .async_limit =` | kelley-io, Example 8; `std/Io/Threaded.zig`, `InitOptions`; post, Example 8 | This incorrectly succeeds. |
| Test a cancellation before the work, during | hashimoto-tripwire, Why So Fragile?; tb-dst, Testing From The Outside In | errdefer only runs when errors occur, so if you can't trigger the error, you can't test the corresponding errdefer! |

## modernization.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| The project's pin decides, and one release | native:8, opening; quic-zig:29, Checking the Zig stdlib; `README.md` of ziglang/zig, Documentation | Training data and older guides teach Zig 0.15 idioms |
| `pub fn main() !void` with I/O (builds) | native:29, allocators; `notes 0.16.0`, "Juicy Main"; mk-minimize:451 | `main` takes `std.process.Init`, which carries the process-wide allocators, the `Io`, the environment, and the args |
| `std.io.getStdOut().writer()` \| `std.Io.File.stdout().writerStreaming(io, &buffer)`, then `.interface` and | native:61, writers; `notes 0.15.1`, Upgrading std.io.getStdOut().writer().print() | `std.io.getStdOut().writer()` and `std.io.fixedBufferStream` are gone. |
| `std.fs.cwd()`, `std.fs.File` \| `std.Io.Dir.cwd()`, `std.Io.File`; every call | native:45, file IO; `notes 0.16.0`, File System; mk-context:8 | `std.fs.cwd()`, `std.fs.File`, and `std.fs.selfExePath` are gone |
| `dir.makeDir`, `dir.makePath` \| `dir.createDir(io, path, .default_dir)`, `dir.createDirPath(io` | `notes 0.16.0`, File System | `fs.Dir.makePath` ➡️ `std.Io.Dir.createDirPath` |
| `file.readToEndAlloc(gpa, n)` \| `dir.readFileAlloc(io, path, gpa, .limited(n` | `notes 0.16.0`, fs.Dir.readFileAlloc; native:49, file IO | Note that the limit has a difference; if it's reached it also returns the error. |
| `file.writeAll(bytes)` \| `file.writeStreamingAll(io, bytes)`, or a writer | `notes 0.16.0`, File System; mk-minimize:517 | `fs.File.writeAll` ➡️ `std.Io.File.writeStreamingAll` |
| `std.io.fixedBufferStream`, `GenericWriter`, `AnyWriter`, `bufferedWriter` \| `std.Io.Writer.fixed(&buffer)`, `std.Io.Reader.fixed(bytes)` | native:71, writers; `notes 0.16.0`, Io: delete GenericReader, AnyReader, FixedBufferStream | The `fixedBufferStream` replacement is a fixed writer over a stack buffer |
| `list.writer(gpa)` \| `var text: std.Io.Writer.Allocating = .init(gpa);` | native:80 | For building a string of unknown size, use an allocating writer instead of an ArrayList writer |
| `std.time.timestamp()`, `milliTimestamp`, `Timer`, `Instant` \| `std.Io.Clock.real.now(io).toSeconds()`; for | `notes 0.16.0`, Time; native:120, clocks | `std.time.timestamp` ➡️ `std.Io.Timestamp.now` |
| `std.Thread.sleep(ns)`, `std.time.sleep` \| `try io.sleep(.fromMilliseconds(5), .awake)` | `std/Io.zig`, `sleep`; native:119, clocks; kelley-io, Example 7 | Waits until a specified amount of time has passed on `clock`. |
| `std.Thread.Mutex`, `Condition`, `ResetEvent`, `WaitGroup`, `Pool` \| `std.Io.Mutex` | `notes 0.16.0`, Sync Primitives; quic-core:58, `Slot` | `std.Thread.WaitGroup` ➡️ `std.Io.Group` |
| `std.process.argsAlloc`, `args`, `getEnvVarOwned`, `getEnvMap`, `std.posix.getenv` \| `init.minimal.args.toSlice(arena)` | native:143, environment; mk-aphorisms:10; `notes 0.16.0`, Environment Variables and Process Arguments Become Non-Global | `std.process.getEnvMap`, `argsAlloc`, and `argsWithAllocator` are gone. |
| `std.process.Child.run(.{ … })`, `.init`, `env_map`, `.Exited` \| | native:127, spawning; `notes 0.16.0`, Process; mk-minimize:526 | The two-step `Child.init` + `child.spawn()` collapsed into one call, and lifecycle methods take `io` |
| `std.net` \| `std.Io.net` | native:157, sockets; `notes 0.16.0`, Networking | `std.net.Address` became `std.Io.net.IpAddress`, and connect/listen take `io` |
| `std.crypto.random`, `std.rand` \| `io.random(&bytes)`, `try io.randomSecure(&bytes)`, `std.Random` | `notes 0.16.0`, Entropy; mk-minimize:557 | if you want to keep CSPRNG state out of your process memory, call `Io.randomSecure` rather than `Io.random`. |
| `std.heap.GeneralPurposeAllocator(.{})` \| `init.gpa`, or `std.heap.DebugAllocator(.{})` | `notes 0.14.0`, DebugAllocator; native:33, allocators; kelley-io, Example 1 | is renamed to `DebugAllocator`. |
| `std.ArrayList(T).init(gpa)`, `.{}`, `list.append(x)` \| `var list: std.ArrayList(T)` | native:84, ArrayList; `notes 0.15.1`, ArrayList: make unmanaged the default | `std.ArrayList(T).init(allocator)` is gone; the list no longer stores its allocator. |
| `std.AutoArrayHashMap(K, V).init(gpa)` \| `std.array_hash_map.Auto(K, V)` with `.empty` | lodestar:225, Zig 0.16 standard-library names; native:94, ArrayList; `notes 0.16.0`, Migration to "Unmanaged" Containers | `std.StringArrayHashMapUnmanaged` become `std.array_hash_map.Auto` |
| `std.BoundedArray(T, n)` \| `std.ArrayList(T).initBuffer(&storage)` and `appendBounded` | `notes 0.15.1`, Removal of BoundedArray | var stack = std.ArrayListUnmanaged(i32).initBuffer(&buffer); |
| `std.meta.intToEnum` \| `std.enums.fromInt`, returns `null` | probe | |
| `std.mem.copy`, `copyForwards` (builds, deprecated) \| `@memcpy`, `@memmove` | `std/mem.zig`, `copyForwards` | This function is deprecated; use @memmove instead. |
| `std.mem.split`, `tokenize`, `trimLeft` \| `splitScalar`, `splitSequence`, `tokenizeScalar` | `notes 0.14.0`, List of Deprecations; native:151, trims | `std.mem.split` (split into `splitSequence`, `splitAny`, `splitScalar`) |
| `std.mem.indexOf` (builds, deprecated) \| `std.mem.find`, `findScalar` | lodestar:227, Zig 0.16 standard-library names; `notes 0.16.0`, mem | `std.mem.indexOf*` and `std.mem.lastIndexOf*` become the corresponding `find*` functions. |
| `std.json.stringifyAlloc` \| `std.json.Stringify.valueAlloc(gpa, value, .{})`, `{f}` with | `std/json/Stringify.zig`, `valueAlloc` | stores the result in dynamically allocated memory instead of taking a writer. |
| `format(self, comptime fmt, options, writer)` \| `pub` | `notes 0.15.1`, "{f}" Required to Call format Methods; native:107, format methods | Using `{f}` always tries to call a `format` method, causing a compile error if none exists. |
| `@typeInfo(T).Struct` \| `@typeInfo(T).@"struct"` | `notes 0.14.0`, std.builtin.Type Fields Renamed; mk-comptime:137 | Note that this requires using \"quoted identifier\" syntax for `@\"struct\"` |
| `@Type`, `usingnamespace`, `async`, `await`, `@fence`, `@setCold` \| | `notes 0.16.0`, @Type Replaced with Individual Type-Creating Builtin Functions; `notes 0.15.1`, async and await keywords removed; `notes 0.14.0`, New @branchHint Builtin, Replacing @setCold; 1 more | replace it with individual builtins like `@Int` and `@Struct`. |
| `addExecutable(.{ .root_source_file = … })` \| `.root_module` | native:161, build.zig; `notes 0.15.1`, Removed Deprecated Implicit Root Module | Artifacts take a module, and the module owns root source, target, and optimize |
| `[_]u8{0} ** n` \| does not parse | `notes 0.17.0`, Array Multiplication Syntax Removed; quic-conn:5141, `pings` | has been removed in favor of `@splat`. |
| `for (info.fields) \\|field\\|` over `@typeInfo` \| `info.field_names` | quic-zig:27, Checking the Zig stdlib; `notes 0.17.0`, Struct-Of-Arrays Style for `std.lang.Type`; ghostty-parser:154, `Action.format` | 0.17 renamed `std.builtin` to `std.lang` and split `@typeInfo` into parallel arrays |
| `errdefer \\|err\\|` \| gone | `notes 0.17.0`, `errdefer` Capture Removed | The capture (`\|err\|`) is no longer allowed |
| `@cImport` \| gone; translate the header in | `notes 0.17.0`, C Translation Moving to External Package | @cImport was deprecated in Zig 0.16.0 and is now removed. |
| `std.meta.Int(.unsigned, 12)` \| `@Int(.unsigned, 12)`, on both | `notes 0.16.0`, @Type Replaced with Individual Type-Creating Builtin Functions | The usage is equivalent to the now-deprecated `std.meta.Int` helper |
| `std.builtin` \| an alias of `std.lang` | quic-zig:27, Checking the Zig stdlib; `std 0.17.1/std.zig`, `builtin` | 0.17 renamed `std.builtin` to `std.lang` and split `@typeInfo` into parallel arrays |
| `.Debug`, `.ReleaseSafe`, `.ReleaseFast`, `.ReleaseSmall` \| `.debug`, `.safe` | lightpanda:9, Build and tests | The C and Rust dependencies are built with `-Doptimize=fast` |
| `@enumFromInt`, `@intFromEnum`, `@intFromFloat` \| `@fromBackingInt`, `@backingInt`, `@trunc` | `notes 0.17.0`, Added `@backingInt` and `@fromBackingInt` | These builtins replace the now-deprecated `@intFromEnum` and `@enumFromInt` builtins |
| `if (b.args) \\|args\\| run.addArgs(args)`, `b.build_root` \| `run.addPassthruArgs()` | `devlog`, 2026-05-26, Build System Reworked | For most people I'm guessing this is the main breaking change they'll hit |
| `std.heap.stackFallback` \| `std.heap.BufferFirstAllocator` | `notes 0.17.0`, StackFallbackAllocator Reworked and Renamed | `std.heap.stackFallback` has been removed. |

## Names of the sources

| Name | Where |
| --- | --- |
| bun | [`src/CLAUDE.md`](https://github.com/oven-sh/bun/blob/bun-v1.3.14/src/CLAUDE.md) and the skills on system calls and on classes, at v1.3.14, the last release in Zig, `0d9b296af`, 2026-05-13 |
| buzz | [`AGENTS.md`](https://github.com/buzz-language/buzz/blob/main/AGENTS.md), `b1760b241`, 2026-12-14 |
| bvisor | [`CLAUDE.md`](https://github.com/butter-dot-dev/bVisor/blob/main/CLAUDE.md), `bca8b1ee7`, 2026-02-23 |
| cro-io, cro-async, cro-asserts | Loris Cro: [Zig's New Async I/O](https://kristoff.it/blog/zig-new-async-io/), [Asynchrony is not Concurrency](https://kristoff.it/blog/asynchrony-is-not-concurrency/), [You Must Fix Your Asserts](https://kristoff.it/blog/fix-your-asserts/), 2025-07-13, 2025-07-18, 2026-05-31 |
| drift | [`CLAUDE.md`](https://github.com/fiberplane/drift/blob/main/CLAUDE.md), `fc90540ac`, 2026-06-22 |
| fcis | Gary Bernhardt, [Functional Core, Imperative Shell](https://www.destroyallsoftware.com/screencasts/catalog/functional-core-imperative-shell), 2012-07-12 |
| ghostty, ghostty-c, ghostty-compress, ghostty-snapshot | [`AGENTS.md`](https://github.com/ghostty-org/ghostty/blob/main/AGENTS.md), and those of `src/terminal/c`, `src/terminal/compress`, `src/terminal/snapshot`, `src/terminal/apc/glyph`, `src/benchmark`, `src/inspector`, `test/fuzz-libghostty`, `example`; the command `review-branch`, `44d45fd82`, 2026-12-24 |
| ghostty-parser | [`src/terminal/Parser.zig`](https://github.com/ghostty-org/ghostty/blob/main/src/terminal/Parser.zig), `44d45fd82` |
| guillotine | [`CLAUDE.md`](https://github.com/evmts/guillotine/blob/main/CLAUDE.md), `052428332`, 2026-12-25 |
| h3, h3-style, h3-design, h3-review | [`CLAUDE.md`](https://github.com/zoxy-io/h3/blob/main/CLAUDE.md), `docs/TIGER_STYLE.md`, `docs/DESIGN.md`, `.claude/agents/tiger-style-reviewer.md`, `631ffbd56`, 2026-11-28 |
| h3-conn | zoxy-io/h3, `src/quic/Connection.zig`, `631ffbd56` |
| hashimoto-patterns, hashimoto-subset, hashimoto-leak, hashimoto-tripwire | Mitchell Hashimoto: [Useful Zig Patterns](https://mitchellh.com/writing/ghostty-and-useful-zig-patterns), [Tagged Union Subsets](https://mitchellh.com/writing/zig-comptime-tagged-union-subset), [Ghostty's Largest Memory Leak](https://mitchellh.com/writing/ghostty-memory-leak-fix), [Tripwire](https://mitchellh.com/writing/tripwire), 2023-09-12, 2024-09-23, 2026-01-10, 2026-01-21 |
| kelley-dod | Andrew Kelley, "Practical Data Oriented Design", Handmade Seattle 2021, [video](https://www.youtube.com/watch?v=IroPQ150F6c), [transcript](https://podcast.josherich.me/podcast/andrew-kelley-practical-data-oriented-design-dod); [notes](https://hisham.hm/2022/02/19/data-oriented-design-aka-lower-level-programming/) by Hisham Muhammad, 2021 |
| kelley-io | [Zig's New Async I/O, text version](https://andrewkelley.me/post/zig-new-async-io-text-version.html), [Unsafe Zig is Safer than Unsafe Rust](https://andrewkelley.me/post/unsafe-zig-safer-than-unsafe-rust.html), 2025-10-29, 2018 |
| king-parse, king-names | Alexis King, [Parse, don't validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/), [Names are not type safety](https://lexi-lambda.github.io/blog/2020/11/01/names-are-not-type-safety/); local copy `guides/rust/reference/lexi-lambda`, 2019-11-05, 2020-11-01 |
| libxev | [`src/loop.zig`](https://github.com/mitchellh/libxev/blob/main/src/loop.zig), `src/backend/kqueue.zig`, `451a2bc03`, 2026-10-20 |
| lightpanda | [`AGENTS.md`](https://github.com/lightpanda-io/browser/blob/main/AGENTS.md), `CONTRIBUTING.md`, `0bb050aba`, 2026-12-24 |
| lodestar | [`AGENTS.md`](https://github.com/ChainSafe/lodestar-z/blob/main/AGENTS.md) of lodestar-z, `0b0a9af33`, 2026-10-30 |
| mk-constant, mk-bugs, mk-minimize, mk-snapshot, mk-pub, mk-aphorisms | the same: Static Allocation and Constant Work, Memory Safety's Hardest Problem, Finding Bugs, Test Case Minimization, Underusing Snapshot Testing, Pub Calls Pub, Parsing Advances, Programming Aphorisms, 2025-04-15 to 2026-10-29 |
| mk-error-codes, mk-convergence, mk-context, mk-threaded, mk-cancel, mk-mutexes | the same: Error Codes For Control Flow, Second Error Model Convergence, Zig Error Context, Neat `Io.Threaded`, Cancelation Terminology, On Async Mutexes, Retry Loop Retry, 2025-08-23 to 2026-08-31 |
| mk-zig-rust, mk-types, mk-index, mk-matching, mk-reserve, mk-comptime | matklad's blog, sources at [`matklad/matklad.github.io`](https://github.com/matklad/matklad.github.io) `7ebf762de`: [Zig And Rust](https://matklad.github.io/2023/03/26/zig-and-rust.html), Types and Zig, Defer Patterns, Newtype Index Pattern In Zig, Partially Matching Zig Enums, Reserve First, Things Zig Comptime Won't Do, 2023-03-26 to 2025-12-23 |
| native | [`skill-data/zig/SKILL.md`](https://github.com/vercel-labs/native/blob/main/skill-data/zig/SKILL.md) of Vercel's Native SDK, Zig 0.16 by compile error, and `AGENTS.md`, `4d47c2cfc`, 2026-11-09 |
| nullclaw | [`AGENTS.md`](https://github.com/nullclaw/nullclaw/blob/main/AGENTS.md), `5f1cade05`, 2026-10-05 |
| quic, quic-sketch | [`AGENTS.md`](https://github.com/baskingspot/quic/blob/main/AGENTS.md), `docs/slop/api-sketch.md`, `6d9b61382`, 2026-12-25 |
| quic-conn, quic-core | baskingspot/quic, `src/Conn.zig`, `src/io/Core.zig`, `6d9b61382` |
| quic-zig | [`CLAUDE.md`](https://github.com/endel/quic-zig/blob/main/CLAUDE.md), `c5ebdc257`, 2026-12-24 |
| river | [`CONTRIBUTING.md`](https://codeberg.org/river/river/src/branch/main/CONTRIBUTING.md), `ARCHITECTURE.md`, `11e3be1d3`, 2026-12-24 |
| roc | [`AGENTS.md`](https://github.com/roc-lang/roc/blob/main/AGENTS.md), `a7e0ec9ef`, 2026-12-25 |
| Source | Pin, Read |
| std-io, std-head, std-tls | `lib/std/Io.zig` (tasks), `http/HeadParser.zig`, `crypto/tls/Client.zig` (`Options`, `init`), 0.16.0 |
| std-tls | a reader and a writer, errors, and an alert through a pointer |
| tb-static, tb-swarm, tb-time, tb-dst | [TigerBeetle's blog](https://tigerbeetle.com/blog/): `2022-10-12-a-database-without-dynamic-memory`, `2025-04-23-swarm-testing-data-structures`, `2025-10-21-clockless-time`, `2026-02-16-index-count-offset-size`, `2026-08-20-protocol-aware-dst`, as named |
| tiger-style | [`docs/TIGER_STYLE.md`](https://github.com/tigerbeetle/tigerbeetle/blob/main/docs/TIGER_STYLE.md) of TigerBeetle, with `docs/internals/HACKING.md`, `testing.md` and `docs/coding/system-architecture.md`, `aea893f02`, 2026-12-18 |
| vsr, tb-clock | TigerBeetle, `src/vsr/replica.zig`, `src/vsr.zig` (`Timeout`), `src/stdx/time.zig`, `time_units.zig`, `aea893f02` |
| zwanzig | [`docs/RULES.md`](https://github.com/forketyfork/zwanzig/blob/main/docs/RULES.md) of a linter for Zig, `718f670c3`, 2026-12-25 |
