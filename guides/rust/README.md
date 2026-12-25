---
paths: "**/*.rs, **/Cargo.toml"
---

# Rust Style Guide

Practical guidance for Rust 1.98.1 and edition 2024, checked against the stable toolchain available on 2026-09-13. Projects supporting older compilers should keep their own minimum supported Rust version (MSRV) and check the stabilization versions in [modernization](modernization.md).

## The Four Rules

Rust code must follow all four. They come before the rest of this guide, the style of existing code, and convenience. Where a rule does not seem to fit, ask before writing the code.

1. Model the domain in types and functions. Each concept is a type named in the domain's own words, and each workflow is a function [from one state to the next](domain.md#give-each-state-its-own-type). Each feature that decides something has [a pure crate of its own](domain.md#split-the-crates).
2. Make illegal states unrepresentable. [Each state is its own type](domain.md#give-each-state-its-own-type), with exactly the data it has, and leaving it consumes it. A `match` on a domain enum [names every variant](domain.md#match-exhaustively).
3. Parse, don't validate. Input becomes a domain type [once, at the boundary](domain.md#parse-at-the-boundary), through a constructor that returns `Result`, and the code inside trusts the type. The adapter owns [the wire shape](domain.md#keep-wire-shapes-in-the-adapter) and converts it.
4. Functional core, imperative shell. A decision is [a pure function](domain.md#values-in-values-out): it takes every value it needs as an argument, the current time included, and returns what to do, or [what else it needs](domain.md#call-again-with-more). A workflow that counts its attempts, needs an earlier part of a long stream or handles other things while it waits is cut into [steps](domain.md#the-core), each one a pure function again, and the shell is the loop that does what the step says. Adapters and binaries perform the I/O and [say so in their root file](domain.md#mark-the-crates-that-perform-io).

Write all four in [idiomatic Rust](quality.md#idiomatic-rust-by-need). Read that table and [domain modeling](domain.md) before writing Rust, then the topic the change touches. For an edition upgrade, use the [migration procedure](edition.md); routine development uses read-only checks, not automatic edition fixes.

## Topics

| Guide                                          | Use it for                                                              |
| ---------------------------------------------- | ----------------------------------------------------------------------- |
| [Domain modeling](domain.md)                   | Parsing, states as types, pure decisions, sans-I/O, crate splits        |
| [Ownership](ownership.md)                      | Borrowed views, ownership transfer, cloning, lifetimes, precise capture |
| [Types](types.md)                              | Newtypes, builders, derives, collections, lazy initialization           |
| [Errors](errors.md)                            | Recoverable failures, error contracts, context, panics                  |
| [Traits](traits.md)                            | Dispatch, conversions, GATs, async `Send` and dynamic dispatch          |
| [Modules](modules.md)                          | Visibility, workspace inheritance, features, resolver and MSRV          |
| [Quality](quality.md)                          | Naming, control flow, idiomatic Rust by need, lint policy, documentation |
| [Async I/O](async-io.md)                       | Blocking work, task lifetimes, cancellation, channels, async closures   |
| [Testing](test.md)                             | Unit, integration, property, snapshot, async, and documentation tests   |
| [Unsafe](unsafe.md)                            | Safe boundaries, pointer validity, invariants, FFI                      |
| [Macros](macros.md)                            | Declarative and procedural macros, conditional compilation              |
| [Edition 2024](edition.md)                     | Edition migration and behavior changes                                  |
| [Modernization](modernization.md)              | Stable additions, dependency migration, dated 2027 watchlist            |
| [References and source examples](resources.md) | Vendored Rust Book, API guidance, ripgrep, redb, Tokio, Serde           |

## Design Principles

### Express the Ownership Contract

Borrow for temporary access and take ownership when retaining or consuming. Prefer flexible borrowed views such as `&str` and `&[T]`. Avoid unconditional hidden copies, while allowing internal allocation on a cache miss and cloning for repeatable builders or independent owners.

Use field-level borrowing before changing the type structure. Choose `take` or `replace` only when the replacement state is intended. Return owned inputs on failure when useful recovery is part of the contract.

### Make Failure and Concurrency Contracts Explicit

Use `Result` for expected failures. An invariant-backed `expect` can be appropriate; document public panic conditions. Recovering inputs and adding context should help the caller act on the failure.

Choose task ownership, cancellation, deadlines, and shutdown behavior together. Native async trait methods do not automatically promise a `Send` future. A trait's `Send` bound and dynamic-dispatch support are separate decisions.

### Keep Effects Visible

Outside the domain too, keep hidden I/O out of `Default`, `Deref`, and conversion traits, whose callers do not expect it.

### Keep Mutable State Owned

Hold application state in an owner value and pass references to the code that uses it. Avoid `static mut` and process-wide mutable statics, such as a `static` holding a `Mutex` for application data. `LazyLock` and `OnceLock` suit process-wide data that is immutable after initialization; see [static initialization](types.md#static-and-local-initialization).

### Choose Abstractions for the Use Case

Generics support specialization and inlining; dynamic dispatch can simplify interfaces, support runtime choice, and reduce monomorphization. `&dyn Trait` does not require heap allocation. Measure performance claims instead of treating either approach as universally faster.

Use `Rc` or `Arc` for real shared ownership. Localized interior mutability is legitimate. An immutable binding alone does not make its type thread-safe: `Send` and `Sync` describe the relevant guarantees.

### Keep Language Rules Separate from Preferences

Let rustfmt handle formatting. Use lifetimes to express relationships, with descriptive names when they clarify several sources. Keep unsafe operations small and justify their preconditions; comments cannot impose hidden safety obligations on callers of a safe function.

Prefer standard-library APIs when their behavior matches the requirement. Before replacing a crate, compare errors, blocking behavior, platform support, initialization, and ownership contracts. Treat proposed 2027 features as a watchlist until stabilized.

## Routine Validation

Use the commands in [routine validation](test.md#routine-validation), including the separate doctest run. For deliberate source edits, follow [modernization](modernization.md#routine-checks-and-deliberate-edits); for an edition change, follow the [migration order](edition.md#migration-order).

## Review Prompts

- Does the change follow all [four rules](#the-four-rules), and domain code the [domain review prompts](domain.md#review-prompts)?
- Do parameters communicate temporary access, consumption, or shared ownership?
- Does a clone represent independent values, or could a shorter borrow or transfer suffice?
- Does an API refactor preserve replacement, retry, cancellation, and error behavior?
- Are future `Send` requirements and task lifetimes visible in trait contracts?
- Can safe callers violate any invariant used by unsafe code?
- Do workspace members inherit the intended edition, MSRV, dependencies, and lints?
- Are examples complete, intentional failures marked, and doctests included in validation?
- Are version and performance claims backed by a current contract or measurement?

## Sources

Use the [Rust Reference](https://doc.rust-lang.org/reference/) and [standard library documentation](https://doc.rust-lang.org/std/) for language and library contracts, the [Edition Guide](https://doc.rust-lang.org/edition-guide/) for migrations, and the [official Style Guide](https://doc.rust-lang.org/style-guide/) for formatting. The [source catalog](resources.md) records the role and provenance of local references and mature codebases. Their examples inform design choices; they are not universal rules.
