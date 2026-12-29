---
shell: tests/scrut/fixture
---

# The rust package of the loqui gens registry

The loqui repository is a gens registry: `gens.ncl` names its packages, and
`gens/rust/main.ncl` writes the Rust blueprint into a project: Cargo's lint table and
package defaults, `rustfmt.toml`, `clippy.toml`, `deny.toml`, the hk module, mise pins, and the
release and CI setup. A project consumes it as
`registries.loqui.git = "https://github.com/srnnkls/loqui"`; here `--registry` stands this
checkout in for it.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

## A single crate

The lint table lands in the crate's `[lints]`; `rustfmt.toml` and `clippy.toml` hold the
blueprint's values, and the hk module is written whole.

```scrut
$ load rust/single single && gens_sync single | outcomes
  12 .github/workflows/ci.yml created
   1 .github/workflows/release-plz.yml created
  29 Cargo.toml created
   1 LICENSE created
   1 cliff.toml created
  81 clippy.toml created
  14 deny.toml created
   1 hk.pkl created
  19 mise.toml created
   5 release-plz.toml created
   3 rust-toolchain.toml created
   4 rustfmt.toml created
```

```scrut
$ cat single/Cargo.toml
[package]
name = "single"
version = "0.1.0"
edition = "2024"
license = "MIT"
repository = "https://github.com/adavos/demo"
rust-version = "1.100"

[lints.clippy]
allow_attributes = "deny"
allow_attributes_without_reason = "deny"
dbg_macro = "warn"
# I/O: a crate that performs it says so with `#![expect(…, reason = "…")]`.
disallowed_methods = "deny"
disallowed_types = "deny"
expect_used = "warn"
mem_forget = "warn"
multiple_unsafe_ops_per_block = "deny"
print_stderr = "deny"
print_stdout = "deny"
todo = "deny"
undocumented_unsafe_blocks = "deny"
unimplemented = "deny"
unwrap_used = "warn"

[lints.clippy.pedantic]
level = "deny"
priority = -1

[lints.rust]
elided_lifetimes_in_paths = "warn"
missing_docs = "warn"
trivial_numeric_casts = "warn"
unnameable_types = "warn"
unreachable_pub = "warn"
unsafe_op_in_unsafe_fn = "deny"
unused_qualifications = "warn"

[profile.dist]
inherits = "release"
lto = "thin"
```

```scrut
$ diff <(sort single/rustfmt.toml) <(sort "$registry/gens/rust/rustfmt.toml") && diff <(yq -p toml -o json single/clippy.toml) <(yq -p toml -o json "$registry/gens/rust/clippy.toml") && echo same
same
```

A second sync writes nothing, and `--check` agrees.

```scrut
$ gens_sync single && gens_sync single --check && echo clean
clean
```

A project adds its own I/O types to the package's list, which binds every crate that does not opt
out.

```scrut
$ load rust/pure pure && gens_sync pure >/dev/null && yq -p toml '.disallowed-types | (.[0], .[-1])' pure/clippy.toml && yq -p toml '.lints.clippy.disallowed_types' pure/Cargo.toml
std::fs::DirBuilder
gix::Repository
deny
```

`explain` names the package path each value is defined at.

```scrut
$ gens_trace single 'Cargo.toml#lints.clippy.pedantic.level' && gens_trace single 'clippy.toml#allow-unwrap-in-tests'
Cargo.toml#lints.clippy.pedantic.level = "deny"
  as gens wrote it
  default  "deny", loqui gens/rust/lints.toml:11
  path     cargo.lints.clippy.pedantic.level, kept in sync
clippy.toml#allow-unwrap-in-tests = true
  as gens wrote it
  default  true, loqui gens/rust/clippy.toml:5
  path     clippy.allow-unwrap-in-tests, kept in sync
```

```scrut
$ gens_trace single 'hk.pkl'
hk.pkl, written whole
  as gens wrote it
  default  loqui gens/git/hk/part.ncl:86
  path     hk.outputs."hk.pkl", kept in sync
