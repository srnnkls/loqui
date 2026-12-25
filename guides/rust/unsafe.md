---
paths: "**/*.rs, **/Cargo.toml"
---

# Unsafe, Foreign Functions and Macros

Use the safe operation first: `get`, `fill`, `std::array::from_fn`, and outside a core `copy_from_slice`. Write a function, a generic or a `const fn` before a macro.

## Unsafe

- Keep unsafe code in one small module with a safe interface and private fields. A core forbids it, so there it moves to a crate of its own, marked as a core too, without the line `#![forbid(unsafe_code)]`.
- Make a safe function sound for every input that safe code can pass. Otherwise it is an `unsafe fn` whose `# Safety` section names every duty.
- Check unconditionally: a release build leaves `debug_assert!` out.
- Trust no `Ord`, `len`, `Clone` or closure of a caller: it may lie or panic, so set a length after the writes. Trust no destructor either: `mem::forget` is safe.
- Name in `// SAFETY:` the fact relied on: allocation, initialization, lifetime, aliasing or synchronization.
- Give `from_raw_parts` a non-null, aligned pointer even for a length of zero, `NonNull::dangling()`. The range is one allocation, initialized, at most `isize::MAX` bytes, and nothing else writes it meanwhile, nor reads it for `from_raw_parts_mut`; a check of the address range proves none of this.
- Borrow a view as a slice. Tie a stored raw pointer to its source with `PhantomData<&'a [T]>`. Return no lifetime that no input carries.
- Write `unsafe impl Send` or `Sync` only with the fact that makes it true, never to silence an error.
- Call `assume_init` only where every path has written the value. `MaybeUninit` drops nothing: clean up with `std::mem::DropGuard`. Write a field of uninitialized memory in two blocks, `let field = unsafe { &raw mut (*pointer).field };` and `unsafe { field.write(value) };`, not through a reference or with `=`.
- Zeroed memory is no valid reference, `NonZero`, function pointer or enum without a variant 0; arbitrary bytes are no valid `bool`, `char` or enum.
- Use `get_unchecked` only after a measurement of the real workload.
- Test empty buffers, zero-sized types and the limits of the arithmetic, all with valid input, under `cargo +nightly miri test`. Miri checks only what ran.

## Foreign functions

- Write `unsafe extern "C" { … }`, with `safe fn` for a function without preconditions.
- Write `#[unsafe(no_mangle)]`, and the same for `export_name`, `link_section` and `naked`. Say in `// SAFETY:` who keeps an exported name unique in the program.
- Generate the declarations with `bindgen`, and the header of your own functions with `cbindgen`. Compare a signature written by hand with the foreign header; the compiler cannot. A newtype that crosses, or that a pointer cast reaches, is `repr(transparent)`, a struct `repr(C)`.
- Take a C enum as its integer and convert it, and a function pointer that may be null as `Option<extern "C" fn(…)>`.
- Free memory on the side that allocated it: export a function that takes the pointer back, and give `from_raw` only what this program's `into_raw` returned.
- Catch a panic inside an `extern "C"` function with `catch_unwind` and return an error code: one that leaves it ends the process.
- Detect a CPU feature before the call of a `#[target_feature]` function.
- Take `&raw mut X` of a `static mut`.

## Macros

- Bind each input expression once and use the name; repeating the token runs it twice.
- Parenthesize a `$($t:tt)*` and an interpolated `syn::Expr` before an operator. A `$x:expr` keeps its own grouping.
- Reach the own crate by `$crate::`, everything else by a full path. For callers without `std`, re-export under `$crate::__private`; that module is part of the public contract.
- Pass on `$(#[$attribute:meta])*` and `$visibility:vis`, for the item and its fields.
- Put an arm that starts with `const` or `_` before the `$x:expr` arm, which takes both in edition 2024.
- Carry the generics, bounds and lifetimes of the input through a derive.
- Return `syn::Error::new_spanned(…).to_compile_error()` from a procedural macro. Turn the defaults of `syn` off and name its features.
- Test an exported macro from a second crate, with the dependency renamed. Assert what the expansion does, not its text.
