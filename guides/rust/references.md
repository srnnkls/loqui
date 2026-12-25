# Sources of the Rust Rules

Look here when a rule is in doubt or about to change; writing Rust does not need this page. Every line of the pages has a row, named by its opening words. A line without a published source says what it rests on.

- Paths that begin with `std/`, `reference/`, `nomicon/`, `edition-guide/`, `cargo/`, `clippy/` and `releases.md` are the documentation of 1.100.1: `rustup doc --path` or `https://doc.rust-lang.org/1.100.1/`.
- Paths such as `tokio/tokio/src/time/clock.rs:122` are under `reference/` beside this page, at the revision in `phora.lock`; `rand-0.10.5/` is the crate.
- `name AGENTS.md:n` is that file at the root of the project's repository on 2026-12-25.
- Short names are resolved in [the last section](#names-of-the-sources). ER is Effective Rust, WB an entry of `idiomatic-rust/resources.json`.

## Where the sources differ

| Source | Says | The pages |
| --- | --- | --- |
| Rust Book 6.1, corrode enums, Wlaschin states | one enum with the data in its variants | a struct for each state, the enum only where one of several can occur |
| quinn, str0m, smoltcp, crux, actors | `&mut self`, with a queue drained by `poll_*` | a consumed state and one enum that returns everything to do |
| webrtc-rs | the next state and its effects as a tuple | an enum with named fields, so that Clippy reports an effect left out |
| API Guidelines C-GENERIC and C-RW-VALUE, ER Item 2, Microsoft M-IMPL-IO | readers, writers and traits as parameters | data only in a core |
| Microsoft M-MOCKABLE-SYSCALLS, FoundationDB, quinn's `TimeSource` | the outside world behind an interface | values as arguments, no port |
| DMMF, Wlaschin dep 2, Cargo's resolver | lookups handed in as functions | what is missing comes back as the result |
| Microsoft M-SMALLER-CRATES, Design Patterns, Kashitsyn crates | many crates, for build time | a crate for a core, for reuse or for a boundary |
| Canonical, Sentry | every field private | fields public until one constrains another |
| API Guidelines C-SERDE, Fuchsia | serde on the data type itself | serde on a record in the adapter |
| API Guidelines C-NEWTYPE | `pub struct Miles(pub f64)` | a private field behind the parser |
| Rust Book 9.3, str0m | a panic on a value that breaks the invariant | `Result` at the boundary, no panic in a core |
| `std`, redb, Canonical | the cause in the error's text as well | the cause in `source` only |
| Microsoft M-ERRORS-CANONICAL-STRUCTS | one error struct with `is_…()` methods | an enum where callers tell failures apart |
| `std`, ripgrep, Tokio's `OnceCell` | a `static` with a lock, an atomic or a `OnceLock` | one owner that passes references |
| `std`, ER Item 15 | `Rc` with `Weak` for linked objects | ids into one owner |
| Canonical, the Reference, Tokio's tutorial | `.ok()` or `let _ =` to drop a failed reply | say what happens |
| Cargo's `Retry` | cuts a delay the server named | sleeps it in full or gives up |
| gen_statem | drops an answer that comes late | takes it, unless the limit is agreed |
| smoltcp, gen_statem | a deadline of now or earlier asks for a call at once | `until` is later than `now`; due work is done in the same call |
| withoutboats, Firezone on long sequences | `async fn` as the state machine the compiler writes | the function first, a named state only for the cases in the table |

## README.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Put the four rules before everything else | owner's decision | |
| Read [async] before code that awaits, [unsafe] | index of these pages | |

### 1. Model the domain in types and functions

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Name each concept with a type in | Wlaschin DUs :24; CR confusion :62-64; Book 20.3 :67-68; 10 more | we would ideally like to have lots of separate types for them so that they cannot accidentally be mixed up |
| Write each workflow as a function from | CR typestate :85-86; patterns/src/patterns/creational/fold.md:90; [WB 29](https://corrode.dev/blog/immutability/); 1 more | state transitions happen by consuming a value and producing a new one |
| Give each feature that decides something a | Bernhardt Boundaries, transcript, 14:59; Wlaschin dep 1 :102; matklad test, The External World; 3 more | the functional core is the bulk of the application it has all the intelligence |

### 2. Make illegal states unrepresentable

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write one struct per state with exactly | Wlaschin states :159; Book 18.3 :409-410; cliffle, Variation: state types that contain actual state; 17 more | Typically, each state will have its own type, to store the data that is relevant to that state (if any) |
| Let a transition take `self`, never `&mut` | Embedded typestate :61; cliffle, More than one “living” state; Book 18.3 :479-480; 9 more | consumes the original `FooBuilder` structure, meaning it can not be reused |
| Take a state out of its collection | trial of these pages: a refused state was lost in two of nine programs | |
| Where one operation may only follow another | Token types, page; minikin, Enter the Typestate Pattern; `har chp3/rust_2_high_data_rep.md:700`; 6 more | Types with private constructors can be used to act as proof of invariants. |
| Keep fields public while every combination is | `nomicon/working-with-unsafe.html`, Working with Unsafe; `reference/visibility-and-privacy.html#r-vis.access`; ra style :269; 7 more | Generally, the only bullet-proof way to limit the scope of unsafe code is at the module boundary with privacy. |
| Prefer a structure that cannot hold the | King 2020 axioms :311; Wayne, introduction; matklad partial, article; 9 more | make your datatypes correct by construction |
| Represent a state that is unwanted but | Wlaschin states :31; Wayne, Invalid vs Undesirable; ra architecture :88 | what happens if we want to keep an invalid email address around rather than just rejecting it? |
| Write two modes as an enum, not | corrode defensive, Boolean Parameters; `qdrant CLAUDE.md:88`; [`fn_params_excessive_bools`](https://rust-lang.github.io/rust-clippy/rust-1.100.0/index.html#fn_params_excessive_bools); 8 more | use enums to make the intent explicit |
| Name every variant of your own enums | corrode defensive, Non-Exhaustive Matches; Minsky, Code for exhaustiveness; Book 6.3 :39-40; 11 more | By spelling out all variants explicitly, the compiler will warn you when a new variant is added |
| Name every field you can see of | [WB 90](https://corrode.dev/blog/defensive-programming/) | You might forget to explicitly set a new field later when you add it to the struct |
| Leave `#[non_exhaustive]` off, except in a published | corrode local, Decide What You Want to Promise; RFC 2008, Enums; `google:1364`; 5 more | If the set of possibilities really is closed, exhaustive matching gives users a useful guarantee. |
| Derive `Debug, PartialEq, Eq` on every state | `std/fmt/trait.Debug.html`, page head; `reference/attributes/diagnostics.html#r-attributes.diagnostics.must_use.wrapping-suppression`; Reference must_use, attributes.diagnostics.must_use.type; 7 more | Generally speaking, you should just `derive` a `Debug` implementation. |

### 3. Parse, don't validate

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Parse once, at the boundary, into a | `std/convert/trait.TryFrom.html`, page head; King 2019 :179; Harper, article; 13 more | Simple and safe type conversions that may fail in a controlled way under some circumstances. |
| Take the parsed type as the parameter | King 2019 :104; ra style :181; Book 9.3 :217-219; 5 more | Instead of weakening the return type, we can *strengthen* the argument type |
| Derive no `Default` on a parsed type | King 2020 names :192; corrode pitfalls, Handle Default Values Carefully; serde, Container attributes; 6 more | The same problem occurs with a derived `Read` instance |
| Deserialize into a record of primitives in | Wlaschin DTO :176; ra architecture :234; King follow-up, Keeping opaque data opaque; 7 more | all DTO types must be simple structures containing *only* primitive types or other DTOs |
| Keep the parser and the writer of | Sans-I/O, What Is An I/O-Free Protocol Implementation?; Firezone, introduction; [Framing][framing], Framing | defined entirely in terms of synchronous functions returning synchronous results, and that does not block or wait for any form of I/O |
| Implement `From` only where every input converts | `std/convert/trait.From.html`, page head; `std/ops/trait.Deref.html`, "Fallibility"; std From, When to implement From; 13 more | Note: This trait must not fail. |
| Index, slice, convert and calculate with the | `nomicon/exception-safety.html`, "Exception Safety"; `nomicon/casts.html`, "Casts"; `std/collections/struct.HashMap.html`, `Index::index`; 14 more | If you unwrap a None, index out of bounds, or divide by 0, your program will panic. |
| Check a number from the input against | `std/alloc/fn.handle_alloc_error.html`, page head; `std/vec/struct.Vec.html`, `Vec::with_capacity`; RUSTSEC-2022-0035, Impact; 9 more | print a message to standard error and abort the process. |

### 4. Functional core, imperative shell

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Hand a decision every value it needs | Seemann 2017 :146; Wlaschin dep 1 :117; quinn `lib.rs:4`; 4 more | pure functions must take direct input and produce direct output |
| Let the shell branch only on what | Bernhardt FCIS, description; Polar Signals; Seemann 2017 :381 | It also leads to an imperative shell with few conditionals |
| Give the public functions of a core | Seemann 2018 :180; Bernhardt Boundaries, transcript, 10:15; matklad test, Data Driven Testing; 5 more | a pure function can't invoke an impure activity |
| Write no trait for behavior with one | Seemann interfaces, introduction; Wlaschin dep 2 :136; matklad abstraction, article; 7 more | Having only one implementation of a given interface is a code smell. |
| In a core, return what a private | Seemann 2017 :41; swatinem; crux `rfcs/command.md:66`; 3 more | Instead of producing indirect output, you can refactor functions to produce direct output. |
| Make every decision that could call a | G-Research, introduction; Kashitsyn plan, Plan; King 2019 :209; 1 more | use the `--dry-run` code path as an input to the “execute” code path |
| What was read can change before the | `std/fs/struct.File.html`, `File::create_new`; std OpenOptions, `create_new`; Seemann names, Comments; 2 more | This option is useful because it is atomic. |
| Look in review for what no lint | `std/cell/index.html`, "When to choose interior mutability"; `std/collections/struct.HashMap.html`, `HashMap::iter`; Seemann 2018 :247; 2 more | inherited mutability is preferred, and interior mutability is something of a last resort. |
| Take the first shape that fits. A | Firezone, sans-IO, downsides; withoutboats, why-async-rust; ra style :352 | sequential workflows require more code to be written |
| The shell can hand in everything, however | Seemann 2020 :37-39; Wlaschin dep 1 :204; Skyframe `SkyFunction.java:42` | Call a pure function with that data. |
| Attempts are counted, or an earlier part | Firezone, The downsides | sequential workflows require more code to be written |
| Something else has to be handled meanwhile | Kashitsyn plan, Execution; gen_statem `:98`; ra architecture :471 | The driver feeds external events into the state machine, and the state machine emits actions that the driver must take. |

### Crates

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Add a crate for a core, for | kpreid, post 5; Reference proc macro, macro.proc.def; Project Primer, When to split crates; 3 more | You should not use multiple crates unless you need one of the things you can only get that way. |
| Name a module for its subject, `parcel` | matklad workspaces :125; `ms:2880`; `pingcap modules.md:8`; 2 more | add a catch-all utils folder |
| Let adapters depend on the domain, never | Cockburn, Intent; `ms:708`; cargo/reference/features.html, "Feature unification"; 1 more | The application is blissfully ignorant of the nature of the input device. |
| Move existing code one decision at a | Wlaschin dep 5 :204 | should always be the first refactoring that you do |
| Mark a core with `cargo.crates.parcel.core = true` | the rust package | |
| Write `default-features = false` for a core's | cargo/reference/features.html, "The `default` feature"; [ER Item 33](https://effective-rust.com/no-std.html); Cargo dependencies, Inheriting a dependency from a workspace; 4 more | Every package must ensure that `default-features = false` is specified to avoid enabling them. |
| Write `[lints] workspace = true` in every | Cargo workspaces, The lints table; `nautilus rust.md:170`; cargo/reference/lints.html, "Why is this bad?" | define lint configuration to be inherited by members of a workspace |
| Run Clippy and the tests once for | Cargo features, Feature combinations; `reth SKILL.md:99`; cargo/reference/features.html, "Feature combinations"; 3 more | tests, docs, and other tooling such as Clippy will only run with the default set of features |

### Lints

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Name the lints an adapter needs at | `reference/attributes/diagnostics.html#r-attributes.diagnostics.lint.expect`; `reference/attributes/diagnostics.html#r-attributes.diagnostics.lint.reason`; `ms:1623`; 4 more | The attribute will suppress the emission of `C` or issue a warning, if the expectation is unfulfilled. |
| In `main.rs`, where a line at the | the rust package; probe | |
| Add the I/O of Tokio, of other | clippy/configuration.html, "Configuring Clippy" | you can use the unique value `".."` to extend the default values instead of replacing them. |

### Errors

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Give callers who react to a failure | Wlaschin ROP :92; matklad errors, article; [thiserror][thiserror], Details; 9 more | only model the bare minimum that you need for your domain |
| Catch the one failure you expect, `error.kind()` | `reth SKILL.md:59`; `rustfs implementation.md:53`; `quickwit AGENTS.md:19`; 3 more | Never discard a fallible result with `.ok()` or `let _ =`. Ignore only the specific variant you expect. |
| Name the operation and the path at | `std/error/trait.Error.html`, page head; `serde/serde_core/src/de/mod.rs:168`; [anyhow][anyhow], Details; 6 more | Error messages are typically concise lowercase sentences without trailing punctuation |
| Give a secret a type of its | `rustfs AGENTS.md:173`; [WB 92](https://corrode.dev/blog/pitfalls-of-safe-rust/); [ER Item 10](https://effective-rust.com/std-traits.html); 3 more | Never log secrets, credential payloads, raw untrusted bodies, or merged configs, including through error strings and `Debug` output. |
| Return an owned argument in the error | patterns/src/idioms/return-consumed-arg-on-error.md:5; `std/sync/struct.OnceLock.html`, `OnceLock::set`; std SendError, type; 3 more | return that argument back inside an error |
| Read an operation's contract before a retry | RFC 9110 §9.2.2; `redb/src/transactions.rs:1751`; `tokio/tokio/src/sync/mpsc/bounded.rs:762`; 2 more | unless it has some means to know that the request semantics are actually idempotent |
| Call no `.expect()` in a core. Elsewhere | `std/result/enum.Result.html`, `Result::expect`, "Recommended Message Style"; `nomicon/unwinding.html`, "Unwinding"; `ms:308`; 3 more | We recommend that `expect` messages are used to describe the reason you expect the `Result` should be `Ok`. |

### Traps that can pass the gate

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| serde reads a missing key and `null` | [serde, lifetimes][serde-lifetimes], Transient, borrowed, and owned data; `serde/serde/src/private/de.rs:49` | when escape sequences are being processed so the resulting string is not present verbatim in the input |
| `&text[..n]` panics inside a character. Take `text.get(..text.floor_char_boundary(n))` | `std/primitive.str.html`, `str::floor_char_boundary`; `tob gotchas`, For safe code; [`string_slice`](https://rust-lang.github.io/rust-clippy/rust-1.100.0/index.html#string_slice) | This method can help you truncate a string so that it’s still valid UTF-8, but doesn’t exceed a given number of bytes. |
| `match map.lock()`, `if let … = map.lock()` | `reference/destructors.html#r-destructors.scope.temporary.enclosing`; `std/sync/struct.Mutex.html`, `Mutex::lock`; [`significant_drop_in_scrutinee`](https://rust-lang.github.io/rust-clippy/rust-1.100.0/index.html#significant_drop_in_scrutinee); 3 more | temporaries in the scrutinee can be dropped after the `match` expression. |
| `pow` anywhere, `+` and `sum` outside a | `std/iter/trait.Iterator.html`, `Iterator::sum`; `reference/behavior-not-considered-unsafe.html`, "Integer overflow"; `catalyst rust.md:93`; 1 more | this method will panic if the computation overflows and overflow checks are enabled. |
| `HashMap` and `read_dir` have no fixed order. | `std/collections/struct.BTreeMap.html`, page head; `std/fs/fn.read_dir.html`, page head; `releases.md` L2751, 1.81, Compatibility Notes; 6 more | produce their items in key order |
| `DefaultHasher` changes with the toolchain. Keep its | `std/hash/struct.DefaultHasher.html`, page head | The internal algorithm is not specified, and so it and its hashes should not be relied upon over releases. |
| `PoisonError::into_inner` goes on with a value that | `std/sync/struct.Mutex.html`, Poisoning; `google:966`; `ms:311`; 1 more | propagating panics among threads to ensure that a possibly invalid invariant is not witnessed. |
| A seeded or small generator makes guessable | [`StdRng`][rand-std], Seeding (construction); [Seeding][rand-seeding], A simple number; `aptos RUST_SECURE_CODING.md:141` | seed_from_u64` is not suitable for usage where security is important |

### Input and output

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Call `flush` on a `BufWriter` before it | `std/io/struct.BufWriter.html`, page head; `std/fs/struct.File.html`, page head; `tokio/tokio/src/io/util/buf_writer.rs:23`; 3 more | It is critical to call `flush` before `BufWriter<W>` is dropped. |
| Accept only `Component::Normal` in a name from | `std/path/struct.Path.html`, `Path::join`; `tob path-traversal-join:8`; `ms:2772`; 2 more | If `path` is absolute, it replaces the current path. |
| Limit what a read over a network | `tokio/tokio-util/src/codec/lines_codec.rs:64` | exploit this unbounded buffer by sending an unbounded amount of input without any `\n` characters, causing unbounded memory consumption |
| Check `output.status.success()`: a command that ran and | `std/process/struct.Command.html`, `Command::output` | Note that this method does not return an error if the child runs and then exits unsuccessfully, or is terminated by a signal. |
| Print with `writeln!` to `stdout().lock()` and end | [`println!`][println], Panics; `ripgrep/crates/core/main.rs:48`; `vector RUST_STYLE.md:121`; 1 more | Panics if writing to `io::stdout` fails. |
| Put `#[serde(deny_unknown_fields)]` on the record of a | [serde, containers][serde-container], Container attributes | When this attribute is not present, by default unknown fields are ignored for self-describing formats like JSON. |

### State

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Hold state and settings in one owner | `edition-guide/rust-2024/static-mut-references.html`, "Alternatives"; `reference/items/static-items.html#r-items.static.mut.intro`; [RFD 400][rfd400], Alternatives to Tokio mutexes; 3 more | if possible it is best to avoid mutable global state. |
| Link objects by ids into one owner | `std/rc/index.html`, page head; matklad index :53-54; Kashitsyn types, Identifiers; 4 more | A cycle between `Rc` pointers will never be deallocated. |
| Release a resource in `Drop`. Where closing | `std/fs/struct.File.html`, page head; `redb/src/table.rs:1859`; [Clean-up][boats-cleanup], Cancellation; 8 more | Errors detected on closing are ignored by the implementation of `Drop`. |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write one test for each branch of | Bernhardt Boundaries, transcript, 15:40; [Proptest, limitations][prop-limits], Limitations of Property Testing; `iceberg-rust AGENTS.md:39`; 4 more | heavy on paths heavy on decisions light on dependencies |
| Test the shell with a fake world | `delta-rs AGENTS.md:28`; FoundationDB paper, section 4; `tokio/tokio-test/src/io.rs:501` | A new behavior test must fail when the new code path is disabled. |
| Test parsers and state machines with property | [Proptest, persistence][prop-persist], Failure Persistence; `diem coding-guidelines`, Testing; `surrealdb CLAUDE.md:23`; 4 more | It is recommended to check these files in to your source control |
| Keep one integration target per crate, `tests/suite/main.rs` | cargo/guide/project-layout.html, "Package Layout"; clippy/lint_configuration.html, "`allow-unwrap-in-tests`"; `ms:2550` | or integration test consists of multiple source files, place a `main.rs` file along with the extra |
| Give each test its own directory, port | [githooks][githooks], DESCRIPTION; [git][git], other; [git-config][git-config], core.excludesFile; 2 more | it should clear these environment variables so they do not interfere with Git operations at the foreign location |
| Read a changed snapshot before you accept | [insta][insta], Writing Tests; [trybuild][trybuild], Workflow; `cargo tests/writing`, Updating Snapshots; 2 more | The recommended flow is to run the tests once, have them fail and check if the result is okay. |
| Mark a private item that only tests | `releases.md` L24, 1.100, Compiler; `rfl coding-guidelines.rst:435`; `servo style-guide.md:111` | no longer fires on `#[expect(dead_code)]` inside code that is covered by a dead parent's diagnostic |

## domain.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Read this page when a decision counts | owner's decision | |

### Call again with more

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Return at once all entries that the | Skyframe `SkyFunction.java:258`; parquet `lib.rs:217` | would unnecessarily cause sequential evaluations of these groups |
| Put "there is none" into the map | Skyframe `SkyFunction.java:213` | then the failure needs to be represented in that function's regular value instead |
| Hand in unchanged at every call what | Cargo `resolver/mod.rs:114` | is idempotent with our requests to it (aka returns the same results for the same query every time) |
| Turn the walk into a struct only | [ER Item 20](https://effective-rust.com/optimize.html); Skyframe `SkyFunction.java:610` | fine-tune for optimal efficiency only if performance is genuinely a concern |

### One wait, one type

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| End the function where a later step | iroh-blobs `get.rs:12` | create a state machine using [fsm::start] and drive it to completion by calling next on each state |
| The struct holds the pauses left, so | Cargo `util/network/retry.rs:32`; SRE, Retries; AWS, Retries and backoff; 3 more | The caller is responsible for sleeping the appropriate amount of time and then calling |
| The core names the failures it reads | SRE, Retries; AWS, Retries and backoff; AWS; 2 more | separate retriable and nonretriable error conditions |
| Where many instances call one service, hand | SRE; AWS | Always use randomized exponential backoff when scheduling retries. |
| A wait whose answer may still come | gen_statem `:994`; RFC 5389 §7.2.1 | You get either an event or a time-out, but not both. |
| Several waits are several structs. Each variant | iroh-blobs `get.rs:276` | pub enum ConnectedNext |
| Check that an answer belongs to the | Firezone, sans-IO; h11 `api.rst:617`; quinn `connection/mod.rs:2502` | Use the `TransactionId` and/or the server's address. |
| Ask for a range of bytes no | parquet `file/metadata/push_decoder.rs:426` | A corrupt footer can claim more metadata than the file holds |

### One call, one step

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| A call consumes the state, takes one | gen_statem `:47`; crux `part-2/app_lifecycle.md:69`; rc-zip article; 4 more | we are to perform actions `A`, and make a transition to state `S' |
| The shell calls it in one place | `reference/patterns.html#r-patterns.struct.constraint-struct`; rustls v0.23.32 `conn/unbuffered.rs:195`; [WB 2](https://canonical.github.io/rust-best-practices/print.html); 3 more | If `..` is not used, a struct pattern used to match a struct is required to specify all fields |
| Everything that can arrive is a variant | sans-io docs, how-to; mitmproxy; Elm, http; 4 more | have a single method that accepts *events*, the same events that the implementation emits |
| Several effects of one call are a | websockets, Send data; str0m `README.md:134`; crux `part-4/runtime.md:317` | you must write them all before starting the next write |
| A failure that ends the work and | Firezone, sans-IO; h11 `api.rst:486` | sans-IO forces you to handle errors as you would any other input |
| `until` is later than `now`, and a | Firezone, The downsides; TigerBeetle `vsr.zig:757`; gen_statem `:496`; 3 more | is not advanced can lead to a busy-looping behaviour in the event |
| Test that with a loop that sleeps | crux `part-2/testing-effects.md:84`; Firezone, Finding bugs; TigerBeetle, liveness; 4 more | Fire timeouts early at random, and make sure that the app handles them correctly. |
| An input can mean nothing here: it | gen_statem `:1183`; quinn `connection/mod.rs:1234`; h11 `_connection.py:159`; 1 more | deal with the event in some other state as in _postpone_ it |
| The adapter parses what it can parse | sans-io docs, how-to; quinn `endpoint.rs:209`; `tokio/tokio-util/src/codec/lines_codec.rs:56` | The only concern the implementation now has is around buffering incomplete data |
| When what is sent depends on the | former guide; closest: quinn `poll_transmit(now, …)`, which builds the packet when the socket takes it | |
| The shell keeps the state in a | `std/mem/fn.take.html`, page head; crux `part-2/app_lifecycle.md:65`; podcast; 3 more | allows taking ownership of a struct field by replacing it with an “empty” value |

### A request under way is a value

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| The request leaves in an effect and | crux `part-4/runtime.md:332`; rustls v0.23.32 `conn/unbuffered.rs:247`; quinn `endpoint.rs:1575` | Resolving a `Once` handle consumes it, turning it into `Never` to prevent double-resolution. |
| Find what an answer belongs to by | crux `part-2/nested_state_machines.md:115`; str0m `change/sdp.rs:530` | If not, a newer search has happened, so we discard this result. |
| The shell keeps the request and gives | AWS, introduction | A timeout or failure doesn't necessarily mean that side effects haven't happened. |
| An effect whose failure matters to the | h11 `api.rst:526` | h11 knows that your send failed |

### Root files

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Leave out the last line on a | `reference/attributes/diagnostics.html#r-attributes.diagnostics.lint.forbid`; `reference/names/preludes.html#r-names.preludes.extern.no_std`; cargo/reference/resolver.html, "Features"; 2 more | but also forbids changing the lint level afterwards |

### Bring existing code there

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Pick one decision between reads and writes. | owner's decision | |
| Mark the core once the moved decision | the rust package; probe | |
| Close a module that performs no I/O | `reference/attributes/diagnostics.html#r-attributes.diagnostics.lint.forbid` | but also forbids changing the lint level afterwards |

### Git in tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| A program given another repository's path removes | [githooks][githooks], DESCRIPTION; [git rev-parse][git-rev-parse], Options for Files; `std/process/struct.Command.html`, `Command::env_remove` | foreign_desc=$(unset $(git rev-parse --local-env-vars); git -C ../foreign-repo describe) |

## async-io.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Keep `await` in the shell. A retry | `nextest AGENTS.md:120` | Use async for I/O and concurrency, keep other code synchronous. |

### What a dropped future leaves behind

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Put one `tokio::time::timeout` around a whole attempt | `tokio/tokio/src/time/timeout.rs:25`; `tokio/tokio/src/runtime/task/join.rs:35`; `tokio/tokio/src/process/mod.rs:202`; 5 more | it is possible for the future to complete and exceed the timeout _without_ returning an error |
| Run writes of a server's handler that | [axum 1094][axum], Replies: 1 comment 2 replies; [RFD 397][rfd397], Risks in Omicron | hyper will stop calling `poll` and drop the response future |
| In `select!`, await only calls that lose | `tokio/tokio/src/macros/select.rs:119`; `tokio/tokio/src/sync/mpsc/bounded.rs:783`; `tokio/tokio/src/macros/select.rs:225`; 5 more | The following methods are not cancellation safe and can lead to loss of data: |
| To keep a future across rounds, spawn | [RFD 609][rfd609], In general | be extremely careful that the task never stops polling a future that it previously started polling |
| Check again after an `.await` what you | `nomicon/races.html`, "Data Races and Race Conditions"; [RFD 400][rfd400], Cancel correctness; [RFD 397][rfd397], Example with Mutexes; 2 more | However Rust does not prevent general race conditions. |
| Let no guard live across an `.await`. | `tokio/tokio/src/sync/mutex.rs:26`; `tokio/tokio/src/sync/mutex.rs:33`; `vector RUST_STYLE.md:201`; 4 more | it is ok and often preferred to use the ordinary `Mutex` from the standard library in asynchronous code |

### Tasks

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Bound the number of running tasks, and | [Channels][channels], Backpressure and bounded channels; [Async Book][async-book], Structured and unstructured idioms; `tokio/tokio/src/runtime/builder.rs:1320`; 2 more | take care to ensure the total amount of concurrency is bounded |
| Start several tasks in a `JoinSet` and | `tokio/tokio/src/task/join_set.rs:20`; [RFD 609][rfd609], When using Stream | The set is not ordered, and the tasks will be returned in the order they complete. |
| End tasks that write or flush by | `tokio/tokio/src/task/join_set.rs:371`; `tokio/tokio/src/task/mod.rs:146`; `rust-book/src/ch17-02-concurrency-with-async.md:72`; 4 more | Aborts all tasks and waits for them to finish shutting down. |
| Run blocking calls and long computation in | `tokio/tokio/src/runtime/builder.rs:603`; `tokio/tokio/src/task/blocking.rs:98`; [Blocking][ryhl-blocking], Async: What is blocking?; 7 more | The default value is 512. |

### Channels

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Use a bounded `mpsc` for work, `oneshot` | `tokio/tokio/src/sync/mpsc/unbounded.rs:93`; FoundationDB `design/coroutines.md:144`; `tokio/tokio/src/sync/mod.rs:285`; 4 more | Using an `unbounded` channel has the ability of causing the process to run out of memory. |
| Return a failed receive, and a failed | `tokio/tokio/src/sync/mpsc/bounded.rs:771`; `std/sync/mpsc/index.html`, "Disconnection" | The error includes the value passed to `send`. |
| Say what happens when nobody waits for | [`unused_result_ok`](https://rust-lang.github.io/rust-clippy/rust-1.100.0/index.html#unused_result_ok); `zed AGENTS.md:8` | it only silences the warning caused by #[must_use] on the Result. |

### Traits

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write the bound into a trait whose | [`async fn` in traits][afit], `async fn` in public traits; `codex AGENTS.md:24`; `ms:2361`; 1 more | Since users cannot add bounds later, the error message is saying that you as a trait author need to make a choice |
| Such a trait has no `dyn`. For | `reference/items/traits.html#r-items.traits.dyn-compatible.associated-functions`; [`async fn` in traits][afit], Dynamic dispatch; [async-trait][async-trait], Explanation | Not be an `async fn` (which has a hidden `Future` type). |
| Take a callback that borrows and awaits | `reference/types/closure.html#r-type.closure.async.traits.fn-family` | If the async closure is lending to its `Future`, then `FnMut` and `Fn` are not implemented. |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Test timers with `#[tokio::test(start_paused = true)]` and | `tokio/tokio/src/time/clock.rs:122`; `tokio/tokio-macros/src/lib.rs:237`; `tokio/tokio/src/time/clock.rs:99` | If time is paused and the runtime has no work to do, the clock is auto-advanced to the next pending timer. |
| Assert `elapsed >= limit`, never equality. Order | `tokio/tokio/src/task/yield_now.rs:33`; `rustfs implementation.md:78`; `fast README.md:210`; 1 more | your program should be correct no matter which order the runtime polls your tasks in |
| Test each answer that can come late | follows from each channel's documentation | |

## unsafe.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Use the safe operation first: `get`, `fill` | `ms:867`; `scrc gui_2jjWUoF1teOY.rst:19`; `chromium unsafe.md:78`; 2 more | Macros should only be used if no other viable solution exists |

### Unsafe

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Keep unsafe code in one small module | `nomicon/working-with-unsafe.html`, "Working with Unsafe"; `nomicon/safe-unsafe-meaning.html`, "How Safe and Unsafe Interact"; `catalyst rust.md:358`; 3 more | the only bullet-proof way to limit the scope of unsafe code is at the module boundary with privacy. |
| Make a safe function sound for every | `reference/behavior-considered-undefined.html#r-undefined.soundness`; `std/keyword.unsafe.html`, "The different meanings of unsafe"; `ms:489`; 3 more | if `unsafe` code can be misused by safe code to exhibit undefined behavior, it is unsound. |
| Check unconditionally: a release build leaves `debug_assert!` | `std/macro.debug_assert.html`, page head; `std/macro.assert.html`, page head; `arrow-rs AGENTS.md:59`; 2 more | An optimized build will not execute `debug_assert!` statements unless `-C debug-assertions` is passed to the compiler. |
| Trust no `Ord`, `len`, `Clone` or closure | `nomicon/safe-unsafe-meaning.html`, How Safe and Unsafe Interact; `std/cmp/trait.Ord.html`, page head; `nomicon/exception-safety.html`, `Vec::push_all`; 5 more | It can trust Safe Rust it is a client of, but it cannot trust Safe Rust chosen or supplied by its clients. |
| Name in `// SAFETY:` the fact relied | `wasmtime coding-guidelines.md:349`; `tock UnsafeCode.md:101`; `nautilus rust.md:942`; 3 more | comment explaining why it's safe to have this block. It should be possible to verify this comment with local reasoning |
| Give `from_raw_parts` a non-null, aligned pointer even | `std/slice/fn.from_raw_parts.html`, "Safety"; `nomicon/what-unsafe-does.html`, "What Unsafe Rust Can Do"; `std/slice/fn.from_raw_parts_mut.html`, "Safety"; 4 more | data` must be non-null and aligned even for zero-length slices or slices of ZSTs. |
| Borrow a view as a slice. Tie | `nomicon/unbounded-lifetimes.html`, "Unbounded Lifetimes"; `ms:418`; `std/marker/struct.PhantomData.html`, "Unused lifetime parameters"; 1 more | Given a function, any output lifetimes that don’t derive from inputs are unbounded. |
| Write `unsafe impl Send` or `Sync` only | `nomicon/send-and-sync.html`, "Send and Sync"; `ms:417`; `anssi standard.md:57`; 3 more | Incorrectly implementing Send or Sync can cause Undefined Behavior. |
| Call `assume_init` only where every path has | `std/mem/union.MaybeUninit.html`, `MaybeUninit::assume_init`; `nomicon/exception-safety.html`, "Exception Safety"; `nomicon/unchecked-uninit.html`, Unchecked Uninitialized Memory; 3 more | Calling this when the content is not yet fully initialized causes immediate undefined behavior. |
| Zeroed memory is no valid reference, `NonZero` | `std/mem/fn.zeroed.html`, page head; `reference/behavior-considered-undefined.html#r-undefined.validity.enum`; `reference/behavior-considered-undefined.html#r-undefined.validity.char`; 3 more | it is not valid for reference types (`&T`, `&mut T`) or function pointers. |
| Use `get_unchecked` only after a measurement of | `arrow-rs AGENTS.md:59`; `ms:437`; [WB 2](https://canonical.github.io/rust-best-practices/print.html); 1 more | Use `unsafe` only when a benchmark shows a gain over the safe version on the path downstream callers use. |
| Test empty buffers, zero-sized types and the | `catalyst rust.md:379`; [ER Item 16](https://effective-rust.com/unsafe.html); `nomicon/exotic-sizes.html`, "Zero Sized Types (ZSTs)"; 1 more | unsafe code must be tested with Miri. |

### Foreign functions

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write `unsafe extern "C" { … }` | `edition-guide/rust-2024/unsafe-extern.html`, "Summary"; `reference/items/external-blocks.html#r-items.extern.fn.safety`; `scrc gui_ZDLZzjeOwLSU.rst:24` | extern` blocks must now be marked with the `unsafe` keyword. |
| Write `#[unsafe(no_mangle)]`, and the same for `export_name` | `reference/attributes.html#r-attributes.safety`; `reference/abi.html#r-abi.no_mangle.unsafe`; `scrc gui_ZDLZzjeOwLSU.rst:24`; 1 more | The following attributes are unsafe: |
| Generate the declarations with `bindgen`, and the | `nomicon/ffi.html`, "Calling foreign functions"; `nomicon/other-reprs.html`, "repr(C)"; `reference/type-layout.html#r-layout.repr.rust.unspecified`; 4 more | the Rust compiler cannot check if the declaration is correct |
| Take a C enum as its integer | `reference/type-layout.html#r-layout.repr.c.enum`; `nomicon/ffi.html`, The “nullable pointer optimization”; `anssi unsafe/ffi.md:480`; 1 more | using a field-less enum in FFI to model a C `enum` is often wrong. |
| Free memory on the side that allocated | `anssi unsafe/ffi.md:638`; `nautilus ffi.md:60`; [ER Item 34](https://effective-rust.com/ffi.html) | A single language is responsible for both allocation and deallocation of data |
| Catch a panic inside an `extern "C"` | `nomicon/ffi.html`, FFI and unwinding; `releases.md` L2658, 1.81, Language: "Abort on uncaught panics in `extern "C | If you are writing Rust code that may panic, and you don’t wish to abort the process if it panics, you must use `catch_unwind |
| Detect a CPU feature before the call | `reference/attributes/codegen.html#r-attributes.codegen.target_feature.target-ub` | It is undefined behavior to call a function that is compiled with a feature that is not supported on the current platform |
| Take `&raw mut X` of a `static` | `edition-guide/rust-2024/static-mut-references.html`, "Raw pointers" | example_ffi(&raw mut STATE); |

### Macros

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Bind each input expression once and use | [ER Item 28](https://effective-rust.com/macros.html); `reference/macros-by-example.html#r-macro.decl.meta.transcription` | beware of repeated use of the argument in the macro |
| Parenthesize a `$($t:tt)*` and an interpolated `syn::Expr` | `reference/macros-by-example.html#r-macro.decl.transcription.fragment`; `reference/procedural-macros.html#r-macro.proc.token.conversion.to-proc_macro` | matchers in the second macro will see an opaque AST of the fragment type |
| Reach the own crate by `$crate::`, everything | `reference/macros-by-example.html#r-macro.decl.hygiene.crate`; `reference/procedural-macros.html#r-macro.proc.hygiene`; `reference/macros-by-example.html#r-macro.decl.hygiene.vis`; 3 more | It refers to the crate defining the macro |
| Pass on `$(#[$attribute:meta])*` and `$visibility:vis`, for the | `reference/macros-by-example.html#r-macro.decl.meta.specifier`; `fuchsia api/rust.md:78`; api-guidelines/src/macros.md:85 C-MACRO-ATTR; 1 more | a possibly empty Visibility qualifier |
| Put an arm that starts with `const` | `edition-guide/rust-2024/macro-fragment-specifiers.html`, "Details"; `reference/macros-by-example.html#r-macro.decl.transcription.intro` | In the 2024 Edition, `expr` specifiers now also match `const` and `_` expressions. |
| Carry the generics, bounds and lifetimes of | `serde/serde_derive/src/bound.rs:8`; `reference/attributes/derive.html#r-attributes.derive.intro` | Remove the default from every type parameter because in the generated impls they look like associated types |
| Return `syn::Error::new_spanned(…).to_compile_error()` from a procedural macro. Turn | `reference/procedural-macros.html#r-macro.proc.error`; `serde/serde_derive/src/internals/ctxt.rs:37`; `serde/Cargo.toml:19` | The first is to panic. The second is to emit a `compile_error` macro invocation. |
| Test an exported macro from a second | `edition-guide/editions/advanced-migrations.html`, "Migrating macros"; api-guidelines/src/macros.md:104 C-ANYWHERE; `serde/test_suite/tests/test_serde_path.rs:11` | You may also want to test the macros by importing and using them in crates from multiple editions |

## modernization.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Use what `rust-version` in `Cargo.toml` allows, and | `swc AGENTS.md:120`; [ER Item 32](https://effective-rust.com/ci.html); cargo/guide/continuous-integration.html, "Verifying `rust-version`"; 1 more | Do not rely on Rust language features or standard library APIs newer than the MSRV unless the change intentionally raises the MSRV. |

### New in the standard library

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Lazy static \| `LazyLock`, not `lazy_static` or | `std/sync/struct.LazyLock.html`, "Poisoning"; `releases.md` L2832, 1.80, Stabilized APIs; `vector RUST_STYLE.md:217`; 2 more | A key difference, however, is that poisoning in `LazyLock` is unrecoverable. |
| Lock a file \| `File::try_lock`, match `TryLockError::WouldBlock` | `std/fs/struct.File.html`, `File::try_lock` | Returns `Err(TryLockError::WouldBlock)` if a different lock is already held on this file |
| Take the last item if \| `Vec::pop_if` | `releases.md` L1915, 1.86, Stabilized APIs | Vec::pop_if |
| Take matching items out \| `Vec::extract_if(.., f)` | `std/vec/struct.Vec.html`, `Vec::extract_if`; `releases.md` L1728, 1.87, Stabilized APIs; `redb/src/table.rs:160` | then the remaining elements will be retained. |
| Windows of a fixed size \| `array_windows::<N>()` | `releases.md` L804, 1.94, Stabilized APIs | array_windows |
| One layer of `Result` \| `Result::flatten` \| | `std/result/enum.Result.html`, `Result::flatten` | Flattening only removes one level of nesting at a time |
| Clean up on every exit \| `std::mem::DropGuard::new(value` | `std/mem/struct.DropGuard.html`, page head; patterns/src/idioms/dtor-finally.md:7 | Wrap a value and run a closure when dropped. |
| An error that cannot happen \| `let` | `std/convert/type.Infallible.html`, page head; `reference/types/never.html#r-type.never.intro` | it is preferred to use `!` directly unless targeting older Rust versions. |
| Integer to text without a `String` \| | `std/primitive.i32.html`, `i32::format_into` | This method can be used to convert integers to strings without involving the dynamic dispatch that using `Display` would. |
| Assert a variant \| `use core::assert_matches;` \| | `std/macro.assert_matches.html`, page head | it can print the debug representation of the actual value shape that did not meet expectations |
| Choose by configuration \| `cfg_select! { unix` | `reference/conditional-compilation.html#r-cfg.cfg_select.first-arm` | cfg_select` expands to the payload of the first arm whose configuration predicate evaluates to true. |
| A condition in a pattern \| `if` | `edition-guide/rust-2024/let-chains.html`, "Summary"; `releases.md` L622, 1.95, Language; `reference/expressions/loop-expr.html#r-expr.loop.while.exit` | Starting with the 2024 Edition, it is now allowed to have chaining of `let` expressions inside `if` and `while` condition operands |
| A supertrait object \| `&dyn Dog` coerces | `releases.md` L1854, 1.86, Language | Stabilize upcasting trait objects to supertraits. |
| Not stable: `OnceLock::get_or_try_init`, bounds such as `S` | `std/sync/struct.OnceLock.html`, `OnceLock::get_or_try_init`; `reference/items/traits.html#r-items.traits.dyn-compatible.associated-functions`; [`async fn` in traits][afit], Dynamic dispatch | This is a nightly-only experimental API. |

### Edition 2024

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| A returned `impl Trait` borrows from every | `edition-guide/rust-2024/rpit-lifetime-capture.html`, "Details"; `reference/types/impl-trait.html#r-type.impl-trait.generic-capture.precise.constraint-lifetime`; `reference/types/impl-trait.html#r-type.impl-trait.generic-capture.precise.constraint-single`; 2 more | are implicitly captured when the `use<..>` bound is not present. |
| Temporaries of an `if let` drop before | `reference/destructors.html#r-destructors.scope.temporary.edition2024` | if let` temporaries are dropped before the `else` block, and temporaries of tail expressions of blocks are dropped immediately after the tail expression is evaluated. |
| `std::env::set_var` is `unsafe`: set the child's environment | `std/env/fn.set_var.html`, "Safety"; `codex AGENTS.md:214` | To pass an environment variable to a child process, you can instead use `Command::env`. |
| `gen` is a keyword: `r#gen`. | `edition-guide/rust-2024/gen-keyword.html`, "Summary" | gen` is a reserved keyword. |
| `Future` is in the prelude: an own | `edition-guide/rust-2024/prelude.html`, "Summary" | The `Future` and `IntoFuture` traits are now part of the prelude. |
| Write no `mut`, `ref` or `&` inside | `edition-guide/rust-2024/match-ergonomics.html`, "Summary" | is only allowed within a pattern when the pattern leading up to that binding is fully explicit |

### Migrate an edition

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| On a clean tree and still under | `edition-guide/editions/advanced-migrations.html`, "Migrating a large project or workspace" | cargo fix` can only work with a single configuration at a time. |
| Review the result. It turns `if let` | `edition-guide/rust-2024/temporary-if-let-scope.html`, "Migration"; `edition-guide/rust-2024/newly-unsafe-functions.html`, "Migration"; `edition-guide/rust-2024/temporary-tail-expr-scope.html`, Migration; 2 more | it is recommended that you review all of the changes of `if let` to `match |
| Set `edition = "2024"` in `[workspace.package]` and | `edition-guide/rust-2024/cargo-resolver.html`, "Details"; `ms:1554`; cargo/reference/workspaces.html, "PROJECT_DIR/hello_world/Cargo.toml" | you will still need to explicitly set the `resolver` field in the `[workspace]` definition |
| Run the gate and the doctests. | `edition-guide/editions/advanced-migrations.html`, "Documentation tests" | cargo fix` is not able to update documentation tests. |


## Names of the sources

| Name | Where |
| --- | --- |
| anssi | [Secure Rust Guidelines](https://github.com/ANSSI-FR/rust-guide) |
| aptos | [Secure coding](https://github.com/aptos-labs/aptos-core/blob/main/RUST_SECURE_CODING.md) |
| AWS | [Timeouts, retries, and backoff with jitter](https://aws.amazon.com/builders-library/timeouts-retries-and-backoff-with-jitter/); [Exponential Backoff And Jitter](https://aws.amazon.com/blogs/architecture/exponential-backoff-and-jitter/); [retries in the SDK for Rust](https://docs.aws.amazon.com/sdk-for-rust/latest/dg/retries.html) |
| Bernhardt Boundaries | https://www.rubyevents.org/talks/boundaries |
| Bernhardt FCIS | https://www.destroyallsoftware.com/screencasts/catalog/functional-core-imperative-shell |
| Book 18.3 | `rust-book/src/ch18-03-oo-design-patterns.md` |
| Book 20.3 | `rust-book/src/ch20-03-advanced-types.md` |
| Book 6.3 | `rust-book/src/ch06-03-if-let.md` |
| Book 9.3 | `rust-book/src/ch09-03-to-panic-or-not-to-panic.md` |
| cargo | [Cargo's guide for contributors](https://doc.crates.io/contrib/) |
| Cargo | [rust-lang/cargo](https://github.com/rust-lang/cargo) @64e6e5bc `src/` |
| Cargo dependencies | `cargo/reference/specifying-dependencies.html` |
| Cargo features | `cargo/reference/features.html` |
| Cargo workspaces | `cargo/reference/workspaces.html` |
| catalyst | [Rust style guide](https://github.com/cardano-foundation/catalyst-engineering/blob/main/style-guides/rust.md) |
| chromium | [`docs/rust`](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/rust) |
| cliffle | https://cliffle.com/blog/rust-typestate/ |
| Cockburn | https://alistair.cockburn.us/hexagonal-architecture/ |
| corrode defensive | https://corrode.dev/blog/defensive-programming/ |
| corrode local | https://corrode.dev/blog/local-reasoning-in-rust/ |
| corrode pitfalls | https://corrode.dev/blog/pitfalls-of-safe-rust/ |
| CR confusion | `comprehensive-rust/src/idiomatic/leveraging-the-type-system/newtype-pattern/semantic-confusion.md` |
| CR typestate | `comprehensive-rust/src/idiomatic/leveraging-the-type-system/typestate-pattern/typestate-example.md` |
| crux | `crux/docs/src/` @692b4b1a; the counter example's `model/` on GitHub |
| diem | [Secure coding](https://github.com/aptos-labs/aptos-core/blob/main/RUST_SECURE_CODING.md) |
| Elm | [guide.elm-lang.org](https://guide.elm-lang.org/effects/) |
| Embedded typestate | `embedded-book/src/static-guarantees/typestate-programming.md` |
| fast | [rust-style](https://github.com/fast/rust-style) |
| Firezone | https://www.firezone.dev/blog/sans-io |
| FoundationDB | [apple/foundationdb](https://github.com/apple/foundationdb) @98ec30ab; [SIGMOD paper](https://www.foundationdb.org/files/fdb-paper.pdf) |
| fuchsia | [fuchsia.dev, Rust](https://fuchsia.dev/fuchsia-src/development/languages/rust) |
| G-Research | https://www.gresearch.com/news/in-praise-of-dry-run/ |
| gen_statem | [erlang/otp](https://github.com/erlang/otp) @297479a5 `system/doc/design_principles/statem.md` |
| google | [Rust Style Guide](https://google.github.io/styleguide/rustguide.html) |
| h11 | `h11/` @db194cfc |
| har | [High Assurance Rust](https://github.com/tnballo/high-assurance-rust) |
| Harper | https://existentialtype.wordpress.com/2011/03/15/boolean-blindness/ |
| iroh-blobs | [n0-computer/iroh-blobs](https://github.com/n0-computer/iroh-blobs) @b798eea7 `src/get.rs` |
| Kashitsyn plan | https://mmapped.blog/posts/29-plan-execute.html |
| Kashitsyn types | https://mmapped.blog/posts/25-domain-types.html |
| King 2019 | `lexi-lambda/blog/posts/2019-11-05-parse-don-t-validate.md` |
| King 2020 axioms | `lexi-lambda/blog/posts/2020-08-13-types-as-axioms-or-playing-god-with-static-types.md` |
| King 2020 names | `lexi-lambda/blog/posts/2020-11-01-names-are-not-type-safety.md` |
| King follow-up | https://lexi-lambda.github.io/blog/2020/01/19/no-dynamic-type-systems-are-not-inherently-more-open/ |
| kpreid | https://users.rust-lang.org/t/modern-rust-project-layouts/137003 |
| matklad abstraction | https://matklad.github.io/2020/08/15/concrete-abstraction.html |
| matklad errors | https://matklad.github.io/2025/11/06/error-codes-for-control-flow.html |
| matklad index | `matklad/content/posts/2018-06-04-newtype-index-pattern.dj` |
| matklad partial | https://matklad.github.io/2025/08/08/partially-matching-zig-enums.html |
| matklad test | https://matklad.github.io/2021/05/31/how-to-test.html |
| matklad workspaces | `matklad/content/posts/2021-08-22-large-rust-workspaces.dj` |
| minikin | https://minikin.me/blog/typestate-in-rust/ |
| Minsky | https://blog.janestreet.com/effective-ml-revisited/ |
| mitmproxy | [Mitmproxy's new proxy core](https://www.mitmproxy.org/posts/new-proxy-core/) |
| ms | [Pragmatic Rust Guidelines](https://microsoft.github.io/rust-guidelines/agents/all.txt), `microsoft-rust-guidelines/src/` |
| nautilus | [Developer guide](https://github.com/nautechsystems/nautilus_trader/tree/HEAD/docs/developer_guide) |
| nextest | [nextest-rs/nextest](https://github.com/nextest-rs/nextest) @92865d0d `nextest-runner/src/runner/dispatcher.rs` |
| parquet | [apache/arrow-rs](https://github.com/apache/arrow-rs) @afdb15f8 `parquet/src/` |
| pingcap | [Style guide](https://github.com/pingcap/style-guide/tree/HEAD/docs/rust) |
| podcast | [sans-io: meh](https://sdr-podcast.com/episodes/sans-io-meh/) |
| Polar Signals | [DST in Rust](https://www.polarsignals.com/blog/posts/2025/07/08/dst-rust) |
| Project Primer | https://rustprojectprimer.com/organization/workspace.html |
| qdrant | https://github.com/qdrant/qdrant/blob/HEAD/.github/review-rules.md |
| quickwit | https://github.com/quickwit-oss/quickwit/blob/HEAD/CODE_STYLE.md |
| quinn | `quinn/quinn-proto/src/` @72f03d46 |
| ra architecture | `rust-analyzer/docs/book/src/contributing/architecture.md` |
| ra style | `rust-analyzer/docs/book/src/contributing/style.md` |
| rc-zip | [bearcove/rc-zip](https://github.com/bearcove/rc-zip) @0ace5a7f; [The case for sans-io](https://fasterthanli.me/articles/the-case-for-sans-io) |
| Reference must_use | `reference/attributes/diagnostics.html` |
| Reference proc macro | `reference/procedural-macros.html` |
| reth | https://github.com/paradigmxyz/reth/blob/HEAD/.agents/skills/reth-rust-style/SKILL.md |
| RFC | [5389 §7.2.1](https://www.rfc-editor.org/rfc/rfc5389#section-7.2.1), [8489 §6.2.1](https://www.rfc-editor.org/rfc/rfc8489#section-6.2.1), [9110 §9.2.2 and §10.2.3](https://www.rfc-editor.org/rfc/rfc9110#section-10.2.3) |
| RFC 2008 | https://rust-lang.github.io/rfcs/2008-non-exhaustive.html |
| rfl | [Rust for Linux](https://github.com/torvalds/linux/tree/master/Documentation/rust) |
| rustfs | https://github.com/rustfs/rustfs/blob/HEAD/.agents/references/implementation.md |
| rustls | [rustls/rustls](https://github.com/rustls/rustls) v0.23.32 `conn/unbuffered.rs`; main @e3b09eeb |
| RUSTSEC-2022-0035 | https://rustsec.org/advisories/RUSTSEC-2022-0035.html |
| Sans-I/O | https://sans-io.readthedocs.io/how-to-sans-io.html |
| sans-io docs | [sans-io.readthedocs.io](https://sans-io.readthedocs.io/how-to-sans-io.html) |
| scrc | [Safety-Critical Rust Coding Guidelines](https://github.com/rustfoundation/safety-critical-rust-coding-guidelines) |
| Seemann 2017 | `ploeh/_posts/2017-02-02-dependency-rejection.html` |
| Seemann 2018 | `ploeh/_posts/2018-11-19-functional-architecture-a-definition.html` |
| Seemann 2020 | `ploeh/_posts/2020-03-02-impureim-sandwich.html` |
| Seemann interfaces | https://blog.ploeh.dk/2010/12/02/Interfacesarenotabstractions/ |
| Seemann names | https://blog.ploeh.dk/2020/11/23/good-names-are-skin-deep/ |
| serde | https://serde.rs/container-attrs.html |
| servo | https://github.com/servo/book/blob/HEAD/src/contributing/style-guide.md |
| Skyframe | [bazelbuild/bazel](https://github.com/bazelbuild/bazel) @fdd85c86 `SkyFunction.java` |
| SRE | [Addressing Cascading Failures](https://sre.google/sre-book/addressing-cascading-failures/), [Handling Overload](https://sre.google/sre-book/handling-overload/) |
| std From | `std/convert/trait.From.html` |
| std OpenOptions | `std/fs/struct.OpenOptions.html` |
| std SendError | `std/sync/mpsc/struct.SendError.html` |
| str0m | `str0m/` @032f8335 |
| swatinem | [Finding a usable sans-io pattern](https://swatinem.de/blog/sans-io-pattern/) |
| TigerBeetle | [tigerbeetle/tigerbeetle](https://github.com/tigerbeetle/tigerbeetle) @aea893f0; [Simulation Testing For Liveness](https://tigerbeetle.com/blog/2023-07-06-simulation-testing-for-liveness/) |
| tob | [Testing Handbook, Rust](https://appsec.guide/docs/languages/rust/gotchas-and-footguns/) |
| tock | https://github.com/tock/tock/blob/HEAD/doc/UnsafeCode.md |
| Token types | https://google.github.io/comprehensive-rust/idiomatic/leveraging-the-type-system/token-types.html |
| vector | https://github.com/vectordotdev/vector/blob/HEAD/docs/RUST_STYLE.md |
| wasmtime | [Coding guidelines](https://github.com/bytecodealliance/wasmtime/blob/main/docs/contributing-coding-guidelines.md) |
| Wayne | https://www.hillelwayne.com/post/constructive/ |
| websockets | [howto/sansio](https://websockets.readthedocs.io/en/16.1.1/howto/sansio.html) 16.1.1 |
| withoutboats | [without.boats/blog](https://without.boats/blog/let-futures-be-futures/): let-futures-be-futures, poll-progress, futures-unordered, why-async-rust, poll-next |
| Wlaschin dep 1 | `fsharp-for-fun-and-profit/content/posts/dependencies/index.md` |
| Wlaschin dep 2 | `fsharp-for-fun-and-profit/content/posts/dependencies-2/index.md` |
| Wlaschin dep 5 | `fsharp-for-fun-and-profit/content/posts/dependencies-5/index.md` |
| Wlaschin DTO | `fsharp-for-fun-and-profit/content/posts/serializing-your-domain-model/index.md` |
| Wlaschin DUs | `fsharp-for-fun-and-profit/content/posts/designing-with-types-single-case-dus/index.md` |
| Wlaschin ROP | `fsharp-for-fun-and-profit/content/posts/against-railway-oriented-programming/index.md` |
| Wlaschin states | `fsharp-for-fun-and-profit/content/posts/designing-with-types-representing-states/index.md` |

[afit]: https://blog.rust-lang.org/2023/12/21/async-fn-rpit-in-traits/
[anyhow]: https://docs.rs/anyhow/1.0.105/anyhow/
[async-book]: https://rust-lang.github.io/async-book/print.html
[async-trait]: https://docs.rs/async-trait/0.1.92/async_trait/
[axum]: https://github.com/tokio-rs/axum/discussions/1094
[boats-cleanup]: https://without.boats/blog/asynchronous-clean-up/
[channels]: https://tokio.rs/tokio/tutorial/channels
[framing]: https://tokio.rs/tokio/tutorial/framing
[git]: https://git-scm.com/docs/git
[git-config]: https://git-scm.com/docs/git-config
[git-rev-parse]: https://git-scm.com/docs/git-rev-parse
[githooks]: https://git-scm.com/docs/githooks
[insta]: https://docs.rs/insta/1.49.0/insta/
[println]: https://doc.rust-lang.org/std/macro.println.html
[prop-limits]: https://proptest-rs.github.io/proptest/proptest/limitations.html
[prop-persist]: https://proptest-rs.github.io/proptest/proptest/failure-persistence.html
[rand-seeding]: https://rust-random.github.io/book/guide-seeding.html
[rand-std]: https://docs.rs/rand/0.10.5/rand/rngs/struct.StdRng.html
[rfd397]: https://rfd.shared.oxide.computer/rfd/0397
[rfd400]: https://rfd.shared.oxide.computer/rfd/0400
[rfd609]: https://rfd.shared.oxide.computer/rfd/0609
[ryhl-blocking]: https://ryhl.io/blog/async-what-is-blocking/
[serde-container]: https://serde.rs/container-attrs.html
[serde-lifetimes]: https://serde.rs/lifetimes.html
[thiserror]: https://docs.rs/thiserror/2.0.24/thiserror/
[trybuild]: https://docs.rs/trybuild/1.0.128/trybuild/