```

A hand edit to a managed value stops the next sync.

```scrut
$ cp single/Cargo.toml synced.toml && yq -p toml -o toml -i '.lints.clippy.todo = "warn"' single/Cargo.toml && gens_sync single
Cargo.toml#lints.clippy.todo: conflict, edited to "warn" since gens wrote it; gens would write "deny", loqui default; --keep keeps it, --replace replaces it
[1]
```

```scrut
$ mv synced.toml single/Cargo.toml && gens_sync single --check && echo clean
clean
```

## The project customizes the package

A plain field replaces a blueprint value or adds one.

```scrut
$ load rust/single-own-lints single && gens_sync single
Cargo.toml#lints.clippy.float_arithmetic: created "deny", set in gens.ncl:13
Cargo.toml#lints.clippy.todo: "deny" → "warn", set in gens.ncl:12
rustfmt.toml#max_width: 100 → 120, set in gens.ncl:15
```

```scrut
$ gens_trace single 'Cargo.toml#lints.clippy.todo'
Cargo.toml#lints.clippy.todo = "warn"
  as gens wrote it
  set in   gens.ncl:12
  default  "deny", loqui gens/rust/lints.toml:14
  path     cargo.lints.clippy.todo, kept in sync
```

## Release, CI and supply chain

The changelog format and the release workflow are written whole and stay managed.

```scrut
$ cmp single/cliff.toml "$registry/gens/rust/cliff.toml" && cmp single/.github/workflows/release-plz.yml "$registry/gens/rust/release-plz.yml" && echo same
same
```

`release-plz.toml` is seeded: once written, it is the crate's. The CI workflow comes from common's
`ci` package, which runs rust's cache step before the gate; a job the crate adds stays its own.

```scrut
$ cat single/release-plz.toml
[workspace]
changelog_config = "cliff.toml"
git_only = true
git_release_enable = false
git_tag_name = "v{{ version }}"
release_always = false
```

`rust-toolchain.toml` pins rustup to mise's `rust` pin, so a release runner without mise builds
with the same compiler, and `rust-version` follows its minor version. One value in `gens.ncl`
moves all three.

```scrut
$ yq -p toml -o json -I0 '.tools.rust' single/mise.toml && yq -p toml -o json -I0 '.toolchain' single/rust-toolchain.toml && load rust/pinned pinned && gens_sync pinned >/dev/null && yq -p toml '.tools.rust.version' pinned/mise.toml && yq -p toml '.toolchain.channel' pinned/rust-toolchain.toml && yq -p toml '.package.rust-version' pinned/Cargo.toml
{"components":["clippy","rustfmt"],"version":"1.100.1"}
{"channel":"1.100.1","components":["clippy","rustfmt"]}
1.99.1
1.99.1
1.99
```

An edit to the channel is drift; the project's own components stay beside the package's.

```scrut
$ yq -p toml -o toml -i '.toolchain.components += "rust-src"' pinned/rust-toolchain.toml && gens_sync pinned --check && yq -p toml -o toml -i '.toolchain.channel = "1.98.0"' pinned/rust-toolchain.toml && gens_sync pinned --check
rust-toolchain.toml#toolchain.channel: conflict, edited to "1.98.0" since gens wrote it; gens would write "1.99.1", set in gens.ncl:11; change gens.ncl:11 to keep it, --replace replaces it
[1]
```

```scrut
$ yq -p toml -o toml -i '.workspace.pr_labels = ["release"]' single/release-plz.toml && yq -i '.jobs.parity = {"runs-on": "ubuntu-latest", "steps": [{"run": "mise run parity"}]}' single/.github/workflows/ci.yml && gens_sync single --check && echo clean
clean
```

A crate building a binary also gets cargo-dist's `dist-workspace.toml`, seeded but for the
cargo-dist version, which follows the package's pin. A library, like `single`, gets none.

```scrut
$ load rust/binary binary && gens_sync binary | grep -c '^dist-workspace.toml' && test ! -e single/dist-workspace.toml && echo library
17
library
```

```scrut
$ gens_trace binary 'dist-workspace.toml#dist.cargo-dist-version' && yq -p toml -o toml -i '.dist.installers = ["shell", "homebrew"]' binary/dist-workspace.toml && gens_sync binary --check && echo clean
dist-workspace.toml#dist.cargo-dist-version = "0.34.0"
  as gens wrote it
  default  "0.34.0", loqui gens/rust/mise.toml:3
  path     cargo-dist.dist.cargo-dist-version, kept in sync
