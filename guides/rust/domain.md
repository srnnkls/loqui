---
paths: "**/*.rs, **/Cargo.toml"
---

# A Core That Waits (Sans-I/O)

Read this page when a decision counts attempts, needs a past the shell cannot keep, or handles something else meanwhile, for a function that [asks for more](#call-again-with-more), and for the [root files](#root-files), [old code](#bring-existing-code-there) and [git in tests](#git-in-tests). Every other decision is [a function](README.md#4-functional-core-imperative-shell).

## Call again with more

- Return at once all entries that the next round is sure to need: `Missing { files }` or `Text { text }`. The shell reads them into its map and calls again with everything.
- Put "there is none" into the map as an answer; a walk that never ends got an empty or partial one. A read that failed is an error of the shell, unless the work goes on without it: then the failure goes into the map.
- Hand in unchanged at every call what was drawn or read once, such as a random id or today's date.
- Turn the walk into a struct only once a measurement with real input shows that starting over takes longer than the reads.

## One wait, one type

End the function where a later step needs an answer. Return what it needs and a struct with what it has to remember, named for what it waits for. Its method takes `self` and the answer.

```rust
// core
#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub enum Attempt {
    Send { after: Duration, next: Sending },
}

#[derive(Debug, PartialEq, Eq, thiserror::Error)]
#[error("gave up sending")]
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

// shell
let mut attempt = first_attempt();
loop {
    let Attempt::Send { after, next } = attempt;
    clock::sleep(after);
    match sms.remind(parcel, days_left) {
        Ok(()) => return Ok(()),
        Err(why) => attempt = next.failed(&why)?,
    }
}
```

- The struct holds the pauses left, so the shell keeps no count; `first_attempt()` stands before the loop. The shell sleeps a named delay in full. With a limit on the total time, the method takes the time as well and gives up when the delay goes beyond it.
- The core names the failures it reads, `NotSent`; the adapter translates its errors into them and switches off the retries of the client library.
- Where many instances call one service, hand in a random share of the pause, which the method adds, so that they do not all come back at once.
- A wait whose answer may still come after the deadline takes an enum, the answer or `Woke`, and returns `until`, as in [one call, one step](#one-call-one-step). An attempt that its deadline ends is a failure the shell reports.
- Several waits are several structs. Each variant of the step carries its own as `next`; where all ask for the same, `next` is an enum over them.
- Check that an answer belongs to the question: the id of a request, the offset and length of a range.
- Ask for a range of bytes no larger than a constant of the core, after a check of offset and length against the file's size. A result that can outgrow the memory leaves in pieces, as a field of the steps.

## One call, one step

- A call consumes the state, takes one thing that happened, and returns a step: an enum with named fields, even with a single variant. Everything the core wants is a field: what to send, what to look up, until when to wait. The state goes on in the field `next`. Do not copy `&mut self` with a queue behind `poll_*` from `quinn-proto` or `str0m`, nor return a tuple `(Self, Vec<Effect>)`: a caller can overlook what those hold.
- The shell calls it in one place and matches every field, without `..` or `_`.
- Everything that can arrive is a variant of one `Input`: a packet, a key, an answer, `Closed` at the end of a stream, `Woke` when the time has come. Only the state knows whether the end came too early. The time is an argument beside it.

```rust
// core
#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct AwaitingAnswer {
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
    Send { request: Request, until: Uptime, next: AwaitingAnswer },
    Wait { until: Uptime, next: AwaitingAnswer },
    Found { address: SocketAddr },
}

impl AwaitingAnswer {
    pub fn step(self, input: Input, now: Uptime) -> Result<Step, NoAnswer> {
        match input {
            Input::Answer { to, address } if to == self.request => Ok(Step::Found { address }),
            Input::Answer { to: _, address: _ } | Input::Woke if now < self.resend_at => {
                Ok(Step::Wait { until: self.resend_at, next: self })
            }
            Input::Answer { to: _, address: _ } | Input::Woke => {
                let resends_left = self.resends_left.checked_sub(1).ok_or(NoAnswer)?;
                Ok(send(self.request, resends_left, now))
            }
        }
    }
}

// shell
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
```

- Several effects of one call are a list in the step, `Go { next: Station, effects: Vec<Effect> }`. The shell carries out the whole list before the next input; only a test sees a loop that stops after the first.
- A failure that ends the work and owes nothing is the `Err`. One that still owes something, a last reply or the entries read so far, is a variant of the step. One that the work survives is an input.
- `until` is later than `now`, and a state that can do nothing then has none. A failed attempt moves it. Whatever arrives after the deadline also does the work that is due, unless the deadline waited for it. An adapter with no time left returns `Woke`: `set_read_timeout` refuses zero.
- Test that with a loop that sleeps exactly until each deadline and asserts `until > now`, and with random inputs at random times, late ones included, after which the domain's own rules still hold. Where the work has an end, let every answer arrive and assert it. Cut the bytes of a stream at random places and expect the same result.
- An input can mean nothing here: it shares the arms of `Woke`. It can come too early: keep it in a field, up to a limit that is a constant of the core, and handle it in the step that makes room. It can come late: take it, unless the limit is part of an agreement.
- The adapter parses what it can parse alone. Bytes only the state can read are an input, and so is malformed input that the domain answers or whose arrival counts. The adapter drops the rest of what comes over a network, and it does not end the loop; a broken record of a file is reported.
- When what is sent depends on the moment of sending, "ready to send" is an input and its step carries the packet.
- The shell keeps the state in a local variable. Where a framework keeps it in a field, take it out with `std::mem::take` and await nothing until it is back; its `Default` is a legal state that does nothing.

## A request under way is a value

```rust
/// A payment that is under way: private fields, no `Clone`, no public constructor.
#[derive(Debug, PartialEq, Eq)]
#[must_use]
pub struct Charging { tracking: TrackingNumber, fee: Cents }

#[derive(Debug, PartialEq, Eq)]
pub enum Input { Entered(PickupCode), Paid(Charging), Declined(Charging) }

#[derive(Debug, PartialEq, Eq)]
pub enum Effect { Charge { charging: Charging }, Open { opening: Opening }, Refund { amount: Cents } }
```

- The request leaves in an effect and comes back in an input, so an answer without a request, or a second one, does not compile. A request that outlives the process gets a constructor for the storage adapter.
- Find what an answer belongs to by something that never repeats, and return what an outdated answer calls for, here `Refund`.
- The shell keeps the request and gives the worker a copy of what it reads, so a dead worker's request can still be reported. Report it as failed only when it can no longer succeed.
- An effect whose failure matters to the domain is a request as well.

## Root files

```rust
// core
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

// the binary that runs a core
#![deny(clippy::let_underscore_must_use, clippy::unneeded_field_pattern)]
#![deny(clippy::wildcard_enum_match_arm, clippy::match_wildcard_for_single_variants)]
#![deny(clippy::rest_pattern_accessible_field)]
```

Leave out the last line on a Clippy older than 1.99. With the rust package, leave out every line that names a Clippy lint; `cargo.crates` does the rest. Without it, build the core for a target without `std`, also in CI: `cargo build -p parcel --target wasm32v1-none`. Copy the package's `clippy.toml`, which holds the list of I/O calls, and its `lints.toml` into the root's `[workspace.lints]`, and pin the edges between crates in `deny.toml`:

```toml
[bans]
deny = [{ crate = "parcel-files", wrappers = ["lockers", "parcel-export"] }]
```

## Bring existing code there

1. Pick one decision between reads and writes. Turn what it reads into arguments and what it does into a result, and move it into a core.
2. Mark the core once the moved decision passes its lints; move less at once if it does not.
3. Close a module that performs no I/O any more but still stands in the binary with `#![forbid(clippy::disallowed_methods, clippy::disallowed_types)]`. Clippy sees direct calls only, so this does not replace the core.

## Git in tests

```rust
fn git(dir: &Path) -> std::io::Result<Command> {
    let names = Command::new("git").args(["rev-parse", "--local-env-vars"]).output()?;
    if !names.status.success() {
        return Err(std::io::Error::other("git rev-parse failed"));
    }
    let mut command = Command::new("git");
    for name in String::from_utf8_lossy(&names.stdout).lines() {
        command.env_remove(name);
    }
    command
        .current_dir(dir)
        .env("XDG_CONFIG_HOME", "/dev/null")
        .env("GIT_CONFIG_GLOBAL", "/dev/null")
        .env("GIT_CONFIG_NOSYSTEM", "1");
    for role in ["AUTHOR", "COMMITTER"] {
        command
            .env(format!("GIT_{role}_NAME"), "Test")
            .env(format!("GIT_{role}_EMAIL"), "test@example.invalid")
            .env(format!("GIT_{role}_DATE"), "2026-01-01T00:00:00Z");
    }
    Ok(command)
}
```

A program given another repository's path removes the same variables and sets none.
