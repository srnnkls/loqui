---
paths: "**/*.py"
---

# Python: async and waiting

Read the [opening page](README.md) first: its rules hold here too.

## Tasks

- Make a function `async` only when it awaits I/O, not because its caller is.
- Start concurrent work in an `asyncio.TaskGroup`, not with `gather`. One failure cancels the rest and arrives in an `ExceptionGroup`: `except LoanError` around the group misses it, `except* LoanError` takes it. Write no `return`, `break`, `continue` or `raise` inside `except*`: keep the group in a name and go on after it.
- Let a task that may fail alone catch its own failure by name and return it.
- Bound running tasks with `asyncio.Semaphore(n)` and queued work with `asyncio.Queue(maxsize=n)`. End the workers with `queue.shutdown()` once every producer is done, and let each return on `asyncio.QueueShutDown`: in a `TaskGroup` it cancels those still at work.
- Close an async generator that a loop may leave early, `async with aclosing(rows()) as items:`; otherwise its `finally` runs at some later time.
- Keep a reference to every task and look at its result; the failure of one that nobody awaits is reported only at garbage collection.
- What was read before an `await` can be out of date after it: ten tasks that each add 1 gave 1. Check again under an `asyncio.Lock`, or change the value without an `await` between.

## Deadlines

- Put one `asyncio.timeout(seconds)` around every whole request. The timeout of httpx or of a socket bounds single reads, so a server that sends a byte now and then holds the client for ever.
- Catch both `TimeoutError` and `httpx.TimeoutException` around it, and call `raise_for_status()`.
- A deadline cancels the wait, not the work. A thread of `to_thread` runs on; for a child process call `kill()` and `wait()` in `finally` while its `returncode` is `None`; on one that has ended `kill()` raises. Code that never awaits outlasts its deadline.
- A deadline fires once: give an `await` in `finally` or in a rollback its own.
- Never swallow `CancelledError`: `except BaseException` raises again, and `suppress(asyncio.CancelledError)` loses the deadline. Wait for a task you cancelled yourself with `asyncio.wait({task})`.
- In synchronous code compare `time.monotonic()` after each chunk.

## Blocking work

- Call nothing that blocks in `async def`. The lints see `open`, `time.sleep` and `subprocess`, but neither `sqlite3` nor a plain function of your own that performs I/O. Put the whole job into one `asyncio.to_thread`, with `sqlite3` from connect to close.
- Run a long computation in `asyncio.to_thread` to keep the loop alive, in a `ProcessPoolExecutor` to make it faster too.

## Transactions

Roll back on `BaseException`: a deadline arrives as `CancelledError`, which `except Exception` lets pass.

```python
@asynccontextmanager
async def transaction(connection: Connection) -> AsyncGenerator[None]:
    await connection.execute("BEGIN")
    try:
        yield
        await connection.execute("COMMIT")
    except BaseException:
        async with asyncio.timeout(5):
            await connection.execute("ROLLBACK")
        raise
```

Finish writes that belong together in one task you keep: `await asyncio.shield(task)`, and on `CancelledError` run `await asyncio.wait({task})` and `task.result()` before you raise again. The end of the loop cancels a task that nobody awaits.

## A core that waits

Also called sans-I/O. Where the program waits between attempts, write one frozen dataclass per wait. Its method takes the failure and returns the next attempt or the end; the shell sleeps and sends. Where something else can arrive meanwhile, write `step(self, message, now)`, which returns a union of steps. A coroutine is no core, and neither is a generator that awaits.

```python
PAUSES = (1.0, 5.0)
LONGEST = 60.0


@dataclass(frozen=True, kw_only=True)
class Sending:
    pauses_left: tuple[float, ...]

    def failed(self, why: NotSent) -> Attempt | GaveUp:
        match why:
            case UnknownNumber():
                return GaveUp()
            case Busy(retry_after=retry_after):
                if not self.pauses_left:
                    return GaveUp()
                pause, *rest = self.pauses_left
                after = pause if retry_after is None else min(retry_after, LONGEST)
                return Attempt(after=after, next=Sending(pauses_left=tuple(rest)))
            case _:
                assert_never(why)


@dataclass(frozen=True, kw_only=True)
class Attempt:
    after: float
    next: Sending


def first_attempt() -> Attempt:
    return Attempt(after=0.0, next=Sending(pauses_left=PAUSES))
```

## Tests

Order tasks in a test by events, not by sleeping, and hand the shell the function that sleeps.