clean
```

```scrut
$ load rust/binary-newer-dist binary && gens_sync binary && yq -p toml -o json -I0 '.dist | [.cargo-dist-version, .installers]' binary/dist-workspace.toml
dist-workspace.toml#dist.cargo-dist-version: "0.34.0" → "0.35.0", set in gens.ncl:11
mise.toml#tools.cargo-dist: "0.34.0" → "0.35.0", set in gens.ncl:11
["0.35.0",["shell","homebrew"]]
```

A crate's own `rust-version` conflicts with the derived one; a library promising an older
compiler sets it in `gens.ncl`.

```scrut
$ load rust/versioned versioned && gens_sync versioned | grep rust-version
Cargo.toml#package.rust-version: conflict, "1.96" set outside gens; gens would write "1.100", loqui default; --keep keeps it, --replace replaces it
```

```scrut
$ load rust/versioned-declared versioned && gens_sync versioned >/dev/null && gens_sync versioned --check && yq -p toml '.package.rust-version' versioned/Cargo.toml
1.96
```

The manifest's license and `LICENSE` come from the same terms.

```scrut
$ yq -p toml '.package.license' single/Cargo.toml && head -n 3 single/LICENSE
MIT
MIT License

Copyright (c) 2026 Ada Vos
```

A crate naming another license conflicts until `gens.ncl` declares it.

```scrut
$ load rust/licensed licensed && gens_sync licensed | grep 'package.license'
Cargo.toml#package.license: conflict, "Apache-2.0" set outside gens; gens would write "MIT", loqui default; --keep keeps it, --replace replaces it
```

A proprietary crate grants no license: its `LICENSE` reserves every right, and Cargo carries
`LicenseRef-Proprietary` with `publish = false`, so cargo-deny's `[licenses.private]` skips the
crate's own license. cargo-dist builds a crate Cargo keeps unpublished only with `dist = true`.

```scrut
$ load rust/closed closed && gens_sync closed >/dev/null && yq -p toml -o json -I0 '.package | [.license, .publish]' closed/Cargo.toml && yq -p toml '.dist.dist' closed/dist-workspace.toml && cat closed/LICENSE && gens_sync closed --check && echo clean
["LicenseRef-Proprietary",false]
true
Copyright (c) 2026 Okafor Instruments GmbH. All rights reserved.

This software is proprietary. No license is granted to use, copy, modify, merge,
publish, distribute, sublicense or sell it, in whole or in part, except under a
written agreement with Okafor Instruments GmbH.
clean
```

A proprietary crate published to a private registry names it in `gens.ncl`, and cargo-dist then
builds it without `dist = true`.

```scrut
$ load rust/closed-published closed && gens_sync closed >/dev/null && yq -p toml -o json -I0 '.package.publish' closed/Cargo.toml && yq -p toml '.dist | has("dist")' closed/dist-workspace.toml
["okafor"]
false
```

A project extends the cargo-deny policy in `gens.ncl`.

```scrut
$ load rust/denied denied && gens_sync denied | grep allow-git && yq -p toml -o json -I0 '.sources.allow-git' denied/deny.toml
deny.toml#sources.allow-git[="https://github.com/srnnkls/markdown-it-rs"]: created "https://github.com/srnnkls/markdown-it-rs", set in gens.ncl:11
["https://github.com/srnnkls/markdown-it-rs"]
```

A list it extends reads the package's own at the same path.

```scrut
$ load rust/denied-more-licenses denied && gens_sync denied | grep 'licenses.allow' && yq -p toml -o json -I0 '.licenses.allow' denied/deny.toml
deny.toml#licenses.allow[="BSL-1.0"]: created "BSL-1.0", set in gens.ncl:11
["Apache-2.0","Apache-2.0 WITH LLVM-exception","MIT","Unicode-3.0","BSL-1.0"]
```

## A crate with configuration of its own

Values the crate already holds where the blueprint writes are conflicts, and the sync writes
none of its files.

```scrut
$ load rust/owned owned && (set -o pipefail; gens_sync owned | grep -v created)
Cargo.toml#lints.clippy.todo: conflict, "warn" set outside gens; gens would write "deny", loqui default; --keep keeps it, --replace replaces it
rustfmt.toml#max_width: conflict, 120 set outside gens; gens would write 100, loqui default; --keep keeps it, --replace replaces it
[1]
```

```scrut
$ ls owned
Cargo.toml
gens.ncl
rustfmt.toml
src
```

`--replace` takes them over; keys the blueprint does not declare stay the crate's.

```scrut
$ gens_sync owned --replace | grep -v created
Cargo.toml#lints.clippy.todo: "warn" → "deny", loqui default
rustfmt.toml#max_width: 120 → 100, loqui default
```

```scrut
$ yq -p toml -o json -I0 '.lints.clippy | [.todo, .print_stdout]' owned/Cargo.toml && cat owned/rustfmt.toml && gens_sync owned --check && echo clean
["deny","deny"]
max_width = 100
hard_tabs = false
style_edition = "2024"
use_field_init_shorthand = true
use_try_shorthand = true
clean
```

## A crate using `.rustfmt.toml`

```scrut
$ load rust/dotted dotted && gens_sync dotted >/dev/null && ls -A dotted && yq -p toml '.max_width' dotted/.rustfmt.toml
.gens
.github
.rustfmt.toml
Cargo.toml
LICENSE
cliff.toml
clippy.toml
deny.toml
gens.ncl
hk.pkl
mise.toml
release-plz.toml
rust-toolchain.toml
src
100
```

## A workspace

The table goes into `[workspace.lints]`, and the root package and every member inherit it.

```scrut
$ load rust/ws ws && gens_sync ws | outcomes
  12 .github/workflows/ci.yml created
   1 .github/workflows/release-plz.yml created
  35 Cargo.toml created
   1 LICENSE created
   1 cliff.toml created
  81 clippy.toml created
   5 crates/alpha/Cargo.toml created
   5 crates/beta/Cargo.toml created
  14 deny.toml created
   1 hk.pkl created
  19 mise.toml created
   5 release-plz.toml created
   3 rust-toolchain.toml created
   4 rustfmt.toml created
