---
paths: "**/*.rs, **/Cargo.toml"
---

# Rust Style Guide

Put the four rules before everything else here, before the style of existing code and convenience. They hold for the code the task touches; name what breaks them elsewhere and leave it. Where one does not seem to fit, decide yourself, stay as close to it as the case allows, and say so in your report.

Read [async](async-io.md) before code that awaits, [unsafe](unsafe.md) before `unsafe`, a foreign function or a macro, and [versions](modernization.md) before you change the edition or add a crate for something `std` may have. The examples leave out the docs that the gate asks for. Check with `hk check --all`; without the rust package with `cargo clippy --workspace --all-targets -- -D warnings` and `cargo test --workspace`.

## 1. Model the domain in types and functions

- Name each concept with a type in the domain's words: `struct Cents(u64)`, not `u64` or `type Cents = u64`.
- Write each workflow as a function from one state to the next.
- Give each feature that decides something a pure crate, its core. Code that only passes data on, such as a client for one API, has none.

## 2. Make illegal states unrepresentable

- Write one struct per state with exactly the data that state has, not a flag, a status field or options that are `Some` together, in private buffers too. Use an enum over them only where one of several can occur. A fact that rules out no transition, such as `insured: bool`, stays a field, also where Clippy counts more than three.
- Let a transition take `self`, never `&mut self`; moving a state costs nanoseconds. One that is refused gives the state back in its error, unless nothing uses it afterwards, as with records that the program reads anew at its next start. Box the state where Clippy finds the error or an enum variant too large.
- Take a state out of its collection for a transition, and put back what comes out, a refused state too.
- Where one operation may only follow another, let the second take a proof: a type with a private field, no public constructor and no `Clone`, that only the first returns.
- Keep fields public while every combination is legal. Make them private once one constrains another, and put the type in a module with only the functions that build it: all code in its module can build and change it.
- Prefer a structure that cannot hold the bad value, `{ first: Shelf, rest: Vec<Shelf> }`, to a wrapper that checked for it. An arm for a case that cannot happen shows a type that is too weak: change the type, and add no error variant and no default for it. Where no type can say it, as for an id looked up or a checked sum, return the `None`. Store no fact twice: compute a total from its lines, and keep two sets that exclude each other as one map.
- Represent a state that is unwanted but legal, such as a parcel past its return date, and let a decision handle it.
- Write two modes as an enum, not as a `bool` argument.
- Name every variant of your own enums where a new one would need a decision, inside a tuple, `Option` or `Result` too. That rules out `_`, `other`, `matches!`, `if let`, `let else` and `==`; Clippy reports few of them. An `Option` or `Result` without such an enum may take them, and a foreign open enum such as `io::ErrorKind` takes `==`.
- Name every field you can see of your own structs and variants as well, `let Self { a, b: _b } = self` or `Refused { on: _on } =>` where one is unused, in a trait written by hand and in a conversion too, and write no `..Default::default()`. A field added later is otherwise left out without a word. An arm with several patterns cannot bind `_on`: write `{ on: _ }` there. In a shell Clippy reports that and `{ .. }`, so split the arm; where a variant's fields seldom matter, keep them in a struct and write `Refused(_)`.
- Leave `#[non_exhaustive]` off, except in a published API.
- Derive `Debug, PartialEq, Eq` on every state, input and result, and put `#[must_use]` on the type, not on a function that returns it directly.

```rust
#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct Stored { pub tracking: TrackingNumber, pub compartment: Compartment, pub code: PickupCode }

/// The code has matched, so the door may open: the locker driver takes `&Opening`.
#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct Opening(Stored);

#[derive(Debug, PartialEq, Eq)]
pub struct WrongCode(pub Stored);

impl Stored {
    pub fn collect(self, presented: &PickupCode) -> Result<Opening, WrongCode> {
        if self.code == *presented { Ok(Opening(self)) } else { Err(WrongCode(self)) }
    }
}
```

## 3. Parse, don't validate

- Parse once, at the boundary, into a type with a private field, through `FromStr` or `TryFrom`. Write a `new` that cannot fail only where every value of the inner type is legal. A check that returns `bool` or `()` loses what it learned, and `parse().unwrap_or_default()` makes bad input legal.
- Take the parsed type as the parameter and check nothing again. A domain function, parsers aside, that returns an error for malformed input has a parameter that is too weak.
- Derive no `Default` on a parsed type, and `Deserialize` only with `#[serde(try_from = "String")]` where there is no core: otherwise both fill private fields without the parser. Give out no `&mut` to its inside.
- Deserialize into a record of primitives in the adapter and convert it with `TryFrom`; write with `From<&T>`. Read older formats in this one conversion. Read a foreign format no more precisely than its owner promises: an id that comes as text stays text, as `TicketId(String)`, and an unknown value becomes a variant. The core has no serde.
- Keep the parser and the writer of a format in the core, on bytes in memory, when the format says what to read next or its size limits what fits.
- Implement `From` only where every input converts, and `Deref` only for smart pointers and guards. Perform no I/O in them, in `Default` or in `Display`.
- Index, slice, convert and calculate with the forms that return `Option` or `Result`, `get`, `split_at_checked`, `try_from`, `checked_add`: in a core always, even where the bounds rule an overflow out, elsewhere on whatever came from outside. Clippy asks for them in a core only, casts aside, and nowhere reports the panic in `insert`, `remove`, `drain`, `split_off`, `copy_from_slice`, `chunks(0)`, `clamp`, `pow`, `abs`, `<<` or an `assert!` in a private function.
- Check a number from the input against a constant before it sizes `vec![0; n]` or `with_capacity(n)`, and limit the depth of nested input: recursion and the drop of a deep value both abort.

