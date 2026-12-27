---
paths: "**/*.go"
---

# Go Concurrency

## Goroutines

- Write the API synchronous and let the caller start goroutines. Give each one an owner, an end and a join.
- Start one per item of an input only under a limit: `group.SetLimit(n)` of `errgroup`.
- Run tasks that return errors in `errgroup.WithContext`, and let each watch the group's context: `Wait` waits for all of them.
- A panic in any goroutine ends the process, under `errgroup` and `WaitGroup.Go` too.

## Context and time

- Pass on the context you got, and set one timeout where the budget is owned. Return `context.Cause(ctx)` wrapped.
- A context stops no lock and no plain `Read`: set a deadline, or call `Close`, from `context.AfterFunc(ctx, …)`, and call the `stop` it returns after the read, or a later `cancel()` ends the next read. A type that wraps an `http.ResponseWriter` needs `Unwrap() http.ResponseWriter`, or no handler below it can set a deadline or flush.
- Run a write that must end after the client has gone under `context.WithoutCancel(ctx)` with a timeout of its own.
- `select` picks at random among ready cases. Where nothing may happen after a cancellation, check `ctx.Err()` before the effect.
- Set `http.Client{Timeout: …}`: `http.DefaultClient` waits for ever.
- `exec.CommandContext` kills the direct child only, and `Run` waits for its grandchildren when the output goes into a buffer. Set `cmd.WaitDelay`.
- Start `run` with `signal.NotifyContext`: `os.Exit` in `main` skips deferred calls. Release the signals with `context.AfterFunc(ctx, stop)`, so that a second Ctrl-C ends a shutdown that hangs. `Serve` returns `http.ErrServerClosed` at once, so wait for `Shutdown`. Its context has a timeout and outlives `ctx`: `context.WithTimeout(context.WithoutCancel(ctx), 10*time.Second)`.

## Channels

- Select on `ctx.Done()` in the send as well as in the receive:

```go
func Forward(ctx context.Context, input <-chan int, output chan<- int) error {
	for {
		select {
		case <-ctx.Done():
			return fmt.Errorf("receive: %w", context.Cause(ctx))
		case value, ok := <-input:
			if !ok {
				return nil
			}
			select {
			case <-ctx.Done():
				return fmt.Errorf("send: %w", context.Cause(ctx))
			case output <- value:
			}
		}
	}
}
```

- Read with `value, ok`, and set a closed channel to nil in a `select` loop, or the loop spins.
- Make the channel for one answer `make(chan T, 1)`, so that the sender can end when nobody waits any more.

## Locks

- Hold a lock with `defer mu.Unlock()` and store a changed value in one statement: `net/http` recovers a handler's panic, and a Go mutex does not poison.
- Call nothing that waits under a lock, except the read and the write the lock is there to order. After work outside it, check again under it what you read before.
- `sync.OnceValues` keeps an error for good: there is no retry.

## Tests

- Test timers with `synctest.Test`, new in 1.25, and move time with `synctest.Sleep`, new in 1.27: one nanosecond before the deadline and on it. Time stands still while a goroutine waits for a mutex, the network or a system call; serve HTTP there with `httptest.NewTestServer(t, handler)`.
- `t.Context()` ends just before the cleanups: join workers in `t.Cleanup`, not in a `defer`.
- Look for goroutines blocked for good with `pprof.Lookup("goroutineleak")`, new in 1.27.

```go
func TestRemindGivesUp(t *testing.T) {
	synctest.Test(t, func(t *testing.T) {
		start, calls := time.Now(), 0
		send := func(context.Context) error { calls++; return errBusy }
		err := Remind(t.Context(), send, []time.Duration{time.Minute, time.Hour})
		if !errors.Is(err, reminder.ErrNoAttemptsLeft) || calls != 3 || time.Since(start) != time.Hour+time.Minute {
			t.Errorf("err=%v calls=%d after=%v", err, calls, time.Since(start))
		}
	})
}
```