```

```scrut
$ yq -p toml -o json -I0 '[.package.edition, .lints, (.workspace | [.members, (.lints | keys), (.package | keys)])]' ws/Cargo.toml && cat ws/crates/alpha/Cargo.toml
[{"workspace":true},{"workspace":true},[["crates/*"],["clippy","rust"],["edition","license","repository","rust-version"]]]
[package]
name = "alpha"
version = "0.1.0"

[package.edition]
workspace = true

[package.license]
workspace = true

[package.repository]
workspace = true

[package.rust-version]
workspace = true

[lints]
workspace = true
```

```scrut
$ gens_sync ws --check && echo clean
clean
```

With `layouts."Cargo.toml".lints = 'package`, every member holds the table itself.

```scrut
$ load rust/ws-package-lints ws && gens_sync ws | outcomes
  23 Cargo.toml created
  24 Cargo.toml removed
  23 crates/alpha/Cargo.toml created
   1 crates/alpha/Cargo.toml removed
  23 crates/beta/Cargo.toml created
   1 crates/beta/Cargo.toml removed
```

```scrut
$ for manifest in ws/Cargo.toml ws/crates/beta/Cargo.toml; do yq -p toml -o json -I0 '[(.lints | keys), (.workspace // {} | has("lints"))]' "$manifest"; done
[["clippy","rust"],false]
[["clippy","rust"],false]
```

## A workspace shipping a binary

Every package tags `v{{ version }}`, so the seed releases only the binaries; a library member
releasing beside them would take the tag first.

```scrut
$ load rust/shipped shipped && gens_sync shipped >/dev/null && cat shipped/release-plz.toml
package = [{ name = "engine", release = false }]

[workspace]
changelog_config = "cliff.toml"
git_only = true
git_release_enable = false
git_tag_name = "v{{ version }}"
release_always = false
```

## A workspace declaring its crates

`cargo.crates` names, per crate, the members it may use. Each member's manifest gets the whole
entry, inherited from `[workspace.dependencies]`, and `deny.toml` the inverse: each crate's
dependents as its `wrappers`.

```scrut
$ load rust/kiln kiln && gens_sync kiln | grep -oE '^[^ ]+#(dev-)?dependencies[^:]*: [a-z]+'
Cargo.toml#dependencies.kiln-fire: created
Cargo.toml#dev-dependencies.kiln-glaze: created
crates/fire/Cargo.toml#dependencies.kiln-glaze: created
```

```scrut
$ yq -p toml -o json -I0 '[.dependencies, .lints]' kiln/crates/fire/Cargo.toml && gens_sync kiln --check && echo clean
[{"kiln-glaze":{"features":["oxide"],"workspace":true}},{"workspace":true}]
clean
```

cargo-deny counts dev-dependencies as wrappers too. A crate nobody uses, as the binary, wraps
itself, since a crate without wrappers is banned outright. The project's own bans sit beside the
generated ones.

