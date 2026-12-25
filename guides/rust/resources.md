---
paths: "**/*.rs, **/Cargo.toml"
---

# Rust References and Source Examples

Use language and library specifications for contracts, teaching material for explanations, and mature implementations for concrete design tradeoffs. A project's working code is evidence that a design can be useful; it does not establish a universal performance or style rule.

The local resources live in `reference/` next to this guide and are populated through Phora; the loqui repository's README, `phora.toml` and `phora.lock` record the setup and exact revisions. These are reading snapshots rather than runtime dependencies. Filtered symlink aliases mean a snapshot is not necessarily a standalone buildable checkout.

## Source Roles and Provenance

A source counts for what its "Use it for" cell names. Where a source and these guides differ, the guides win; [known differences](#where-sources-differ) are listed below.

The revisions below identify the snapshots used for this guide. They are pins, not claims about the projects' latest releases. Local links require the resource sync; upstream revision links also work when reading this guide on GitHub.

| Resource             | Local entry point                                                                                  | Pinned upstream revision                                                                             | Use it for                                                                   |
| -------------------- | -------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| Rust API Guidelines  | [Flexibility](reference/api-guidelines/src/flexibility.md)                    | [97a0969](https://github.com/rust-lang/api-guidelines/tree/97a0969cb07fe4cabb0eed8a56234053f47d83dc) | Public API flexibility, naming, interoperability, documentation              |
| Rust Design Patterns | [Borrowing and cloning](reference/patterns/src/anti_patterns/borrow_clone.md) | [f279f35](https://github.com/rust-unofficial/patterns/tree/f279f3541c37f3cc36ac6c95ba09465c70ad5271) | Patterns, motivations, and tradeoffs                                         |
| Idiomatic Rust       | [Index](reference/idiomatic-rust/README.md)                                   | [0c4ecad](https://github.com/mre/idiomatic-rust/tree/0c4ecadfd772c57f2e671b850bb82cd6dc926a49)       | Discovering further reading; follow claims to their original sources         |
| Rust Book            | [Contents](reference/rust-book/src/SUMMARY.md)                                | [1500248](https://github.com/rust-lang/book/tree/1500248d8f230566e4ec9f27fcbb8fe9e2898ab1)           | Ownership, lifetimes, error handling, interior mutability, async foundations |
| ripgrep              | [Crates](reference/ripgrep/crates)                                            | [3fce3b5](https://github.com/BurntSushi/ripgrep/tree/3fce3b5bb0236da2df6d99672afb8a719642eca7)       | Reusable builders, generic I/O, localized mutation, scoped dynamic dispatch  |
| redb                 | [Typed tables](reference/redb/src/table.rs)                                   | [8f08680](https://github.com/cberner/redb/tree/8f08680d3d40f2a030a59ae815b7e763ea6c70d9)             | Borrowed views, consuming transactions, guard lifetimes, failure contracts   |
| Tokio                | [Channel errors](reference/tokio/tokio/src/sync/mpsc/error.rs)                | [2025ddd](https://github.com/tokio-rs/tokio/tree/2025ddd83c1466b81f25d0be50f5334b620c51c3)           | Tasks, channels, backpressure, cancellation, blocking work                   |
| Serde                | [Deserializer traits](reference/serde/serde_core/src/de/mod.rs)               | [a874a1b](https://github.com/serde-rs/serde/tree/a874a1b1bb1cc16cf5ee3b1b7b527af5705742bb)           | Borrowed deserialization, higher-ranked bounds, derives and generated paths  |

### Domain Modeling and Architecture

`phora.lock` records these sources' revisions.

| Resource | Local entry point | Use it for |
| --- | --- | --- |
| Comprehensive Rust (Google) | [Invariants at construction](reference/comprehensive-rust/src/idiomatic/leveraging-the-type-system/newtype-pattern/parse-don-t-validate.md) | Newtypes that guard an invariant, with [their whole surface](reference/comprehensive-rust/src/idiomatic/leveraging-the-type-system/newtype-pattern/is-it-encapsulated.md); [typestate](reference/comprehensive-rust/src/idiomatic/leveraging-the-type-system/typestate-pattern.md); [Rust from an object-oriented background](reference/comprehensive-rust/src/idiomatic/from-oop-to-rust.md) |
| Effective Rust (David Drysdale, online) | [Express data structures in types](https://effective-rust.com/use-types.html) | Idiomatic Rust for programmers who know C++, with [newtypes](https://effective-rust.com/newtype.html) |
| Alexis King | [Parse, don't validate](reference/lexi-lambda/blog/posts/2019-11-05-parse-don-t-validate.md) | Parsing at boundaries, and [what a newtype does not prove](reference/lexi-lambda/blog/posts/2020-11-01-names-are-not-type-safety.md) |
| F# for Fun and Profit (Scott Wlaschin) | [Making illegal states unrepresentable](reference/fsharp-for-fun-and-profit/content/posts/designing-with-types-making-illegal-states-unrepresentable/index.md) | Functional domain modeling, [one type per state](reference/fsharp-for-fun-and-profit/content/posts/designing-with-types-representing-states/index.md), [serialization at the edge](reference/fsharp-for-fun-and-profit/content/posts/serializing-your-domain-model/index.md) |
| Domain Modeling Made Functional | [Order workflow](reference/domain-modeling-made-functional/src/OrderTaking) | The book's sample code: a workflow as a chain of stage types |
| ploeh (Mark Seemann) | [Impureim sandwich](reference/ploeh/_posts/2020-03-02-impureim-sandwich.html) | Pure decisions between effects, without injected interfaces |
| corrode (online) | [Illegal states](https://corrode.dev/blog/illegal-state/), [enums](https://corrode.dev/blog/enums/), [defensive programming](https://corrode.dev/blog/defensive-programming/) | The same principles in Rust, with [compile-time invariants](https://corrode.dev/blog/compile-time-invariants/) and [pitfalls of safe Rust](https://corrode.dev/blog/pitfalls-of-safe-rust/) |
| Embedded Rust Book | [Typestate programming](reference/embedded-book/src/static-guarantees/typestate-programming.md) | States as types, with consuming transitions; background in [The Typestate Pattern in Rust](https://cliffle.com/blog/rust-typestate/) |
| matklad | [Large Rust workspaces](reference/matklad/content/posts/2021-08-22-large-rust-workspaces.dj) | Crate layout, [decisions at the caller](reference/matklad/content/posts/2023-11-15-push-ifs-up-and-fors-down.dj), [invariants](reference/matklad/content/posts/2023-10-06-what-is-an-invariant.dj) |
| rust-analyzer | [Architecture](reference/rust-analyzer/docs/book/src/contributing/architecture.md) | Crate boundaries with stated invariants, including where I/O is absent |
| Cargo (online) | [Resolver](https://github.com/rust-lang/cargo/blob/64e6e5bc50d9a2a6f93436bba4e16e6e9bc8ed80/src/resolver/mod.rs#L142), [`Retry`](https://github.com/rust-lang/cargo/blob/64e6e5bc50d9a2a6f93436bba4e16e6e9bc8ed80/src/util/network/retry.rs) | A function that runs again with every answer until none is missing; a retry that keeps its count, returns the delay and lets the caller sleep |
| nextest (online) | [Dispatcher](https://github.com/nextest-rs/nextest/blob/92865d0dc1e63f6f131cc18ff23624a451ffef9c/nextest-runner/src/runner/dispatcher.rs#L480) | A command-line program with a state: signals, keys, timeouts and running tests arrive at once |
| crux | [Effects](reference/crux/docs/src/part-2/effects.md) | A pure core that returns effects as data to a shell |
| quinn-proto | [Crate documentation](reference/quinn/quinn-proto/src/lib.rs) | A production state machine that performs no I/O and takes the time as an argument |
| str0m (online) | [README](https://github.com/algesten/str0m#readme) | One place for all input: network, time and the user |
| gen_statem (Erlang, online) | [State machines](https://www.erlang.org/doc/system/statem.html) | `State x Event -> Actions, State'`, and events kept for a later state |
| webrtc-rs (online) | [`SpedState::on`](https://github.com/webrtc-rs/rtc/blob/master/rtc-ice/src/sped/state.rs) | A step in Rust that consumes its state and returns the effects |
| Let futures be futures (online) | [Article](https://without.boats/blog/let-futures-be-futures/) | How a workflow is cut into states at its waits |
| sans-IO example (Firezone) | [STUN client](reference/sans-io-example/src/bin/stun_sans_io.rs) | One client written with std, Tokio and sans-IO; explained in [sans-IO](https://www.firezone.dev/blog/sans-io) |

### Where Sources Differ

| Source | What it shows | What these guides ask for |
| --- | --- | --- |
| Rust API Guidelines | [Newtypes with a public field](reference/api-guidelines/src/type-safety.md) | [A private field behind a parser](domain.md#parse-at-the-boundary) |
| Rust Book | [The state pattern with trait objects](reference/rust-book/src/ch18-03-oo-design-patterns.md), then states as types | [States as types](domain.md#give-each-state-its-own-type) |
| Domain Modeling Made Functional | [Lookups passed into the workflow as functions](reference/domain-modeling-made-functional/src/OrderTaking/PlaceOrder.Api.fs) | [The looked-up values as arguments](domain.md#values-in-values-out) |
| Comprehensive Rust | [In-place mutation weighed case by case](https://google.github.io/comprehensive-rust/idiomatic/leveraging-the-type-system.html) against functional design | [Decisions as pure functions](domain.md#values-in-values-out) |
| Cargo | A resolver that asks through a trait; a retry that reads the clock and draws the random part of the delay itself | [What is missing as the result](domain.md#call-again-with-more), and [time and random values as arguments](domain.md#values-in-values-out) |
| quinn-proto, str0m, the Firezone example | A machine behind `&mut self` with a queue that the shell drains through `poll_*` | [A step that returns everything the shell has to do](domain.md#one-call-one-step) |
| webrtc-rs | The next state and its effects in a tuple | [An enum with named fields](domain.md#one-call-one-step), so that Clippy reports an effect left out |
| gen_statem | An engine that carries out the actions | [A loop in the shell](domain.md#one-call-one-step) |
| Let futures be futures | `async fn` as the state machine that the compiler writes | [A state with a name](domain.md#keep-io-out-of-the-domain) that a test can build and compare |
| Effective Rust | Edition 2018 and Rust 1.70, without async | The [current edition and toolchain](modernization.md) |

Use the [official online Style Guide](https://doc.rust-lang.org/style-guide/) for current formatting guidance.

## ripgrep: Ownership Follows the Operation

Read [`SearcherBuilder::build`](https://github.com/BurntSushi/ripgrep/blob/3fce3b5bb0236da2df6d99672afb8a719642eca7/crates/searcher/src/searcher/mod.rs#L315), then `Searcher::search_reader` in the same file. Building through `&self` clones configuration so the builder can be reused. A generic reader taken by value can itself be a borrowed reader; passing a generic value does not necessarily mean transferring ownership of its underlying resource.

The searcher keeps private `RefCell` scratch buffers. Their use is localized around documented access behavior, showing why interior mutability should be evaluated by its invariant and access discipline.

The [printer builder](https://github.com/BurntSushi/ripgrep/blob/3fce3b5bb0236da2df6d99672afb8a719642eca7/crates/printer/src/standard.rs#L127) clones configuration while accepting its writer by value. Its `heading(bool)` and `stats(bool)` methods name simple switches clearly. The [directory walker](https://github.com/BurntSushi/ripgrep/blob/3fce3b5bb0236da2df6d99672afb8a719642eca7/crates/ignore/src/walk.rs) combines shared callbacks and trait objects with scoped lifetimes.

Apply these examples to [ownership](ownership.md), [builders](types.md#choose-builder-ownership-deliberately), and [dispatch](traits.md#static-and-dynamic-dispatch): there is no single ranking of borrowing, cloning, generics, and smart pointers that fits every operation.

## redb: Views, Guards, and Consuming Transactions

Start with [`Value`](https://github.com/cberner/redb/blob/8f08680d3d40f2a030a59ae815b7e763ea6c70d9/src/types.rs#L153), whose lifetime-parameterized associated types describe representations over storage. Then follow [`Table::insert`](https://github.com/cberner/redb/blob/8f08680d3d40f2a030a59ae815b7e763ea6c70d9/src/table.rs#L323): it accepts borrowed-compatible key and value inputs and returns an optional guard over the replaced value.

[`WriteTransaction::open_table`](https://github.com/cberner/redb/blob/8f08680d3d40f2a030a59ae815b7e763ea6c70d9/src/transactions.rs#L1620) returns a table tied to the transaction's borrow, while `commit(self)` and `abort(self)` consume the transaction. A temporary data view and a completed transaction have different ownership requirements. The type parameters' `'static` bounds do not make every returned data view static.

Read the [commit error contract](https://github.com/cberner/redb/blob/8f08680d3d40f2a030a59ae815b7e763ea6c70d9/src/transactions.rs#L1743) before drawing conclusions about retry or rollback. Its distinction between poisoning and other commit failures is why “return the input on every error” and “an error means nothing happened” are poor general rules.

## Tokio: Error Recovery and Cancellation Differ

[`SendError<T>` and `TrySendError<T>`](https://github.com/tokio-rs/tokio/blob/2025ddd83c1466b81f25d0be50f5334b620c51c3/tokio/src/sync/mpsc/error.rs) preserve unsent values when a send returns an error. The [bounded sender contract](https://github.com/tokio-rs/tokio/blob/2025ddd83c1466b81f25d0be50f5334b620c51c3/tokio/src/sync/mpsc/bounded.rs) separately explains what happens when sending is canceled.

Read the cancellation-safety section of [`select!`](https://github.com/tokio-rs/tokio/blob/2025ddd83c1466b81f25d0be50f5334b620c51c3/tokio/src/macros/select.rs). Receiving a channel message and completing a multi-step read have different restart guarantees. Combine these contracts with task ownership, bounded concurrency, and explicit shutdown in [async I/O](async-io.md).

## Serde: Borrowing Is Part of the Format Contract

[`Deserialize<'de>` and `DeserializeOwned`](https://github.com/serde-rs/serde/blob/a874a1b1bb1cc16cf5ee3b1b7b527af5705742bb/serde_core/src/de/mod.rs#L603) distinguish output that may borrow from one input lifetime from output deserializable independently of that lifetime. `DeserializeOwned` is a higher-ranked `for<'de> Deserialize<'de>` bound, not `Deserialize<'static>`.

```rust
use serde::Deserialize;

#[derive(Deserialize)]
struct Message<'a> {
    text: &'a str,
}

let input = String::from(r#"{"text":"hello"}"#);
let message: Message<'_> = serde_json::from_str(&input).unwrap();
assert_eq!(message.text, "hello");
```

The input lives while the borrowed result is used. This particular string can be borrowed directly; escaped strings or other formats may require owned storage. Follow `Visitor::visit_str`, `visit_borrowed_str`, and `visit_string` to see the distinction, and read the [Serde lifetime guide](https://serde.rs/lifetimes.html).

For macros, read [derive path handling](https://github.com/serde-rs/serde/blob/a874a1b1bb1cc16cf5ee3b1b7b527af5705742bb/serde_derive/src/dummy.rs) and the surrounding attribute and bound generation. Generated paths, lifetime relationships, and helper visibility are part of the caller's API experience.

## Rust Book and Contract References

Use the Book's [ownership chapter](reference/rust-book/src/ch04-00-understanding-ownership.md), [lifetime chapter](reference/rust-book/src/ch10-03-lifetime-syntax.md), [panic guidance](reference/rust-book/src/ch09-03-to-panic-or-not-to-panic.md), and [interior mutability chapter](reference/rust-book/src/ch15-05-interior-mutability.md) for foundational explanations. `Rc<RefCell<T>>` is explicitly useful for shared mutable single-threaded data; assess its discipline rather than prohibiting the combination.

Resolve language-rule questions with the [Reference](https://doc.rust-lang.org/reference/), library preconditions with [std documentation](https://doc.rust-lang.org/std/), migrations with the [Edition Guide](https://doc.rust-lang.org/edition-guide/), and stabilization with [release announcements](https://blog.rust-lang.org/). Keep the [2027 watchlist](modernization.md#2027-watchlist) separate from supported stable behavior.
