---
paths: "**/*.rs, **/Cargo.toml"
---

# Rust Versions and Edition 2024

Use what `rust-version` in `Cargo.toml` allows, and do not change it unasked. Replace a crate by `std` only when asked, after a comparison of errors, blocking and platforms. Clippy reports a library item that is too new, not a macro such as `cfg_select!`, a let chain or an `if let` guard, so where `rust-version` is older than the pinned toolchain, CI runs `cargo +<rust-version> check --workspace`.

## New in the standard library

| Need | Use | Since |
|---|---|---|
| Lazy static | `LazyLock`, not `lazy_static` or `once_cell`. A panic in the closure poisons it for good; where the start can fail, compute the value in `main` and pass it | 1.80 |
| Lock a file | `File::try_lock`, match `TryLockError::WouldBlock`; `File::lock` waits | 1.89 |
| Take the last item if | `Vec::pop_if`, the predicate gets `&mut T` | 1.86 |
| Take matching items out | `Vec::extract_if(.., f)`, `HashMap::extract_if(f)`, `BTreeMap::extract_if(.., f)`; run it to the end, what is not visited stays | 1.87, 1.88, 1.91 |
| Windows of a fixed size | `array_windows::<N>()`, yields `&[T; N]` | 1.94 |
| One layer of `Result` | `Result::flatten` | 1.89 |
| Clean up on every exit | `std::mem::DropGuard::new(value, f)`, `DropGuard::dismiss(guard)` | 1.100 |
| An error that cannot happen | `let Ok(value) = result;` for `Result<T, Infallible>`, and for `Result<T, !>` | 1.82, 1.100 |
| Integer to text without a `String` | `n.format_into(&mut core::fmt::NumBuffer::new())` | 1.98 |
| Assert a variant | `use core::assert_matches;` | 1.96 |
| Choose by configuration | `cfg_select! { unix => { … } _ => { … } }` | 1.95 |
| A condition in a pattern | `if let … && let …` in edition 2024; `Some(x) if let Ok(y) = x.parse()` in a match. A `while let` chain ends at the first condition that fails, it skips nothing | 1.88, 1.95 |
| A supertrait object | `&dyn Dog` coerces to `&dyn Animal` | 1.86 |

Not stable: `OnceLock::get_or_try_init`, bounds such as `S: Service<fetch(..): Send>`, `dyn` with `async fn`, generators, edition 2027.

## Edition 2024

- A returned `impl Trait` borrows from every lifetime in scope. Narrow it with `+ use<'map, K, V>`: lifetimes first, then every type and const parameter; name an `impl Trait` argument first.
- Temporaries of an `if let` drop before the `else`. Those of a block's last expression drop before its locals.
- `std::env::set_var` is `unsafe`: set the child's environment with `Command::env`.
- `gen` is a keyword: `r#gen`.
- `Future` is in the prelude: an own method `poll` can now resolve to it.
- Write no `mut`, `ref` or `&` inside a pattern that looks through a reference.

## Migrate an edition

1. On a clean tree and still under the old edition, run `cargo fix --edition --workspace --all-targets`, once for each feature set and target.
2. Review the result. It turns `if let … else` into `match`, which keeps a lock through the `else`, and wraps `set_var` in `unsafe`. It changes nothing for `tail_expr_drop_order`, whose warnings you read one by one, and skips procedural macros and generated code.
3. Set `edition = "2024"` in `[workspace.package]` and in every member with its own, and `resolver = "3"` in the workspace.
4. Run the gate and the doctests.