```scrut
$ yq -p toml -o json -I0 '.bans.deny[] | [.crate, .wrappers]' kiln/deny.toml
["kiln",["kiln"]]
["kiln-fire",["kiln"]]
["kiln-glaze",["kiln","kiln-fire"]]
["redb",["kiln-glaze"]]
```

A dependency dropped from `gens.ncl` leaves the manifest and the dependent's wrappers.

```scrut
$ load rust/kiln-fewer-dependencies kiln && gens_sync kiln | grep -oE '^[^ ]+#(dev-)?dependencies[^:]*: [a-z]+' && yq -p toml -o json -I0 '.bans.deny[] | select(.crate == "kiln-glaze") | .wrappers' kiln/deny.toml
Cargo.toml#dev-dependencies.kiln-glaze: removed
["kiln-fire"]
```

Once `cargo.crates` is set, every member needs an entry, and every crate it names must be a
member.

```scrut
$ load rust/kiln-missing-entry kiln && gens_sync kiln 2>&1 | grep -m1 -o 'cargo.crates: .*'
cargo.crates: no entry for the member kiln-glaze; one using no other member takes `{}`
```

```scrut
$ load rust/kiln-unknown-crate kiln && gens_sync kiln 2>&1 | grep -m1 -o 'cargo.crates: .*'
cargo.crates: no workspace member is named kiln-ash
```

## A workspace marking its cores

`core = true` marks a pure member. A workspace without one gets no file, target or step for it.

```scrut
$ load rust/oven oven && gens_sync oven | grep -E 'wasm32v1|lints/core'; hooks oven | jq -c '.check.steps | keys | map(select(startswith("rust-")))'
["rust-clippy","rust-deny","rust-dist","rust-fmt","rust-test"]
```

With cores, `rust-core` lints each without its tests, `rust-core-build` builds each for a target
without `std`, and `rust-shell` lints each binary that uses one.

```scrut
$ load rust/oven-cores oven && gens_sync oven >/dev/null && hooks oven | jq -r '."pre-commit".steps."rust-core".check, .check.steps."rust-core-build".check, ."pre-commit".steps."rust-shell".check' | sed 's/ -D clippy::/\n  /g'
CLIPPY_CONF_DIR=lints/core cargo clippy -p oven-dial -p oven-heat --lib --no-deps -- -D warnings
  arithmetic_side_effects
  as_conversions
  expect_used
  indexing_slicing
  match_wildcard_for_single_variants
  panic
  string_slice
  unreachable
  unwrap_used
  wildcard_enum_match_arm
cargo build -p oven-dial -p oven-heat --target wasm32v1-none
cargo clippy -p oven --no-deps -- -D warnings
  let_underscore_must_use
  match_wildcard_for_single_variants
  rest_pattern_accessible_field
  unneeded_field_pattern
  wildcard_enum_match_arm
```

```scrut
$ yq -p toml -o json -I0 '.tools.rust.targets' oven/mise.toml && yq -p toml -o json -I0 '.toolchain.targets' oven/rust-toolchain.toml
["wasm32v1-none"]
["wasm32v1-none"]
```

`lints/core/clippy.toml` holds the project's Clippy policy and what only a core does without.

```scrut
$ core_only() { yq -p toml -o json oven/lints/core/clippy.toml | jq -r --slurpfile all <(yq -p toml -o json oven/clippy.toml) '(."disallowed-types" - $all[0]."disallowed-types")[], (."disallowed-methods" - $all[0]."disallowed-methods")[], (."disallowed-macros"[] | "\(.path)! \(."allow-invalid")")'; } && core_only
core::cell::Cell
core::cell::LazyCell
core::cell::OnceCell
core::cell::RefCell
core::cell::UnsafeCell
core::sync::atomic::AtomicBool
core::sync::atomic::AtomicI16
core::sync::atomic::AtomicI32
core::sync::atomic::AtomicI64
core::sync::atomic::AtomicI8
core::sync::atomic::AtomicIsize
core::sync::atomic::AtomicPtr
core::sync::atomic::AtomicU16
core::sync::atomic::AtomicU32
core::sync::atomic::AtomicU64
core::sync::atomic::AtomicU8
core::sync::atomic::AtomicUsize
alloc::string::String::with_capacity
alloc::vec::Vec::reserve
alloc::vec::Vec::with_capacity
core::iter::Iterator::product
core::iter::Iterator::sum
core::time::Duration::from_secs_f32
core::time::Duration::from_secs_f64
slice::split_at
slice::split_at_mut
str::split_at
log::debug! true
log::error! true
log::info! true
log::log! true
log::trace! true
log::warn! true
tracing::debug! true
tracing::error! true
tracing::event! true
tracing::info! true
tracing::span! true
tracing::trace! true
tracing::warn! true
```