## 4. Functional core, imperative shell

- Hand a decision every value it needs, today's date, random values and bytes read included. It returns what to do, or what else it needs.
- Let the shell branch only on what the core returned, on whether its own I/O failed, and on `--dry-run` or the user's answer to a plan. The default and the limits of a setting are decisions as well: the core's parser holds them.
- Give the public functions of a core data only: no port trait such as `Clock`, no closure, `impl Trait`, trait object, reader or future, and no `async fn`.
- Write no trait for behavior with one implementation, in the shell either; a fake that tests the shell is the second.
- In a core, return what a private function changes, instead of filling `effects: &mut Vec<Effect>`.
- Make every decision that could call a write off before the write. Writes that belong together come out as one plan, which `--dry-run` prints; a question to the user comes between plan and act.
- What was read can change before the write. Let the write check it, or hold one lock from the read to the write, in a database `SELECT … FOR UPDATE` or a serializable transaction. For a file, open it or call `File::create_new` and match the error: `exists()` is out of date at once, and says `false` without permission too.
- Look in review for what no lint sees: in a core, code under a `cfg`, and without the rust package a cell, an atomic, `log` or `tracing`; elsewhere a static that changes, the order of a `HashMap` in a result, a helper in another module that performs I/O.

Take the first shape that fits. A program that runs once seldom needs more than the first. The other two are cores that wait, also called sans-I/O: the same workflow, cut where it needs the world.

