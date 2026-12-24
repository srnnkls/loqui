# The shape of a pure core

Decided 2026-12-24: D1 to D8 as recommended. Scope: the Rust guide. The result is [domain modeling](../guides/rust/domain.md) and the fourth rule in the [Rust guide](../guides/rust/README.md#the-four-rules).

## Summary

A core is a function from what has happened to what to do next. Three shapes cover every case met so far: a function, a struct for a single wait, and a state that takes every input. One rule holds the last two together:

> Everything the core wants from the shell is a field of the step: what to send, what to look up, until when to wait. The state that goes on is the field `next`.

Because the shell reaches `next` only through a pattern, stock Clippy lints report a field that it leaves out. In a trial with nothing but the text, three agents wrote nine complete programs and chose the same shape per task nine times out of nine.

## Question

What does the ideal pure core look like, the parts that need the outside world part-way included, and which rules and checks lead there?

The goals, each at its ideal value:

| | Goal |
|---|---|
| G1 | The core performs no I/O, and the build shows it |
| G2 | Illegal states cannot be written, the order of calls between shell and core included |
| G3 | Input is parsed once, at the boundary; bad input is an error value |
| G4 | The core reads as the domain's workflow |
| G5 | Idiomatic stable Rust: no port traits, no nightly, no C or OO habits |
| G6 | An agent picks the right shape from the guide alone |

## Prior art

| Source | What it does | Taken | Not taken |
|---|---|---|---|
| [gen_statem](https://www.erlang.org/doc/system/statem.html) (Erlang) | "`State(S) x Event(E) -> Actions(A), State(S')`" | the formula; input that comes too early is kept for later | the engine that carries out the actions |
| [Mobius](https://spotify.github.io/mobius/reference-guide/update/), Elm | an update function returns the next model and the effects | effects as values | the framework |
| [webrtc-rs](https://github.com/webrtc-rs/rtc/blob/master/rtc-ice/src/sped/state.rs) | `fn on(self, input: Input) -> (Self, Vec<Effect>)` | the consuming step; one place in the shell that calls it | the tuple, which lets effects go unnoticed |
| [quinn-proto](https://docs.rs/quinn-proto), [str0m](https://github.com/algesten/str0m) | `&mut self` with `handle_*`, `poll_transmit`, `poll_timeout` | the time as an argument, one place for all input | the queue that the shell has to drain |
| [oauth2](https://github.com/ramosbugs/oauth2-rs/blob/main/oauth2/src/types.rs) | a verifier without `Clone`, so that it is used once | the request as a value that cannot be copied | |
| [Let futures be futures](https://without.boats/blog/let-futures-be-futures/) | the compiler writes the state machine | the idea that a workflow is cut at its waits | `async fn` in a core |

The queue costs its users something. str0m asks that every change be followed by a full drain, otherwise it "leaves the engine in an inconsistent state and produces wrong behavior". [Its own chat example had the fault](https://github.com/algesten/str0m/issues/310), and [a user met it as frozen video](https://github.com/algesten/str0m/issues/952). Firezone found that a driver which "faithfully sleeps until the reported deadline" [delivered events late](https://github.com/firezone/firezone/pull/14277). Of 47 public incidents in projects of this kind, timers are the largest group with 12, and no wrong call order alone caused a panic.

## Where the project stands

Before this study, `guides/rust/domain.md` answered case by case: two functions for a dependent second read, a state machine when reads and decisions alternate, a queue when one input has several effects. Three gaps followed from this.

- For a program that goes on for ever and meets unrelated events, such as an editor, the guide had no answer. In a trial of that text, three agents gave it three different interfaces.
- The queue it recommended is the shape with the faults above.
- It named no lint for the shell. In its STUN example, a shell that never sends compiled without a report, and the machine took an answer without asking which request it belonged to.

## Design

The full text is in [domain modeling](../guides/rust/domain.md). In short:

1. Take the first shape that fits. Everything is there: a function. An answer is missing and everything else can wait until it arrives: a struct for the wait, with a method that takes `self` and the answer. Something else has to be handled meanwhile: a state with one enum for all that can arrive, and a value for each request under way.
2. A call consumes the state and returns a step, an enum with named fields. Every wish is a field, the deadline included.
3. A request under way is a value without `Clone` and without a public constructor. An answer without a request, or a second answer, does not compile.
4. After every step the deadline lies ahead of the present, and a test jumps from deadline to deadline.
5. The core is a crate without `std`. Its root file switches on the lints for matches, indexing, arithmetic and `unwrap`; the shell's root file switches on the ones for matches and patterns.

## Gains

| | Before | After |
|---|---|---|
| G2, a shell that loses what the core asked for | not reported: a request never sent, effects hidden by `..` or `_` | 12 of 15 deliberate breaks are reported for what they are. Two more are reported only as long as nothing else uses the function that is no longer called. A loop that stops after the first effect passes |
| G2, the order of calls | open for programs that go on for ever | input after the end, and the use of an old state, do not compile |
| G4, G5 | a queue inside the core | no queue and no output parameter in any of the nine trial cores |
| G6 | same shape in 21 of 21 modules, same interface in 18 | same shape and interface style in 9 of 9 complete programs that the guide does not name |
| Existing code | no path | four steps, one decision at a time |

## Costs

- The guide grows from 1,630 to about 3,200 words of prose, and its examples from 720 to 1,370.
- An enum with a single variant, `Step::Go { next, effects }`, looks unusual. It is there so that nobody can reach `next` past the effects.
- A state that a framework holds in a field needs a default that is legal and does nothing.
- Moving the state costs 1 to 25 ns per call up to 544 bytes and about 175 ns at 4 KiB, against `&mut self`.
- The lint for `..` needs Clippy 1.99.
- A small program becomes four or five crates; nine trial programs came to 38.

## Positioning

The consuming step is common practice in Erlang, in the Elm family and in single Rust projects, and so is a request that can be used once. Using the shape of the returned enum so that stock Clippy lints report what the caller left out was not found elsewhere for effects; [destructuring as a reminder](https://home.expurple.me/posts/destructure-as-a-reminder/) is the same idea for a function's own input.

## Decisions

### D1. Replace the case-by-case text by the vision and its rules (G1 to G6)

Recommended: yes. `domain.md` opens with the vision, the choice of the shape and a table that says what checks each rule. Rule 4 in the README says it in four sentences.

Rejected: keep the text and add the missing cases. Every new source has added a case so far.

### D2. One shape for every core that waits: `step(self, input) -> Step` (G2, G4)

Recommended: consume the state always, also where the work never ends. One shape to learn, no half-changed state after an error, and it is the functional form.

Rejected: `&mut self` for work without an end, returning the same enum. It finds lost effects equally well, needs no `next` and suits a state held in a field. This is a matter of taste, and of having one shape instead of two.

Rejected: the queue with `poll_*`.

### D3. One crate per outside system (G1, G5)

Recommended: keep it strict. The core, each file format or service, and the binary are crates of their own, so the compiler keeps adapters apart and `cargo deny` pins who may use what.

Rejected: only the core is a crate, and the adapters start as modules of the binary. That makes small programs smaller, about two crates instead of four, and leaves it to review that adapters do not call one another. The core is equally pure either way.

### D4. Enforce with lint lines in the root files (G1, G2, G3)

Recommended: yes, from the first day. They are stock Clippy and need no tool.

Rejected: rules that only a review checks.

### D5. Let the gens rust package write these lines (G1, G3, G6)

Recommended: yes, as an issue of its own. `cargo.crates` marks a member as a core. gens then writes its lint lines, a list that also bans cells, atomics, `log`, `tracing` and library calls that panic, and the CI build without `std`.

Rejected: leave the lines to be copied by hand. That works for one project and drifts over ten.

### D6. No tool of our own for public signatures yet (G1, G5)

Recommended: wait. A test over rustdoc's JSON output finds `&mut`, closures and trait objects in a core's public functions, 24 of 24 in a probe. It reads an unstable format, and no core written under these rules had a signature that it would have caught. The first real one is the reason to build it.

Rejected: build it now. Also rejected after trying them: ast-grep, which missed 12 of 20 probes, and a search for panics in LLVM output, which missed half of its probes and reported `split("\r\n")`.

### D7. `async fn` stays out of a core, for the right reason (G2, G4)

Recommended: yes. An `async fn` performs no I/O by itself. Its paused state has no name and cannot be printed, compared or built in a test.

Rejected: list it among the forms of I/O, as the guide did.

### D8. Say which part of each source is taken (G6)

Recommended: the source catalog names gen_statem, webrtc-rs, quinn-proto and str0m with the part that is taken and the part that is not, as in the table above.

Rejected: bare links. An agent that follows one into quinn-proto finds the queue and copies it.

## Open questions

- A shell that reads an effect and does nothing with it is found only by a test of the shell.
- In a single wait, no type ties the answer to its question: the bytes of another range compile. A protocol compares an id, as the STUN example does.
- A request that outlives the process has to be rebuilt from storage, which needs a public constructor.
- Code under a `cfg` that is active in the shipped build only escapes the build without `std`.
- Whether the shape holds in a program of several thousand lines is untested.

## Sources

Linked where they are used. Also: [sans-I/O at Firezone](https://www.firezone.dev/blog/sans-io), [firezone#3693](https://github.com/firezone/firezone/pull/3693) and [str0m#1017](https://github.com/algesten/str0m/pull/1017) on deadlines that did not move, [rustls#2953](https://github.com/rustls/rustls/pull/2953) on the price of owned states, and the Clippy lint for hidden fields, [rust-clippy#15000](https://github.com/rust-lang/rust-clippy/pull/15000).