```scrut
$ jq -cn --slurpfile core <(yq -p toml -o json oven/lints/core/clippy.toml) --slurpfile all <(yq -p toml -o json oven/clippy.toml) '($all[0]."disallowed-types" - $core[0]."disallowed-types") + ($all[0]."disallowed-methods" - $core[0]."disallowed-methods")'
[]
```

An entry the project adds to `clippy` reaches the cores too. A lint at `allow` leaves its step, and
an entry taken out of `clippy-core` leaves the file.

```scrut
$ load rust/oven-cores-own-lints oven && gens_sync oven | grep '^lints/core' | sed 's/, .*//'
lints/core/clippy.toml#disallowed-macros[path="std::println"]: created { path = "std::println" }
lints/core/clippy.toml#disallowed-methods[="str::split_at"]: removed "str::split_at"
lints/core/clippy.toml#disallowed-types[="gix::Repository"]: created "gix::Repository"
```

```scrut
$ hooks oven | grep -cE 'as_conversions|rest_pattern_accessible_field'
0
[1]
```

A project's list may hold tables, frozen or keyed, with a core and without.

```scrut
$ load rust/oven-lint-tables oven && gens_sync oven >/dev/null && yq -p toml -o json oven/lints/core/clippy.toml | jq -c '."disallowed-types"[0:3], (."disallowed-macros"[] | select(.reason))' && load rust/oven-lint-tables-no-core oven && gens_sync oven >/dev/null && test ! -e oven/lints && echo gone
[{"path":"gix::Repository","reason":"opens the disk"},"core::cell::Cell","core::cell::LazyCell"]
{"path":"std::println","reason":"prints"}
gone
```

A binary that uses no core gets no `rust-shell`.

```scrut
$ load rust/oven-unused-core oven && gens_sync oven >/dev/null && hooks oven | jq -c '."pre-commit".steps | keys | map(select(test("core|shell")))'
["rust-core"]
```

A core depends on cores only, beyond its tests, and builds no binary.

```scrut
$ load rust/oven-core-on-other oven && gens_sync oven 2>&1 | grep -m1 -o 'cargo.crates: .*'
cargo.crates: the core oven-heat depends on oven-dial, which is no core
```

```scrut
$ load rust/oven-core-binary oven && gens_sync oven 2>&1 | grep -m1 -o 'cargo.crates: .*'
cargo.crates: the core oven builds a binary
```

## A workspace member with lints of its own

Cargo refuses `lints.workspace = true` beside a member's own lints, so the sync refuses too,
`--replace` included.

```scrut
$ load rust/own own && (set -o pipefail; gens_sync own | grep gamma)
crates/gamma/Cargo.toml#lints.workspace: conflict, the member sets lints of its own, which Cargo refuses beside inherited ones; move them to gens.ncl or use #[expect]
crates/gamma/Cargo.toml#package.edition: created { workspace = true }, loqui default
crates/gamma/Cargo.toml#package.license: created { workspace = true }, loqui default
crates/gamma/Cargo.toml#package.repository: created { workspace = true }, loqui default
crates/gamma/Cargo.toml#package.rust-version: created { workspace = true }, loqui default
[1]
```

```scrut
$ (set -o pipefail; gens_sync own --replace | grep gamma)
crates/gamma/Cargo.toml#lints.workspace: conflict, the member sets lints of its own, which Cargo refuses beside inherited ones; move them to gens.ncl or use #[expect]
crates/gamma/Cargo.toml#package.edition: created { workspace = true }, loqui default
crates/gamma/Cargo.toml#package.license: created { workspace = true }, loqui default
crates/gamma/Cargo.toml#package.repository: created { workspace = true }, loqui default
crates/gamma/Cargo.toml#package.rust-version: created { workspace = true }, loqui default
[1]
```

Once its lints move to `gens.ncl`, the member inherits the table.

