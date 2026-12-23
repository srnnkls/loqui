---
paths: "**/*.rs, **/Cargo.toml"
---

# Rust Domain Modeling

Requirements for domain code, the part of a program that holds its decisions:

1. Parse input once, at the boundary, into types that are valid by construction.
2. Give each state its own type, and leave a state by consuming it.
3. Match domain enums exhaustively, without a catch-all arm.
4. Keep wire and storage shapes in the adapter that owns the format.
5. Decide in pure functions that return the decision; carry it out elsewhere.
6. Keep the domain sans-I/O: it performs none, and defines no traits that stand in for it.
7. Give each feature a pure crate, and each kind of I/O an adapter crate.

Code without decisions of its own, such as a client for one API, needs no domain crate; it still parses its input and gives each state a type. The examples model a parcel locker and build on each other; the protocol example is a STUN client.

## Parse at the Boundary

A parser returns a type that carries what it learned. A check that returns `bool` or `()` discards it, and every later function has to check again:

```rust
// crates/parcel/src/lib.rs
use core::str::FromStr;

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct PickupCode([u8; 6]);

#[derive(Debug, PartialEq, Eq, thiserror::Error)]
pub enum InvalidPickupCode {
    #[error("{0:?} is not a digit")]
    NotADigit(char),
    #[error("expected 6 digits, found {0}")]
    Length(usize),
}

impl FromStr for PickupCode {
    type Err = InvalidPickupCode;

    fn from_str(text: &str) -> Result<Self, Self::Err> {
        if let Some(other) = text.chars().find(|c| !c.is_ascii_digit()) {
            return Err(InvalidPickupCode::NotADigit(other));
        }
        match text.as_bytes().try_into() {
            Ok(digits) => Ok(Self(digits)),
            Err(_) => Err(InvalidPickupCode::Length(text.len())),
        }
    }
}
```

`TrackingNumber`, `Compartment` and `Day` below are newtypes built the same way; `Compartment` and `Day` wrap an integer and derive `Copy` as well.

