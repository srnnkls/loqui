---
paths: "**/*.rs, **/Cargo.toml"
---

# Rust Quality

Use familiar names, understandable control flow, and documentation that explains observable behavior. Let rustfmt handle routine formatting; keep lint policy aligned with the project's supported toolchain and contracts.

## Naming

| Item                                | Convention                     | Examples                             |
| ----------------------------------- | ------------------------------ | ------------------------------------ |
| Types, traits, variants             | `UpperCamelCase`               | `UserId`, `Iterator`, `Some`         |
| Functions, methods, modules, macros | `snake_case`                   | `read_file`, `as_bytes`, `my_macro!` |
| Constants and statics               | `SCREAMING_SNAKE_CASE`         | `MAX_SIZE`, `CONFIG`                 |
| Type parameters                     | Short meaningful capitals      | `T`, `E`, `Reader`                   |
| Lifetimes                           | Short or descriptive lowercase | `'a`, `'de`, `'input`                |

Treat acronyms as words: `Uuid`, `HttpRequest`. Omit `get_` from simple getters such as `name()`; indexed or fallible access can appropriately use `get()` and `get_mut()`.

### Conversion Prefixes

The [API Guidelines' naming chapter](reference/api-guidelines/src/naming.md) uses these conventions:

| Prefix  | Typical meaning                                         | Examples                            |
| ------- | ------------------------------------------------------- | ----------------------------------- |
| `as_`   | Cheap borrowed view or reference conversion             | `str::as_bytes`, `Vec::as_slice`    |
| `to_`   | Conversion preserving the source, potentially expensive | `str::to_lowercase`, `Path::to_str` |
| `into_` | Consuming conversion, with variable cost                | `String::into_bytes`                |

`to_` is not restricted to borrowed-to-owned conversion: `Path::to_str` returns an optional borrowed string, and a `Copy` value may be taken by value. Names describe the conversion contract, not a universal allocation rule.

```rust
struct Bytes(Vec<u8>);

impl Bytes {
    fn as_slice(&self) -> &[u8] { &self.0 }
    fn to_vec(&self) -> Vec<u8> { self.0.clone() }
    fn into_vec(self) -> Vec<u8> { self.0 }
}
```

Collections should support appropriate `IntoIterator` implementations and familiar `iter`/`iter_mut` methods. See [traits](traits.md#collection-traits).

## Public Documentation

Explain what the API does, its important restrictions, and a representative use. Use complete examples with imports and types; hide necessary setup with rustdoc's `#` lines when it distracts from the example. Mark intentional rejection examples `compile_fail`, and use `no_run` only when executing an otherwise compilable example would require external state.

Document expected errors, public panic conditions, and caller safety obligations in their relevant sections. A safe function must not depend on a hidden `# Safety` requirement; see [unsafe](unsafe.md).

```rust
/// Returns the first byte.
///
/// # Panics
/// Panics when `bytes` is empty.
pub fn first_byte(bytes: &[u8]) -> u8 {
    *bytes.first().expect("bytes must be nonempty")
}
```

A documented panic contract can be valid. If empty input is an expected caller case, an `Option<u8>` API may serve them better. `unwrap` is reasonable in a short usage example with known valid data; show `?` when propagation is part of the lesson. See [errors](errors.md#when-unwrapexpect-is-acceptable).

`#[doc(hidden)]` hides an item from documentation, not from the type system or downstream access. Use visibility to control the public surface.

## Control Flow

Use let chains for related conditions that read naturally together. They require Rust 1.88 and edition 2024:

```rust
let input = Some("42");
if let Some(text) = input
    && let Ok(value) = text.parse::<u32>()
    && value > 0
{
    assert_eq!(value, 42);
}
```

Nested blocks remain useful when branches have separate work or different error handling. A `while let` chain stops when any condition fails; it does not skip a failed item automatically.

Rust 1.95 also supports `if let` match guards:

```rust
fn parse_positive(input: Option<&str>) -> Option<u32> {
    match input {
        Some(text) if let Ok(value) = text.parse::<u32>() && value > 0 => Some(value),
        _ => None,
    }
}
assert_eq!(parse_positive(Some("42")), Some(42));
```

Choose iterator chains for straightforward transformations and loops when control flow, mutation, or early exits are clearer:

```rust
let numbers: [i32; 4] = [-1, 0, 2, 3];
let squares: Vec<_> = numbers.into_iter()
    .filter(|value| *value > 0)
    .map(|value| value * value)
    .collect();
assert_eq!(squares, [4, 9]);

let mut total = 0;
for value in squares {
    total += value;
}
assert_eq!(total, 13);
```

Loops are valid for transformations too, and `for_each` can deliberately express effects.

## Write Rust, Not Translated C or C++

| Habit | In Rust |
| --- | --- |
| `-1`, `0`, `""` or `usize::MAX` for "none" | `Option<T>`; with a `NonZero` type it takes no extra space |
| An out-parameter and a `bool` or status code | Return `Result<T, E>` and use `?` |
| `new` then `init`, or a `Default` value filled in field by field | Compute the parts first, then build the complete value |
| A kind field beside fields only some kinds use; downcasting through `Any` | An enum whose variants carry their data |
| A trait with one implementation, or `Deref` to a "base" | A concrete type and functions |
| `for i in 0..items.len()` to reach each element | Iterate over the values, with `enumerate`, `zip` or `windows` as needed |
| `if x.is_some() { x.unwrap() }`, or a length check before indexing | `if let`, `let else`, `get` |
| Bare `usize` handles into several collections | One index newtype per collection |
| A getter and a setter per field | Public fields on plain data; otherwise a method that names the operation |
| A `close` or `free` the caller has to remember | `Drop`, or a method that takes `self` when closing can fail |
| `Rc<RefCell<T>>` on every link of an object graph | One owner that lends `&mut`, and ids for links |
| A `Manager` or singleton that holds the program's state | An owned value passed to functions |
| Integers combined with `\|` | The `bitflags` crate, or a struct of enums |
| `as` between integer types | `From` when it always fits, `TryFrom` when it may not |

A method that fills a caller's buffer, as `Read::read_to_end` does, is idiomatic where reusing the allocation matters.

## Lint Policy

Start with default compiler and Clippy diagnostics, then select additional lints with demonstrated value. Pedantic and nursery groups may need case-by-case exceptions; a blanket group is a project choice, not a language requirement. Give lint groups lower priority when individual overrides are needed, and deny `allow_attributes` and `allow_attributes_without_reason` so every exception is an `expect` with a reason:

```toml
# Root Cargo.toml
[workspace.lints.rust]
unsafe_op_in_unsafe_fn = "deny"

[workspace.lints.clippy]
all = { level = "warn", priority = -1 }
# Optional project policy:
pedantic = { level = "warn", priority = -1 }
allow_attributes = "deny"
allow_attributes_without_reason = "deny"
```

```toml
# Member Cargo.toml
[lints]
workspace = true
```

Fix the cause first. When a diagnostic must remain, put `#[expect(lint, reason = "...")]` on the smallest item that triggers it. `expect` warns once the lint stops firing, so stale exceptions surface on their own; `#[allow]` hides them, which is why the policy above denies it. A lint that fires only in some build configurations takes `#[cfg_attr(condition, expect(lint, reason = "..."))]`. The reason states why the code is right as written; for a defect in Clippy or another tool it names the tool, the lint and the upstream issue:

```rust
#[expect(dead_code, reason = "reserved internal hook during this refactor")]
fn future_hook() {}
```

A lint that is wrong for the whole project belongs in `[workspace.lints]` with a comment, not in attributes scattered across files.

Prefer enforcing warnings in CI over embedding `#![deny(warnings)]` in a reusable library. New diagnostics can otherwise turn a source-compatible compiler upgrade into a build failure in contexts where lint capping does not apply. Cargo normally caps dependency lints; avoid claiming that every dependency consumer necessarily breaks.

On Cargo 1.97+, `CARGO_BUILD_WARNINGS=deny` provides a warning policy without the cache invalidation of changing `RUSTFLAGS`. See [modernization](modernization.md#cargo-warning-policy-197).

## Error Messages

Use lowercase wording without trailing punctuation when a message is designed to be chained, for example `failed to read configuration: permission denied`. Preserve paths, operations, and source errors where useful, while keeping credentials and other sensitive data out of diagnostics. Match the application's presentation style at the outermost boundary.

## Tooling

Use [routine validation](test.md#routine-validation) for source-preserving checks and [modernization](modernization.md#routine-checks-and-deliberate-edits) for deliberate edits. Keep edition fixes within the [edition migration procedure](edition.md).

Use `cargo info crate_name` for package metadata and feature information. Check current documentation for API and version claims, and use the pinned [source examples](resources.md) to understand contextual design choices.

## Related

- [Errors](errors.md): recoverability, context, and panic contracts
- [Modules](modules.md): public surface and workspace inheritance
- [Testing](test.md): executable documentation
- [Official Style Guide](https://doc.rust-lang.org/style-guide/)