```scrut
$ load rust/own-moved-lints own && gens_sync own | grep gamma && cat own/crates/gamma/Cargo.toml && gens_sync own --check && echo clean
crates/gamma/Cargo.toml#lints.workspace: created true, loqui default
crates/gamma/Cargo.toml#package.edition: created { workspace = true }, loqui default
crates/gamma/Cargo.toml#package.license: created { workspace = true }, loqui default
crates/gamma/Cargo.toml#package.repository: created { workspace = true }, loqui default
crates/gamma/Cargo.toml#package.rust-version: created { workspace = true }, loqui default
[package]
name = "gamma"
version = "0.1.0"

[package.edition]
workspace = true

[package.license]
workspace = true

[package.repository]
workspace = true

[package.rust-version]
workspace = true

[lints]
workspace = true
clean
```

## The registry fetched from git

A project names the loqui repository; gens pins the commit in `gens.lock`.

```scrut
$ loqui_repo && load rust/single fetched && run gens -C "$PWD/fetched" sync | outcomes
  12 .github/workflows/ci.yml created
   1 .github/workflows/release-plz.yml created
  29 Cargo.toml created
   1 LICENSE created
   1 cliff.toml created
  81 clippy.toml created
  14 deny.toml created
   1 hk.pkl created
  19 mise.toml created
   5 release-plz.toml created
   3 rust-toolchain.toml created
   4 rustfmt.toml created
```

```scrut
$ nickel export --format json <fetched/gens.lock | jq -c --arg head "$(git -C "$loqui_git" rev-parse HEAD)" '.registries.loqui | [.git, .commit == $head]'
["https://github.com/srnnkls/loqui",true]
```

```scrut
$ run gens -C "$PWD/fetched" sync --check && run gens -C "$PWD/fetched" trace 'rustfmt.toml#max_width' | commits
rustfmt.toml#max_width = 100
  as gens wrote it
  default  100, loqui <head> gens/rust/rustfmt.toml:2
  path     rustfmt.max_width, kept in sync
```

## gens init

`gens init` writes `gens.ncl` and syncs. The license, MIT or Apache-2.0 unless `--set` names another, its
holder and year, from git and the date, are written into `gens.ncl` at init.

```scrut
$ load rust/started started && git -C started init -q && git -C started config user.name "Kim Oyelaran" && git -C started remote add origin git@github.com:kimo/started.git && SOURCE_DATE_EPOCH=1767225600 run gens -C "$PWD/started" init --path "$registry" common rust | grep -E '^(license|cargo\.package)|LICENSE'
cargo.package.repository = "https://github.com/kimo/started": set in gens.ncl from gens.host.git.repository
license.terms = 'MitOrApache2 { holder = "Kim Oyelaran", year = "2026" }: set in gens.ncl from 'MitOrApache2 { holder = gens.host.git.user, year = gens.host.date.year }
LICENSE-APACHE: created, loqui default
LICENSE-MIT: created, loqui default
```

```scrut
$ sed -n '/cargo = {/,$p' started/gens.ncl && sed -n 3p started/LICENSE-MIT && yq -p toml '.package.license' started/Cargo.toml && gens_sync started --check && echo clean
  cargo = {
    package = {
      repository = "https://github.com/kimo/started",
    },
  },
  license = {
    terms = 'MitOrApache2 {
      holder = "Kim Oyelaran",
      year = "2026",
    },
  },
}
Copyright (c) 2026 Kim Oyelaran
MIT OR Apache-2.0
clean
```

Without a git remote, `gens init` leaves the repository out with a warning naming the fixes, and
writes the rest; a sync keeps it out of `Cargo.toml`.

```scrut
$ load rust/started remoteless && git -C remoteless init -q && git -C remoteless config user.name "Ines Varga" && SOURCE_DATE_EPOCH=1767225600 run gens -C "$PWD/remoteless" init --path "$registry" common rust 2>&1 | grep -E '^(warning|cargo\.package)'; yq -p toml '.package | has("repository")' remoteless/Cargo.toml && gens_sync remoteless --check && echo clean
warning: cargo.package.repository: gens init leaves it out: git has no remote.origin.url; add it with `git remote add origin <url>`; set it in gens.ncl, or with `gens init --set cargo.package.repository=…`
false
clean
```

A sync never reads git or the date: a project leaving the license out fails, naming it.

```scrut
$ load rust/unnamed unnamed && gens_sync unnamed
error: gens.ncl leaves values to set:
  license.terms: The license and its notice; `gens init` fills it with 'MitOrApache2 { holder = gens.host.git.user, year = gens.host.date.year }
[1]
```