| When | Shape |
|---|---|
| The shell can hand in everything, however many files and services it asks, no attempts are counted, and nothing that arrives meanwhile changes the decision | a function; a second one where the first answer names a second read; the same one again [with more](domain.md#call-again-with-more) where only the answers tell how many reads there are |
| Attempts are counted, or an earlier part of a long stream is needed, and everything else can wait until the answer or the deadline | [a struct for the wait](domain.md#one-wait-one-type) |
| Something else has to be handled meanwhile | [a state that takes every input](domain.md#one-call-one-step) |

## Crates

```text
crates/
├── parcel/             # core: #![no_std], types and decisions
├── parcel-files/       # adapter, a crate because two binaries use it
├── lockers/            # binary: wiring, clock, arguments, threads
│   └── src/sms.rs      # adapter: one module for each file format or service
└── parcel-export/
```

- Add a crate for a core, for reuse, for publication, for a procedural macro or for unsafe code that a core needs, not for size. What several cores share is a core.
- Name a module for its subject, `parcel`, not `models` or `utils`. Make a public item reachable by one path, a public module or a re-export.
- Let adapters depend on the domain, never on each other, and the domain on no adapter. No feature of a core turns on I/O.
- Move existing code one decision at a time, [in these steps](domain.md#bring-existing-code-there).
- Mark a core with `cargo.crates.parcel.core = true` in `gens.ncl`. Give every member an entry there with the members it uses, `cargo.crates.lockers.dependencies.parcel = {}`; without that edge the shell lints do not run. Start its root file with [the root lines](domain.md#root-files), with the rust package too.
- Write `default-features = false` for a core's dependencies in `[workspace.dependencies]`; a member that needs more names the features, such as `std` of `thiserror` for a path in an error's text. `alloc` has no `HashMap`.
- Write `[lints] workspace = true` in every member: without it most of the lints are off, and `cargo clippy` passes; of the gate only `gens sync --check` reports it.
- Run Clippy and the tests once for each feature that gates code; the gate builds the default features only.

## Lints

- Name the lints an adapter needs at the top of its file: `#![expect(clippy::disallowed_methods, reason = "adapter: reads parcel files")]`, `disallowed_types` for `File`, `TcpStream` or `Command`. Every other exception goes on the smallest item, as `#[expect(lint, reason = "…")]` that says why the code is right.
- In `main.rs`, where a line at the top would open every module, put it on the function that needs it, as `#[expect(…)]`, with the path `std::process::Command` or its `use` inside. Move the I/O out where a decision needs the line.
- Add the I/O of Tokio, of other dependencies and of `std::os` in `gens.ncl`: `clippy.disallowed-types = loqui.rust.clippy.disallowed-types @ ["tokio::net::TcpStream"]`. A plain list replaces the package's.

## Errors

- Give callers who react to a failure a type with `thiserror`, an enum where they tell failures apart; a refused state needs none. Report with `anyhow` and `with_context` in the binary. Keep the typed error until then: no `Result<_, String>` and no `map_err(|error| error.to_string())`, for a broken line of a file neither.
- Catch the one failure you expect, `error.kind() == ErrorKind::NotFound`, and return the rest. `.ok()`, `if let Ok(…)` without an `else`, and `.flatten()` or `filter_map(Result::ok)` over results turn a failure into "nothing there"; collect with `collect::<Result<Vec<_>, _>>()?`.
- Name the operation and the path at every `?` on an `std::io::Error`, which carries neither, for a pipe or a temporary file too, in lowercase without a final period. Keep the cause in `source`, not in the text as well.
- Give a secret a type of its own whose `Debug`, written by hand with `finish_non_exhaustive()`, hides it; a state around it derives its own. Write no secret into the text of an error. Where a stranger can time the comparison, as with a token over a network, write its `PartialEq` with `subtle::ConstantTimeEq`.
- Return an owned argument in the error when the caller can use it again.
- Read an operation's contract before a retry: an error does not say that nothing happened.
- Call no `.expect()` in a core. Elsewhere state the invariant: `#[expect(clippy::expect_used, reason = "…")]`.

## Traps that can pass the gate

- serde reads a missing key and `null` both as `None`, into `Option<Option<T>>` too. A field `&'a str` fails on a string with an escape: use `String`.
- `&text[..n]` panics inside a character. Take `text.get(..text.floor_char_boundary(n))`, new in 1.91.
- `match map.lock()`, `if let … = map.lock()` and `while let … = queue.lock()` hold the lock through the block, so a second `lock()` there deadlocks. Bind the value first. Keep values that must agree under one lock, and take two locks in the same order everywhere.
- `pow` anywhere, `+` and `sum` outside a core wrap without a word in a release build. Set `overflow-checks = true` for the release profile of a new workspace, and propose it for an old one.
- `HashMap` and `read_dir` have no fixed order. Sort, or use `BTreeMap`. Sort floats with `f64::total_cmp`: with `partial_cmp(…).unwrap_or(Equal)` one NaN leaves the list unsorted or panics.
- `DefaultHasher` changes with the toolchain. Keep its hashes out of files, keys and file names; take a named algorithm over bytes you write yourself, not over `derive(Hash)`.
- `PoisonError::into_inner` goes on with a value that may be half changed. Let a poisoned lock fail, by `expect` with its reason, but not in a `Drop`: a panic there during another ends the process.
- A seeded or small generator makes guessable tokens and keys. Draw them from `rand::rng()` or `SysRng`, never from `seed_from_u64`.

## Input and output

- Call `flush` on a `BufWriter` before it goes: the drop discards the error, and Tokio's discards the text. Tokio's `File` needs it too. Call `sync_all` where the data must be on the disk.
- Accept only `Component::Normal` in a name from outside before `root.join(name)`: an absolute one replaces `root`, and `..` leaves it. Outside a core keep a path a `Path`, and turn it into text only to show it.
- Limit what a read over a network may collect: `take(limit + 1)` and an error beyond `limit`, or a codec that has a maximum length; `lines()` and `read_to_end` go on for ever.
- Check `output.status.success()`: a command that ran and failed is `Ok`.
- Print with `writeln!` to `stdout().lock()` and end quietly on `ErrorKind::BrokenPipe`; `println!` panics under `| head`. With `tracing`, put values into fields, `info!(%id, "parcel sent")`, not into the text.
- Put `#[serde(deny_unknown_fields)]` on the record of a settings file, without `flatten`: otherwise a misspelled key counts as a missing one. Avoid `untagged` on a serde enum of your own: it takes the first variant that fits.

## State

- Hold state and settings in one owner and pass references, not in a `static mut`, a `OnceLock` or a `static` with a `Mutex` or an atomic. `LazyLock` is for values computed from constants.
- Link objects by ids into one owner, not by `Rc<RefCell<T>>`, with one id type per collection. An index into a `Vec` names another object after `remove`: count ids up into a map there, or use `slotmap`.
- Release a resource in `Drop`. Where closing can fail or awaits, close in a method that takes `self`.

## Tests

- Write one test for each branch of a decision, and for each limit one on it and one on either side. Write the expected value out, `Cents(1250)`, instead of computing it with the formula under test.
- Test the shell with a fake world that fails when an effect stays undone or an answer is dropped.
- Test parsers and state machines with property tests, and commit the recorded failures in `proptest-regressions/`. Keep a file of every released format and read each in a test.
- Keep one integration target per crate, `tests/suite/main.rs`, with its helpers in `#[cfg(test)] mod` files, although nothing else builds them: Clippy lets a test `unwrap` and print only there and in `#[test]` functions. I/O needs its `#![expect(…)]` in tests too.
- Give each test its own directory, port and database, and run every git call through [one helper](domain.md#git-in-tests).
- Read a changed snapshot before you accept it. `compile_fail` passes on any error, so read that too.
- Mark a private item that only tests use `#[cfg_attr(not(test), expect(dead_code, reason = "…"))]`.
