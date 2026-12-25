---
paths: "**/*.rs, **/Cargo.toml"
---

# Rust Domain Modeling

The part of a program that holds its decisions is its domain, and each feature's domain is a core. Code without decisions of its own, such as a client for one API, needs no core. The examples model a parcel locker and build on each other.

## The Core

A core is a function from what has happened to what to do next. It reads as the domain's workflow. It can be stopped at every point where it needs the world, and what it is then is a value: printed, compared, built in a test. It does not know who runs it.

The shell is a few lines or one loop, short enough to read at a glance. It does what the core says, waits as long as the core says, and hands in what happened.

Take the first shape that fits:

1. The shell can hand in everything the decision needs, no attempts are counted, and nothing that arrives meanwhile changes what to do: [a function](#values-in-values-out) from values to a value. When an answer shows that more is needed, the result names it, and [a second function, or the same one again](#call-again-with-more), takes the answer. Most cores are this and nothing more, and so is nearly every decision of a command-line program that runs once and exits, however many files it reads and services it asks.
2. The decision counts attempts, or needs a past that the shell cannot keep, such as an earlier part of a long stream. Until the next answer arrives or its deadline passes, everything else can wait, as bytes wait unread in a socket: [a struct for the wait](#one-wait-one-type), with a method that takes the answer.
3. Something else has to be handled meanwhile, such as a key press or a second connection: a state that takes [every input](#one-enum-for-everything-that-can-arrive), and [a value for each request](#a-request-under-way-is-a-value) under way.

The second and third shape are cores that wait, also called sans-I/O: the same workflow, cut where it needs the world. A command-line program that runs once needs one to count its attempts, or when something that arrives meanwhile changes what to do, and seldom otherwise.

| | Rule | Checked by |
| --- | --- | --- |
| Every core | [A pure crate of its own](#split-the-crates) | the compiler, a build without `std` |
| | [Values in, values out](#values-in-values-out) | review |
| | [Every match names every variant](#match-exhaustively) | Clippy, except `matches!` and `if let` |
| | [Bad input is an error value](#bad-input-is-an-error-value) | Clippy, for the forms it knows |
| A core that waits | [One wait, one type](#one-wait-one-type) | the compiler, once the type exists |
| | [One call, one step](#one-call-one-step) that names everything the core asks for | Clippy, in the shell |
| | [One enum for everything that can arrive](#one-enum-for-everything-that-can-arrive), parsed | the compiler |
| | [A request under way is a value](#a-request-under-way-is-a-value) | the compiler |
| | [Every deadline moves](#every-deadline-moves) | a test |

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

`TrackingNumber` below is built the same way. `Compartment` and `Day` wrap an integer that cannot be wrong, so they have a `new` that cannot fail, and derive `Copy` as well.

- Keep the field private, so the parser is the only way in.
- Implement `FromStr` or `TryFrom` when construction can fail. A name, a path or an address can be wrong; only a text that may say anything, such as `struct Source(String)`, has a constructor that accepts everything.
- Hand out borrowed views and domain operations. `&mut` access to the representation, or `Deref` to it, reopens the type.
- Prefer a structure that cannot hold the bad value to a wrapper that checked for it. `[u8; 6]` needs no length check after parsing, and a non-empty list is `struct Shelves { first: Shelf, rest: Vec<Shelf> }`.
- Demand the parsed type as the parameter. A domain function that returns an error for malformed input has a parameter type that is too weak.
- Convert a domain type from a [record](#keep-wire-shapes-in-the-adapter). A derived `Deserialize` fills private fields without calling the parser. Without a domain crate, `#[serde(try_from = "String")]` sends the derive through the parser.

## Give Each State Its Own Type

A flag, a status beside data fields, or options that are only ever `Some` together mark a state that has no type yet, in a private buffer as in a public type:

```rust,ignore
// Wrong: 16 combinations of flag and options, three of which are parcels.
struct Parcel {
    is_stored: bool,
    compartment: Option<u16>,
    code: Option<String>,
    collected_on: Option<u32>,
}
```

Write one struct per state with exactly the data that state has. A state without data is a bare variant. The enum over them is for places that hold a parcel in any state:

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
/// A parcel whose code has matched, so its door may open.
#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct Opening(Stored);

#[derive(Debug, PartialEq, Eq)]
pub struct WrongCode(pub Stored);

impl Stored {
    pub fn collect(self, presented: &PickupCode) -> Result<Opening, WrongCode> {
        if self.code == *presented {
            Ok(Opening(self))
        } else {
            Err(WrongCode(self))
        }
    }
}

impl Opening {
    #[must_use]
    pub fn compartment(&self) -> Compartment {
        self.0.compartment
    }

    #[must_use]
    pub fn opened(self, on: Day) -> Collected {
        Collected { tracking: self.0.tracking, on }
    }
}
```

`Opening` is a proof. Its field is private and it has no public constructor, so a locker driver whose `open` takes an `&Opening` cannot open a compartment before a code has matched. Use such a type wherever one operation may only follow another, and `pub(in path)` where only one module may call.

A case that cannot happen but still needs an arm shows a type that is too weak. One map from a file to a struct of what is known about it has no such cases; three maps over the same files do.

## Match Exhaustively

Name every variant in a `match`, so that a new one breaks the build at every place that must decide about it:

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

`_ =>`, a binding such as `other =>`, `matches!` and `if let` all hide the new variant. Clippy reports the first two, with `wildcard_enum_match_arm` and `match_wildcard_for_single_variants`. It does not look into a tuple or an `Option`, so write out the variants there.

Leave `#[non_exhaustive]` off domain enums, because it forces a `_` arm on every adapter. A published API that reserves room for new variants is the exception.

## Keep Wire Shapes in the Adapter

The adapter deserializes into a record of primitives and converts that into the domain type:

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

Writing is the total direction, `From<&Parcel> for ParcelRecord`. Older formats are read in this one conversion. The domain crate has no serde dependency.

A format takes part in a decision when it says what to read next, or when its size limits what fits. Its parser and its encoder then belong to [the core](#the-core) and work on bytes in memory.

## Values In, Values Out

Every value a decision needs is an argument, the time, the random seed and the bytes read included. What a port trait such as `ParcelRepository` or `Clock` would fetch is an argument as well. The result is a value.

```rust
// crates/parcel/src/lib.rs
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct HoldPolicy {
    remind_after: u32,
    return_after: u32,
}

#[derive(Debug, PartialEq, Eq, thiserror::Error)]
#[error("a parcel would go back before anyone is reminded")]
pub struct RemindsTooLate;

impl HoldPolicy {
    pub fn new(remind_after: u32, return_after: u32) -> Result<Self, RemindsTooLate> {
        if remind_after < return_after {
            Ok(Self { remind_after, return_after })
        } else {
            Err(RemindsTooLate)
        }
    }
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
            Review::Remind { days_left } => remind(sms, &parcel.tracking, days_left)?,
            Review::Return => files.schedule_return(parcel)?,
        }
    }
    Ok(())
}
```

Public functions of a core take data: owned values, `&T`, `&str` and `&[T]`. A closure, a function pointer, a trait object, a bounded type parameter, a reader or a future is code of the caller, and calling it runs the shell inside the decision. Inside the crate, closures and generics are free to use.

A private function follows the same rule: what it changes, it takes by value and returns, together with what it found out. A parameter that it fills in for its caller, such as `effects: &mut Vec<Effect>`, is a result in the wrong place.

## Call Again With More

A second read that the first answer names is a second function: the first returns the name, the shell reads, and the second takes both. Settings that either list the rates or name their file parse to `Rates::Listed(Table)` or `Rates::In(FileName)`, so the type says whether to read on.

Where only the answers tell how many reads there will be, one function returns what is missing and runs once more with everything known by then. A text with includes is `flatten(&root, &files)`, which returns `Missing { files }` or `Text { text }`. The shell reads the missing files into its map and starts over, until none is missing.

- A walk returns all missing entries at once.
- "There is none" is an answer too, and goes into the map as one. A read that failed is an error of the shell, unless the work goes on without it; then it goes into the map as a failure.
- What was drawn or read once, such as a random id or today's date, is handed in unchanged at every call.
- Once a measurement with real input shows that starting over takes longer than the reads, give the walk [a struct for the wait](#one-wait-one-type).

Before a write, make every decision that could still call it off. Writes that belong together come out as one plan: `--dry-run` prints it, and a question to the user comes between the plan and the act.

## One Wait, One Type

Write the workflow first as if it could wait for the world. Where a later step uses the answer, the function ends and returns two things: what it needs, and a struct with what it has to remember. The struct is named for what it waits for. Its method takes `self` and the answer, and runs to the next wait or to the end.

A text message goes out through a gateway that may be busy:

```rust
// crates/parcel/src/lib.rs
use core::time::Duration;

const PAUSES: [Duration; 3] =
    [Duration::from_secs(1), Duration::from_secs(5), Duration::from_secs(25)];

#[derive(Debug, PartialEq, Eq)]
pub enum NotSent {
    Busy { retry_after: Option<Duration> },
    NoConnection,
    UnknownNumber,
}

#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub enum Attempt {
    Send { after: Duration, next: Sending },
}

#[derive(Debug, PartialEq, Eq)]
pub struct GaveUp;

#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct Sending {
    pauses_left: &'static [Duration],
}

pub fn first_attempt() -> Attempt {
    Attempt::Send { after: Duration::ZERO, next: Sending { pauses_left: &PAUSES } }
}

impl Sending {
    pub fn failed(self, why: &NotSent) -> Result<Attempt, GaveUp> {
        let (&pause, pauses_left) = self.pauses_left.split_first().ok_or(GaveUp)?;
        let after = match why {
            NotSent::Busy { retry_after } => retry_after.unwrap_or(pause),
            NotSent::NoConnection => pause,
            NotSent::UnknownNumber => return Err(GaveUp),
        };
        Ok(Attempt::Send { after, next: Sending { pauses_left } })
    }
}
```

```rust
// crates/lockers/src/main.rs
fn remind(sms: &SmsGateway, parcel: &TrackingNumber, days_left: u32) -> Result<(), ShellError> {
    let mut attempt = first_attempt();
    loop {
        let Attempt::Send { after, next } = attempt;
        clock::sleep(after);
        match sms.remind(parcel, days_left) {
            Ok(()) => return Ok(()),
            Err(why) => attempt = next.failed(&why)?,
        }
    }
}
```

The struct holds the pauses that are left, so the shell keeps no count, and after the last failure it has nothing to go on with. With a limit on the total time, the method takes the time as well, and gives up when the gateway names a delay beyond the limit.

- Several waits in one workflow are several structs. When they ask for different things, each variant of the step carries its own struct as `next`. When all ask for the same, such as a range of bytes, `next` is an enum over them.
- A wait with a deadline takes an enum: the answer, or `Woke` once the time has come. The STUN client below is one.
- Ask for a range of bytes that fits the memory limit, and check every offset and length against the size of the file before asking. A result that can outgrow the memory leaves in pieces, as a field of the steps that can have one.

## One Call, One Step

A call takes the state and one thing that happened. It consumes the state and returns a step, an enum. Everything the core wants from the shell is a field of the step: what to send, what to look up, until when to wait. The state that goes on is the field `next`.

The shell can then reach `next` only through a pattern, and Clippy reports a pattern that hides another field behind `..` or `_`. This is why a variant names its fields, why `Step::Send` below carries the request, and why a step is an enum even if it has a single variant.

A STUN client asks a server for its own public address over UDP, where packets get lost:

```rust
// crates/stun/src/lib.rs
use core::{net::SocketAddr, time::Duration};

const RESEND_AFTER: Duration = Duration::from_millis(500);

/// A request is out, and no answer has arrived.
#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct Waiting {
    request: Request,
    resend_at: Uptime,
    resends_left: u8,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Input {
    Answer { to: Request, address: SocketAddr },
    Woke,
}

#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub enum Step {
    Send { request: Request, until: Uptime, next: Waiting },
    Wait { until: Uptime, next: Waiting },
    Found { address: SocketAddr },
}

#[derive(Debug, PartialEq, Eq)]
pub struct NoAnswer;

pub fn ask_address(request: Request, now: Uptime) -> Step {
    send(request, 2, now)
}

fn send(request: Request, resends_left: u8, now: Uptime) -> Step {
    let resend_at = now.after(RESEND_AFTER);
    Step::Send { request, until: resend_at, next: Waiting { request, resend_at, resends_left } }
}

impl Waiting {
    pub fn step(self, input: Input, now: Uptime) -> Result<Step, NoAnswer> {
        match input {
            Input::Answer { to, address } if to == self.request => Ok(Step::Found { address }),
            Input::Answer { .. } | Input::Woke if now < self.resend_at => {
                Ok(Step::Wait { until: self.resend_at, next: self })
            }
            Input::Answer { .. } | Input::Woke => {
                let resends_left = self.resends_left.checked_sub(1).ok_or(NoAnswer)?;
                Ok(send(self.request, resends_left, now))
            }
        }
    }
}
```

`Request` holds the random id that the shell drew for it, and an answer counts only if it names that id. `Uptime` is the time since the program started; `after` adds to it without overflow. The shell is the loop, under blocking I/O and under Tokio alike:

```rust
// crates/public-ip/src/main.rs
fn public_address(stun: &StunSocket) -> Result<SocketAddr, ShellError> {
    let mut step = ask_address(random::request(), clock::uptime());
    loop {
        let (until, waiting) = match step {
            Step::Send { request, until, next } => {
                stun.send(request)?;
                (until, next)
            }
            Step::Wait { until, next } => (until, next),
            Step::Found { address } => return Ok(address),
        };
        let input = stun.receive_until(until)?;
        step = waiting.step(input, clock::uptime())?;
    }
}
```

- A failure that ends the work and owes nothing more is the `Err` of a `Result`. One that still owes something, such as a last reply or the entries already read, is a variant of the step. A failure that the work survives is an input.
- Several effects of one call are a list in the step, `effects: Vec<Effect>`, and `Effect` names its fields as well. The shell carries out the whole list before it hands in the next input.
- When what is sent depends on the moment of sending, "ready to send" is an input, and its step carries the packet.
- Put `#[must_use]` on the type of a state or step; a function that returns one then needs none.
- `Input`, `Step` and `Effect` are the words that every core with several inputs shares. All other names come from the domain.
- The shell keeps the state in a local variable of its loop. Where a framework keeps it in a field, `std::mem::take` lends it out for the call, and its default is a legal state that does nothing.

## One Enum for Everything That Can Arrive

A packet, a key press, the time and a finished request are variants of one `Input`. The shell decides how to wait for them: a read timeout, a channel or `select!`. In a core with a deadline, the time comes beside every input, because any of them can start one.

The adapter parses what it can parse alone. Bytes that only the state can make sense of, such as half a line or an encrypted packet, are an input too, and the core parses them. Input that is malformed is an input of its own when the domain answers it, as a server answers a bad request, or when its arrival alone means something, as it does for a timer that measures silence. Otherwise the adapter drops it.

An input can arrive in a state that has no use for it:

- It means nothing here, such as an answer to somebody else's request. It shares the arms of `Woke`, as in the STUN client.
- It comes too early, such as the next request while the last one is being answered. Keep it in a field of the state, and handle it in the step that makes room for it.
- It comes too late, after the deadline but before the shell reports it. Take it, unless the limit is part of an agreement, such as "within one second"; then guard the arm of the answer with `now`.

## A Request Under Way Is a Value

When other things go on until the answer arrives, the state goes on by itself, and the request is a small value of its own. It leaves in an effect and comes back with its answer in an input:

```rust
// crates/parcel/src/lib.rs
/// A payment that is under way.
#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct Charging {
    tracking: TrackingNumber,
    fee: Cents,
}

impl Charging {
    #[must_use]
    pub fn fee(&self) -> Cents {
        self.fee
    }
}

#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct Station {
    parcels: BTreeMap<TrackingNumber, Stored>,
    fee: Cents,
}

#[derive(Debug, PartialEq, Eq)]
pub enum Input {
    Entered(PickupCode),
    Paid(Charging),
    Declined(Charging),
}

#[derive(Debug, PartialEq, Eq)]
pub enum Effect {
    Charge { charging: Charging },
    Open { opening: Opening },
    Refund { amount: Cents },
    Show { message: Message },
}

#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub enum Step {
    Go { next: Station, effects: Vec<Effect> },
}

impl Station {
    pub fn step(mut self, input: Input) -> Step {
        let effects = match input {
            Input::Entered(code) => vec![self.charge(&code)],
            Input::Paid(charging) => match self.parcels.remove(&charging.tracking) {
                Some(parcel) => vec![
                    Effect::Open { opening: Opening(parcel) },
                    Effect::Show { message: Message::TakeParcel },
                ],
                None => vec![Effect::Refund { amount: charging.fee }],
            },
            Input::Declined(_) => vec![Effect::Show { message: Message::Declined }],
        };
        Step::Go { next: self, effects }
    }

    fn charge(&self, code: &PickupCode) -> Effect {
        match self.parcels.values().find(|parcel| parcel.code == *code) {
            Some(parcel) => {
                let charging = Charging { tracking: parcel.tracking.clone(), fee: self.fee };
                Effect::Charge { charging }
            }
            None => Effect::Show { message: Message::UnknownCode },
        }
    }
}
```

```rust
// crates/lockers/src/main.rs
fn serve(mut station: Station, panel: &Panel, payments: &Payments) -> Result<(), ShellError> {
    while let Some(input) = panel.next_input()? {
        let Step::Go { next, effects } = station.step(input);
        station = next;
        for effect in effects {
            match effect {
                Effect::Charge { charging } => payments.start(charging),
                Effect::Open { opening } => panel.open(&opening)?,
                Effect::Refund { amount } => payments.refund(amount)?,
                Effect::Show { message } => panel.show(message)?,
            }
        }
    }
    Ok(())
}
```

- `Charging` has private fields and is not `Clone`, so an answer without a request, or a second answer to one, does not compile.
- By the time an answer returns, the state has moved on. Find what it belongs to by something that never repeats, and return what an outdated answer calls for, here `Refund`. A tracking number never repeats; a text does, so an editor counts its edits and compares the count.
- The shell keeps the request and gives the worker a copy of what it reads from it. When the worker dies, the shell still has the request to report as failed. Report it only when it can no longer succeed: a payment that may still go through stays under way. A time limit belongs to the core only when the core does something at that moment, such as sending again.
- An effect whose failure matters to the domain is a request as well. If the door can jam, the `Opening` comes back in an input, and the parcel inside it returns to the station.

## Every Deadline Moves

After every step, `until` is later than `now`, or there is no deadline. Whatever arrives after the deadline therefore also does the work that is due, unless it is what the deadline waited for: a user who goes on typing does not hold up the ping, and a late pong still counts. A failed attempt moves the deadline as well, and a state that can do nothing at its deadline has none. Test it with a loop that sleeps exactly until the deadline:

```rust
#[test]
fn a_silent_server_gets_three_requests() {
    let (mut now, mut sent_at) = (Uptime::START, Vec::new());
    let mut step = ask_address(REQUEST, now);
    loop {
        let (until, waiting) = match step {
            Step::Send { request, until, next } => {
                sent_at.push((now, request));
                (until, next)
            }
            Step::Wait { until, next } => (until, next),
            Step::Found { address } => panic!("nobody answered as {address}"),
        };
        assert!(until > now);
        now = until;
        step = match waiting.step(Input::Woke, now) {
            Ok(step) => step,
            Err(NoAnswer) => break,
        };
    }
    let second = Uptime::START.after(RESEND_AFTER);
    let third = second.after(RESEND_AFTER);
    assert_eq!(sent_at, [Uptime::START, second, third].map(|at| (at, REQUEST)));
}
```

A core with several inputs also gets a [property test](test.md#fixtures-and-repeatability): random inputs at random times, late ones included, and after every step a check of what must always hold: the deadline lies ahead, and no parcel is opened twice.

## Bad Input Is an Error Value

Every index, sum and conversion in a core has a form that returns `Option` or `Result`: `get`, `checked_add`, `split_at_checked`, `try_from`. The parser turns the failure into the error that names what was wrong.

The lints below cover indexing, arithmetic, `as`, `unwrap` and `panic!`. These calls panic as well, among others, and no lint knows them: `map[&key]`, `sum`, `product`, `remove`, `drain`, `split_at`, `copy_from_slice`, `chunks`, `BTreeMap::range`, `Duration::from_secs_f64`, and `with_capacity` or `vec![0; n]` with a length taken from the input. Nested input overflows the stack of a function that calls itself, and dropping a deeply nested value does so too: limit the depth.

## Keep I/O out of the Domain

I/O is anything that makes two calls with equal arguments differ, or that something outside the call can observe. In a crate without `std`, review looks for what is left: a static or a cell that changes, the address of a value, `log` and `tracing`, the code of a caller, and code under a `cfg` that the build without `std` skips.

An `async fn` performs no I/O by itself. It stays out of a core because its paused state is hidden: it has no name, and cannot be printed, compared or built in a test.

## Split the Crates

Cargo checks this boundary on every build. Each feature that decides something gets a pure crate. The binary holds the rest: the wiring, the clock, the arguments, the threads, and an adapter for each outside system, such as one file format or one service, as a module of its own.

An adapter becomes a crate for the reasons in [Modules](modules.md#modules-and-crates), most often because a second crate uses it, as `parcel-files` here:

```text
crates/
├── parcel/         # pure: types and decisions
├── parcel-files/   # adapter: reads and writes parcel files
├── lockers/        # binary: arguments, configuration, wiring
│   └── src/sms.rs  # adapter: sends reminders
└── parcel-export/  # binary: prints the stored parcels
```

Adapters depend on the domain, never on each other; between modules of one binary, review checks this. The domain depends on no adapter, its own or another feature's. What several cores share, such as `Uptime`, is a pure crate too.

The root file of a pure crate:

```rust
// crates/parcel/src/lib.rs
#![no_std]
#![forbid(unsafe_code)]
#![deny(missing_debug_implementations)]
#![cfg_attr(not(test), deny(clippy::wildcard_enum_match_arm))]
#![cfg_attr(not(test), deny(clippy::match_wildcard_for_single_variants))]
#![cfg_attr(not(test), deny(clippy::arithmetic_side_effects, clippy::as_conversions))]
#![cfg_attr(not(test), deny(clippy::indexing_slicing, clippy::string_slice))]
#![cfg_attr(not(test), deny(clippy::unwrap_used, clippy::expect_used))]
#![cfg_attr(not(test), deny(clippy::panic, clippy::unreachable))]

extern crate alloc;
#[cfg(test)]
extern crate std;
```

`not(test)` leaves the tests free to panic. The crate that runs a core has lines of its own. The last needs Clippy 1.99; leave it out on an older toolchain:

```rust
// crates/lockers/src/main.rs
#![deny(clippy::let_underscore_must_use, clippy::unneeded_field_pattern)]
#![deny(clippy::wildcard_enum_match_arm, clippy::match_wildcard_for_single_variants)]
#![deny(clippy::rest_pattern_accessible_field)]
```

With the [rust package](../../gens/rust/README.md#cores), leave the Clippy lines out of both files and mark the core in `gens.ncl`, as in `cargo.crates.parcel.core = true`. The gate then runs these lints on every core and on every binary that uses one, and builds the cores without `std`.

`alloc` has `String`, `Vec`, `Box` and `BTreeMap`; it has no `HashMap`. Dependencies need their `std` feature off, as in `thiserror = { version = "2", default-features = false }`.

`#![no_std]` covers the crate itself, and a dependency can bring `std` back. Building for a target that has no `std` checks the whole graph, so run it in CI unless `core = true` does it:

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
  { crate = "parcel-files", wrappers = ["lockers", "parcel-export"] },
]
```

With the [rust package](../../gens/rust/README.md), `cargo.crates` declares the edges between members, and gens writes these entries.

## Mark the Crates That Perform I/O

With the [rust package](../../gens/rust/README.md#io-is-denied-by-default), Clippy denies I/O and printing in every crate. The package's `clippy.toml` holds the list; without the list the lint has nothing to deny. An adapter opts out at the top of its file, the root of a crate or a module of the binary, and says what it does:

```rust
// crates/parcel-files/src/lib.rs
#![expect(clippy::disallowed_methods, reason = "adapter: reads and writes parcel files")]
```

In `main.rs` the line goes on the function that needs it, such as the one that reads the arguments, so the rest of the binary stays checked. A decision that needs it is in the wrong place; move the I/O to an adapter.

## Bring Existing Code There

Move one decision at a time:

1. Pick a decision that is buried between reads and writes. Collect what it reads into arguments and what it does into a result, and move the function into a pure crate.
2. Build that crate without `std`, and add the build to CI.
3. Switch on the lints at the top of its root file. What cannot be fixed at once gets `#[expect(lint, reason = "…")]`. With the rust package, `core = true` does this step and the one before.
4. Where a decision needs one more answer, let its result [name it](#call-again-with-more). Give a workflow that waits its steps, and let the shell become a loop.

Until a module has moved, it can take back the opt-out of its crate, and no nested `expect` can lift this:

```rust
// src/review.rs
#![forbid(clippy::disallowed_methods, clippy::disallowed_types)]
```

Clippy sees direct calls only: a module that calls a helper which reads a file passes.

## What Types Do Not Carry

- That the shell carries out every effect and hands in every answer needs a test of the shell, with a fake in place of the world, that fails when an effect stays undone or an answer is dropped.
- Uniqueness across records, and agreement between a record and the disk, are pure predicates with tests.
- A parcel past its return date is undesirable and legal. Represent it, and let a decision handle it.
- A checked wrapper is only as sound as the module around it. Cover its parser with [property tests](test.md#fixtures-and-repeatability).

## Review Prompts

- Is this the first of the three shapes that fits? If the core waits, which reason under 2 or 3 holds?
- Is anything written that a later decision could have called off?
- Can any public constructor, field, `&mut` accessor or derive produce an invalid value?
- Which combinations of flags, options or maps does no feature produce?
- Does the shell act on every field of the step?
- Which answer could arrive late or never, and what happens then?

## Related

- [Types](types.md): newtype layout, builders, derives
- [Errors](errors.md): error types for callers, recovering inputs
- [Modules](modules.md): visibility, workspaces, features
- [Quality](quality.md#idiomatic-rust-by-need): the Rust form for each common need
- [Source catalog](resources.md#domain-modeling-and-architecture): King, Wlaschin, sans-I/O examples, rust-analyzer's crate invariants