- Keep the field private, so the parser is the only way in. A newtype without an invariant keeps it private too: a public field cannot gain one later without breaking callers.
- Implement `FromStr` or `TryFrom` when construction can fail. A `From` that panics and an `is_valid` method beside an open constructor both let bad values through.
- Hand out borrowed views and domain operations. `&mut` access to the representation, or `Deref` to it, reopens the type.
- Prefer a structure that cannot hold the bad value to a wrapper that checked for it. `[u8; 6]` needs no length check after parsing, and a non-empty list is `struct Shelves { first: Shelf, rest: Vec<Shelf> }`.
- Demand the parsed type as the parameter. A domain function that returns an error for malformed input has a parameter type that is too weak.
- Never derive `Deserialize` on a domain type, since the derive fills private fields without calling the parser. Convert from a [record](#keep-wire-shapes-in-the-adapter). Code without a domain crate may deserialize a type directly when the derive goes through its `TryFrom<String>` with `#[serde(try_from = "String")]`.

## Give Each State Its Own Type

A flag, a status beside data fields, or options that are only ever `Some` together mark a state that has no type yet:

```rust,ignore
// Wrong: 16 combinations of flag and options, three of which are parcels.
struct Parcel {
    is_stored: bool,
    compartment: Option<u16>,
    code: Option<String>,
    collected_on: Option<u32>,
}
```

Write one struct per state with exactly the data that state has. The enum over them is for places that hold a parcel in any state:

```rust
// crates/parcel/src/lib.rs
#[derive(Debug, PartialEq, Eq)]
pub struct Announced {
    pub tracking: TrackingNumber,
}

#[derive(Debug, PartialEq, Eq)]
pub struct Stored {
    pub tracking: TrackingNumber,
    pub compartment: Compartment,
    pub code: PickupCode,
    pub since: Day,
}

#[derive(Debug, PartialEq, Eq)]
pub struct Collected {
    pub tracking: TrackingNumber,
    pub on: Day,
}

#[derive(Debug, PartialEq, Eq)]
pub enum Parcel {
    Announced(Announced),
    Stored(Stored),
    Collected(Collected),
}
```

These fields are public because every combination of parsed parts is a legal `Stored`, and an adapter has to rebuild one from storage. Make them private as soon as one part constrains another.

A transition takes `self`, so the old state is gone once it succeeds. A transition that can fail gives the old state back:

```rust
// crates/parcel/src/lib.rs
#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct Release {
    compartment: Compartment,
}

impl Release {
    #[must_use]
    pub fn compartment(&self) -> Compartment {
        self.compartment
    }
}

#[derive(Debug, PartialEq, Eq)]
pub struct WrongCode(pub Stored);

impl Stored {
    pub fn collect(self, presented: &PickupCode, on: Day) -> Result<(Collected, Release), WrongCode> {
        if self.code != *presented {
            return Err(WrongCode(self));
        }
        let release = Release { compartment: self.compartment };
        Ok((Collected { tracking: self.tracking, on }, release))
    }
}
```

`Release` is a proof. Its field is private and it has no public constructor, so a locker driver whose `open` takes a `Release` cannot open a compartment before a code has matched. Use such a token wherever one operation may only follow another, and `pub(in path)` where only one module may call.

## Match Exhaustively

A new variant has to break the build at every place that must decide about it:

```rust
// crates/parcel/src/lib.rs
#[must_use]
pub fn occupied(parcel: &Parcel) -> Option<Compartment> {
    match parcel {
        Parcel::Stored(stored) => Some(stored.compartment),
        Parcel::Announced(_) | Parcel::Collected(_) => None,
    }
}
```

`_ =>`, a binding such as `other =>`, and `matches!`, which expands to a `_` arm, all hide the new variant. Deny `clippy::wildcard_enum_match_arm` in domain crates; it reports the first two and misses `matches!`.

Leave `#[non_exhaustive]` off domain enums, because it forces a `_` arm on every adapter. A published API that reserves room for new variants is the exception.

## Keep Wire Shapes in the Adapter

The crate that owns a format owns its shape. It deserializes into a record of primitives and converts that into the domain type:

```rust
// crates/parcel-files/src/lib.rs
#[derive(serde::Deserialize)]
#[serde(tag = "state", rename_all = "snake_case")]
enum ParcelRecord {
    Announced { tracking: String },
    Stored { tracking: String, compartment: u16, code: String, since: u32 },
    Collected { tracking: String, on: u32 },
}

impl TryFrom<ParcelRecord> for Parcel {
    type Error = InvalidRecord;

    fn try_from(record: ParcelRecord) -> Result<Self, Self::Error> {
        Ok(match record {
            ParcelRecord::Announced { tracking } => {
                Self::Announced(Announced { tracking: tracking.try_into()? })
            }
            ParcelRecord::Stored { tracking, compartment, code, since } => Self::Stored(Stored {
                tracking: tracking.try_into()?,
                compartment: Compartment::new(compartment),
                code: code.parse()?,
                since: Day::new(since),
            }),
            ParcelRecord::Collected { tracking, on } => {
                Self::Collected(Collected { tracking: tracking.try_into()?, on: Day::new(on) })
            }
        })
    }
}
```

Writing is the total direction, `From<&Parcel> for ParcelRecord`. Domain types can then change without touching the file format, and older formats are read in this one conversion. The domain crate has no serde dependency.

## Decide First, Then Act

A decision is a function from values to a value. Time, randomness and configuration arrive as arguments:

```rust
// crates/parcel/src/lib.rs
#[derive(Debug, Clone, Copy)]
pub struct HoldPolicy {
    pub remind_after: u32,
    pub return_after: u32,
}

#[derive(Debug, PartialEq, Eq)]
pub enum Review {
    Keep,
    Remind { days_left: u32 },
    Return,
}

#[must_use]
pub fn review(parcel: &Stored, today: Day, policy: HoldPolicy) -> Review {
    let held = today.days_since(parcel.since);
    match policy.return_after.checked_sub(held) {
        None | Some(0) => Review::Return,
        Some(days_left) if held >= policy.remind_after => Review::Remind { days_left },
        Some(_) => Review::Keep,
    }
}
```

The shell reads, calls the decision, and acts on the result:

```rust
// crates/lockers/src/main.rs
fn review_all(files: &mut ParcelFiles, sms: &SmsGateway, policy: HoldPolicy) -> Result<(), ShellError> {
    let today = clock::today();
    for parcel in files.stored()? {
        match review(&parcel, today, policy) {
            Review::Keep => {}
            Review::Remind { days_left } => sms.remind(&parcel.tracking, days_left)?,
            Review::Return => files.schedule_return(parcel)?,
        }
    }
    Ok(())
}
```

- Define no `ParcelRepository`, `Clock` or other port trait in the domain. The call would still sit in the middle of the decision, and testing it would take a fake. A returned `Review` is compared with `assert_eq!`.
- When a decision needs a second read that depends on the first, make it two pure functions with the read between them.
- When reads and decisions alternate many times, [write a state machine](#write-protocols-sans-io).
- Take `&[u8]`, `&str` or an iterator of values where a parser would otherwise take `impl Read`.

## Write Protocols Sans-I/O

In a protocol, each decision depends on the last answer: send, wait, then resend, finish or give up. Write it as a state machine that takes one input and returns the next step. The machine never touches a socket or a clock, which is what [sans-I/O](https://www.firezone.dev/blog/sans-io) means. One read, one decision and one action need only the [plain function](#decide-first-then-act) above.

A STUN client asks a server for its own public address over UDP, where packets get lost:

```rust
// crates/stun/src/lib.rs
use core::{net::SocketAddr, time::Duration};

const RESEND_AFTER: Duration = Duration::from_millis(500);

/// A request is out, and no answer has arrived.
#[derive(Debug, PartialEq, Eq)]
pub struct Waiting {
    resend_at: Uptime,
    resends_left: u8,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Input {
    Answer(SocketAddr),
    Woke(Uptime),
}

#[derive(Debug, PartialEq, Eq)]
pub enum Step {
    Wait(Waiting),
    Resend(Waiting),
    Found(SocketAddr),
    GiveUp,
}

impl Waiting {
    #[must_use]
    pub fn step(self, input: Input) -> Step {
        match input {
            Input::Answer(address) => Step::Found(address),
            Input::Woke(now) if now < self.resend_at => Step::Wait(self),
            Input::Woke(now) => match self.resends_left.checked_sub(1) {
                None => Step::GiveUp,
                Some(resends_left) => {
                    Step::Resend(Self { resend_at: now.after(RESEND_AFTER), resends_left })
                }
            },
        }
    }
}
```

`Uptime` is the time since the program started. The shell measures it, parses each packet into an `Input`, and carries out each `Step`:

```rust
// crates/public-ip/src/main.rs
fn public_address(stun: &StunSocket) -> Result<Option<SocketAddr>, ShellError> {
    stun.send_request()?;
    let mut waiting = Waiting::since(clock::uptime());
    loop {
        let input = stun.receive_until(waiting.resend_at())?;
        waiting = match waiting.step(input) {
            Step::Wait(next) => next,
            Step::Resend(next) => {
                stun.send_request()?;
                next
            }
            Step::Found(address) => return Ok(Some(address)),
            Step::GiveUp => return Ok(None),
        };
    }
}
```

- Test a timeout by passing a later `Uptime`. The test needs no socket, no runtime and no sleep.
- The same machine runs under blocking I/O and under Tokio; only the loop changes.
- When one input can cause several effects, queue them in the machine and let the shell drain the queue. Firezone's [STUN client](reference/sans-io-example/src/bin/stun_sans_io.rs) and [its version with a timer](reference/sans-io-example/src/bin/stun_sans_io_time.rs) show that interface: `handle_input`, `poll_transmit`, `poll_timeout`, `handle_timeout`. [quinn-proto](reference/quinn/quinn-proto/src/connection/mod.rs) uses it for all of QUIC.
- For an application instead of a protocol, [crux](reference/crux/docs/src/part-2/effects.md) returns effects as data in the same way.

## Keep I/O out of the Domain

I/O is anything that makes two calls with equal arguments differ, or that something outside the call can observe:

- files, sockets, processes and environment variables;
- `now()` and `elapsed()` on `Instant` and `SystemTime`;
- random numbers, including the iteration order of `HashMap` and `HashSet`;
- `println!`, `log` and `tracing`;
- threads, sleeping and `async fn`;
- statics that change.

## Split the Crates

Cargo checks this boundary on every build. Each feature gets a pure crate, each kind of I/O an adapter crate, and the binary wires them together:

```text
crates/
├── parcel/         # pure: types and decisions
├── parcel-files/   # adapter: reads and writes parcel files
├── parcel-sms/     # adapter: sends reminders
└── lockers/        # binary: arguments, configuration, wiring
```

Adapters depend on the domain, never on each other. The domain depends on no adapter, its own or another feature's.

The pure crate gives up `std`:

```rust
// crates/parcel/src/lib.rs
#![no_std]
#![forbid(unsafe_code)]
#![deny(clippy::wildcard_enum_match_arm)]

extern crate alloc;
#[cfg(test)]
extern crate std;
```

`alloc` has `String`, `Vec`, `Box` and `BTreeMap`; it has no `HashMap`. Dependencies need their `std` feature off, as in `thiserror = { version = "2", default-features = false }`.

`#![no_std]` covers the crate itself, and a dependency can bring `std` back. Building for a target that has no `std` checks the whole graph, so run it in CI:

```bash
rustup target add wasm32v1-none
cargo build -p parcel --target wasm32v1-none
```

`cargo deny` pins the remaining edges. `wrappers` lists the only crates that may depend directly on the denied one:

```toml
# deny.toml
[bans]
deny = [
  { crate = "serde_json", wrappers = ["parcel-files"] },
  { crate = "parcel-files", wrappers = ["lockers"] },
  { crate = "parcel-sms", wrappers = ["lockers"] },
]
```

Publishing changes nothing about the split. `cargo publish --workspace` uploads every member in dependency order, and [uv](https://crates.io/crates/uv-fs) and [rust-analyzer](https://crates.io/crates/ra_ap_base_db) both publish their internals. Path dependencies then need a `version` beside the `path`. Keep an internal crate at `0.0.x`, where every release counts as breaking, and say in its description that it is a component without a stable API.

## Mark the Crates That Perform I/O

With the [rust package](../../gens/rust/README.md#io-is-denied-by-default), Clippy denies I/O and printing in every crate. An adapter or a binary opts out at the top of its root file and says what it does:

```rust
// crates/parcel-files/src/lib.rs
#![expect(clippy::disallowed_methods, reason = "adapter: reads and writes parcel files")]
```

Never put this line in a crate that holds decisions, and never lift the lint on a single function there; move the I/O to an adapter instead.

Code that is not split into crates yet has one root file, which opts out for all of it. Each pure module then takes the denial back, and no nested `expect` can lift it:

```rust
// src/review.rs
#![forbid(
    clippy::disallowed_methods,
    clippy::disallowed_types,
    clippy::print_stdout,
    clippy::print_stderr
)]
```

Clippy sees direct calls only: a pure module that calls a helper which reads a file passes. A pure module therefore imports only pure modules and pure crates. `HashMap::new` passes as well; use `BTreeMap`.

## What Types Do Not Carry

- Uniqueness across records, and agreement between a record and the disk, are pure predicates with tests.
- A parcel past its return date is undesirable and legal. Represent it, and let a decision handle it.
- A checked wrapper is only as sound as the module around it. Cover its parser with [property tests](test.md#fixtures-and-repeatability).

## Review Prompts

- Can any public constructor, field, `&mut` accessor or derive produce an invalid value?
- Does a function check something its parameter type could have guaranteed?
- Which combinations of flags and options does no feature produce?
- Would a new variant fail to compile everywhere it needs a decision?
- Does a protocol wait, send or read the time inside its state machine?
- Does the domain name a clock, a file, a trait for either, or a serialization attribute?
- Does a crate or function that holds decisions opt out of the I/O lints?
- Do the `wasm32v1-none` build and `cargo deny` run in CI?

## Related

- [Types](types.md): newtype layout, builders, derives
- [Errors](errors.md): error types for callers, recovering inputs
- [Modules](modules.md): visibility, workspaces, features
- [Quality](quality.md#idiomatic-rust-by-need): the Rust form for each common need
- [Source catalog](resources.md#domain-modeling-and-architecture): King, Wlaschin, sans-I/O examples, rust-analyzer's crate invariants
