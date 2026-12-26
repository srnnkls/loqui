---
paths: "**/*.zig"
---

# Zig: tasks and waiting

## Tasks

- Use `io.async` and `Group.async` where running the function at once is correct too: it may finish before the call returns. Use `io.concurrent` where both sides must progress. It can fail with `error.ConcurrencyUnavailable`; report that, and do not call the function directly instead.
- Write `defer _ = task.cancel(io) catch {};` right after the start. Where the result owns memory write `defer if (task.cancel(io)) |owned| gpa.free(owned) else |_| {};`, and `errdefer` with the same text where the function returns the result. `cancel` waits, so arguments, buffers and `io` must outlive it. A task that returns `void` needs no `catch`.
- `await` and `cancel` return the same result again. Give an owned one a single place that frees it. A cancelled task may have succeeded all the same.
- Copy no running future, and call its methods from one task only.
- Hold several tasks of one owner in a group: `var group: std.Io.Group = .init; defer group.cancel(io);`, then `try group.await(io)`. A group collects no results and no errors, and `await` succeeds although a child was cancelled: let each task write its outcome into a slot of its own.
- Use `std.Io.Mutex`, `Condition`, `Event` and `Queue`. Hold no lock across I/O or a callback, except for the read and the write that it orders.

## Cancellation and deadlines

- Return `error.Canceled`, and never retry it. The request comes once, so a task that swallows it goes on for ever. A function that cannot return it calls `io.recancel()`.
- Call `try io.checkCancel()` between pieces of a long calculation.
- Cancelling undoes nothing: what was written stays written. Shield only a short cleanup, with `io.swapCancelProtection(.blocked)` and a `defer` that swaps back.
- Write a deadline once and pass it to each wait: `timeout.toDeadline(io)` of a `std.Io.Timeout` on the clock `.awake`; `.real` jumps when somebody sets the clock. `io.operateTimeout` and `std.Io.Batch` take the members of `std.Io.Operation` only.
- Free the losers of a race, which may have succeeded: `while (race.cancel()) |rest| switch (rest) { … }`. Give `std.Io.Select` a slot for every task.

## Programs

- `std.process.run` ends with `error.StreamTooLong` beyond a limit. To keep the last part of a long output, `spawn` the program and read its pipes yourself, each in a task: a pipe that nobody reads stops the program.
- `child.kill(io)` and the timeout of `run` send TERM to the program and wait: one that ignores it runs on, and so does what it has started. To end both, give it a group of its own, `.pgid = 0`, and call `std.posix.kill(-child.id.?, .KILL)` before `child.kill(io)`. Such a group no longer gets the terminal's Ctrl-C: pass the signal on.

## A core that waits

Also called sans-I/O. Where attempts are counted, write a struct for the wait. Its function takes the answer and returns a `union(enum)` that says what to do and carries the next state; the shell sleeps, sends and calls again. Where something else can arrive meanwhile, let one function take every input and the time, and let the state name when it wants the next call.

```zig
pub const Refusal = union(enum) { busy: ?u32, unknown_number };

pub const Step = union(enum) {
    send: struct { after_s: u32, next: Sending },
    give_up,
};

pub const Sending = struct {
    pauses_s: []const u32,

    pub fn refused(sending: Sending, why: Refusal) Step {
        switch (why) {
            .unknown_number => return .give_up,
            .busy => |retry_after_s| {
                if (sending.pauses_s.len == 0) return .give_up;
                return .{ .send = .{
                    .after_s = retry_after_s orelse sending.pauses_s[0],
                    .next = .{ .pauses_s = sending.pauses_s[1..] },
                } };
            },
        }
    }
};
```

- Give each request an id, let its answer carry it, and let the state take a late or double answer as an input like any other.
- Return the count of consumed bytes from a parser of a stream, and a result for "not yet complete".
- Bound the work of each turn of a service loop, and name what ends it.

## Tests

- Compare the state machine with a small model over generated events.
- Run tasks on `std.Io.Threaded.init(gpa, .{ .async_limit = .nothing, .concurrent_limit = .nothing })` as well: it shows a task that needed concurrency.
- Test a cancellation before the work, during I/O and after a resource was made, and the failure of the parent.
