---
paths: "**/*.rs, **/Cargo.toml"
---

# Async Rust

Keep `await` in the shell. A retry, a deadline the domain acts on and an actor's state are [a core that waits](domain.md); the loop around it awaits.

## What a dropped future leaves behind

- Put one `tokio::time::timeout` around a whole attempt, not one on each step of it. It drops the future: what was sent stays sent, spawned tasks go on, a child process too without `kill_on_drop(true)`, and a future that never yields is not stopped.
- Run writes of a server's handler that belong together in a task of a `tokio_util::task::TaskTracker` and await its handle: a client that goes away drops the handler. Shutdown waits for the tracker.
- In `select!`, await only calls that lose nothing when dropped: `recv`, not `read_exact` or `write_all`. A dropped `send(value)` loses the value; call `reserve()` first. In a loop, take the whole answer of a channel, `job = jobs.recv()`, and end at the last `None`: the arm `Some(job) = …` switches itself off. For a `JoinSet`, `Some(done) = tasks.join_next()` is right, since an empty set is not the end.
- To keep a future across rounds, spawn it, select on `&mut handle`, and leave the loop or disable the arm once it has answered. With a pinned `&mut future`, await nothing in another arm: the future stands still meanwhile and may hold the lock which that arm wants.
- Check again after an `.await` what you read before it, under the lock, before you write. Leave no shared value half changed at an `.await`, under `tokio::sync::Mutex` neither: store the new one in one statement.
- Let no guard live across an `.await`. Copy the value out in a block of its own; `tokio::sync::Mutex` is for the case where the guard must stay.

## Tasks

- Bound the number of running tasks, and keep every handle: `tokio::spawn(…);` hides the panic and the error.
- Start several tasks in a `JoinSet` and refill it as they end. `join_next` yields in the order they finish, so carry the index where order matters.
- End tasks that write or flush by a message or a closed channel, then join them. Only tasks without effects are aborted; `shutdown().await` waits for that, dropping the set does not. Flush and stop several with `join!` and look at each result: `try_join!` drops the others at the first error.
- Run blocking calls and long computation in `spawn_blocking(…).await??`. `abort` does not stop them, and the pool grows to 512 threads: take a permit of a `Semaphore` first for work that fills a CPU. A loop that blocks as long as the program runs gets `std::thread::spawn`.

```rust
let mut tasks = JoinSet::new();
let mut results = Vec::new();
for (index, url) in urls.into_iter().enumerate() {
    if tasks.len() == LIMIT && let Some(done) = tasks.join_next().await {
        results.push(done??);
    }
    let client = client.clone();
    tasks.spawn(async move { client.fetch(url).await.map(|body| (index, body)) });
}
while let Some(done) = tasks.join_next().await {
    results.push(done??);
}
```

## Channels

- Use a bounded `mpsc` for work, `oneshot` for one answer, `watch` for the latest value. A slow reader of `broadcast` loses messages and gets `Lagged`: go on, only `Closed` ends the loop. Set a `watch` with `send_modify`; `send` keeps no value while nobody listens.
- Return a failed receive, and a failed send of work; a default in its place hides a dead task. `SendError(value)` gives the value back.
- Say what happens when nobody waits for a reply: `if reply.send(answer).is_err() { … }`, not `let _ =` or `.ok()`.

## Traits

Write the bound into a trait whose callers spawn. `Send + Sync` on the trait does not give it, and a caller cannot add it.

```rust
pub trait Fetch: Send + Sync {
    fn fetch(&self, url: Url) -> impl Future<Output = Result<Body, FetchError>> + Send;
}

impl Fetch for Client {
    async fn fetch(&self, url: Url) -> Result<Body, FetchError> { … }
}
```

- Such a trait has no `dyn`. For `dyn`, return `Pin<Box<dyn Future<Output = T> + Send + '_>>` or use `async-trait`.
- Take a callback that borrows and awaits as `AsyncFnMut() -> Result<T, E>`, called with `async || …`.

## Tests

- Test timers with `#[tokio::test(start_paused = true)]` and Tokio's feature `test-util`. Paused time runs ahead of real I/O, so a timeout around a socket fires at once, and it moves `tokio::time::Instant` only, not that of `std`.
- Assert `elapsed >= limit`, never equality. Order tasks by messages, not by sleeping.
- Test each answer that can come late or never: a closed channel, a dropped reply, a shutdown with work under way.
