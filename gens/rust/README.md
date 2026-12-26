# The rust package

The `rust` package, `gens/rust/main.ncl`, writes into the project:

| File | What | Owner after the first write |
|---|---|---|
| `Cargo.toml` | the lint table, `package.edition`, `package.license` from the [license package](../../gens/common/README.md#license), `package.repository`, `package.publish = false` under a license granting none, `workspace.resolver`, `[profile.dist]` | gens; `package.rust-version` is the minor version of the `rust` pin unless `gens.ncl` sets an older one |
| `rustfmt.toml`, `clippy.toml`, `deny.toml` | format, clippy and cargo-deny policy | gens |
| `lints/core/clippy.toml`, when `cargo.crates` marks a [core](#cores) | the clippy policy for the cores | gens |
| `mise.toml` | `[tools]` pins for rust with its clippy and rustfmt components and, with a core, the `wasm32v1-none` target, cargo-deny, cargo-dist, release-plz | gens, per value; the project's own entries stay beside them |
| `hk.pkl` | the Rust gate steps, `rust-*` in `hk.hooks` | gens, through hk |
| `cliff.toml`, `.github/workflows/release-plz.yml` | changelog format and release workflow | gens |
| `release-plz.toml` | release settings | seeded, then the project's |
| `.github/workflows/ci.yml` | `Swatinem/rust-cache` in the gate job, as `github-actions.setup.rust-cache` | gens, through the `ci` package |
| `rust-toolchain.toml` | `channel`, `components` and, with a core, `targets` from mise's `rust` pin, so rustup builds the release on a runner without mise | gens, per value; the project's own components and `targets` stay beside them |
| `dist-workspace.toml`, when a package builds a binary | cargo-dist settings | seeded, then the project's; gens keeps `[dist] cargo-dist-version` on the pinned cargo-dist, and `[dist] dist = true` while gens writes `publish = false` into `Cargo.toml` |

gens edits these files in place and keeps every key it did not write. In a workspace, the lint table and `[package]` keys go into `[workspace.lints]` and `[workspace.package]`, and the root package and every member inherit them; `layouts."Cargo.toml".lints = 'package` gives each member its own `[lints]`. A member that holds lints of its own conflicts, `--replace` included, since cargo cannot combine them with inherited ones; they move to `gens.ncl` or to `#[expect(lint, reason = "...")]` in source.

A workspace may declare which members each crate uses in `cargo.crates`, keyed by package name: `cargo.crates.kiln-fire.dependencies.kiln-glaze.features = ["oxide"]`, and `dev-dependencies` beside it. gens writes each edge into the member's `[dependencies]` or `[dev-dependencies]` as the whole entry, `workspace = true` with its features, and removes it when it leaves `gens.ncl`; the path and version stay in the root's `[workspace.dependencies]`, written by the project. Once `cargo.crates` is set, every member needs an entry, `kiln-glaze = {}` for one using no other member, and every crate it names must be a member; external crates stay in the manifests.

From the same edges gens writes `deny.toml`'s `[[bans.deny]]`: each member with its dependents as `wrappers`, so the `rust-deny` gate step refuses an edge `cargo.crates` lacks. cargo-deny does not tell dev-dependencies from dependencies, so a crate used only in another's tests still lists it. A member nobody uses, such as a binary, wraps itself, since a crate without wrappers is banned outright; cargo-deny warns once about that unused wrapper. `cargo-deny.bans.deny` is a record keyed by crate: a project bans an external crate beside the generated entries, `cargo-deny.bans.deny.redb.wrappers = ["kiln-glaze"]`, and a plain `wrappers` replaces a generated one.

`gens init` writes `package.repository` into `gens.ncl` as the https URL of git's `origin` remote; a project without one sets it with `--set cargo.package.repository=…`. A project bound before then runs `gens init loqui.rust` once to fill it.

The package keeps each tool's values under the tool's name: `cargo` for `Cargo.toml`, `rustfmt`, `clippy`, `cargo-deny` for `deny.toml`, `cargo-dist` for `dist-workspace.toml`, and `release-plz`; its pins and the `test:cargo` task join common's `mise`. Every value is a default: a project overrides or extends it in `gens.ncl` with a plain field at its path, as in `cargo.lints.clippy.todo = "warn"` or `cargo-deny.sources.allow-git = ["https://github.com/you/fork"]`, and extends a list with the package's own, `cargo-deny.licenses.allow = loqui.rust.cargo-deny.licenses.allow @ ["BSL-1.0"]`. The `rust-deny` step of `hk check` runs `cargo deny --all-features check`.

Setup, updates, hooks and CI follow [common](../../gens/common/README.md).

## I/O is denied by default

Every crate is pure until it says otherwise. The lint table denies `disallowed_methods`, `disallowed_types`, `print_stdout` and `print_stderr`, and `clippy.toml` lists the standard library's portable I/O, clocks, environment, processes and threads for the first two, and `RandomState`, which a `HashMap` uses without naming it. An adapter names the lints it needs [at the top of its file](../../guides/rust/README.md#lints):

```rust
#![expect(clippy::disallowed_methods, reason = "adapter: reads parcel files")]
```

A binary, each file in `tests/` and each example is a crate of its own. An `expect` whose lint never fires fails the gate, so a crate that stops performing I/O loses the line. `#[test]` functions and `#[cfg(test)]` modules may print; a helper outside them may not. `std::fs::set_times` exists from Rust 1.99; Clippy on an older toolchain warns that it cannot find it.

A project adds the I/O of its own dependencies to the package's lists, and the `std::os` types it could reach, which the package leaves out because Clippy warns about a path the target lacks:

```nickel
clippy.disallowed-types = loqui.rust.clippy.disallowed-types @ ["gix::Repository", "std::os::unix::net::UnixStream"],
```

A project that is not ready for this sets the lints back in `gens.ncl`, as in `cargo.lints.clippy.disallowed_methods = "allow"`.

## Cores

`cargo.crates.<name>.core = true` marks a member as a pure crate, as [the guide](../../guides/rust/README.md#crates) describes it. Its root file then needs no Clippy lines; the gate checks it:

```nickel
cargo.crates = {
  parcel.core = true,
  parcel-files.dependencies.parcel = {},
  lockers.dependencies = { parcel = {}, parcel-files = {} },
},
```

| Gate step | Runs on | Checks |
|---|---|---|
| `rust-core` | every core, without its tests | the lints in `cargo.core.lints`, and the entries of `lints/core/clippy.toml` |
| `rust-core-build`, in `hk check` only | every core | the build for `wasm32v1-none`, a target without `std` |
| `rust-shell` | every binary with a core in its `dependencies` | the lints in `cargo.shell.lints` |

`lints/core/clippy.toml` is the value `clippy-core`: the project's `clippy`, its own entries included, plus the cells and atomics, the macros of `log` and `tracing`, and the calls that panic although a checked counterpart exists, such as `Vec::with_capacity`.

A core depends on cores only and builds no binary; `gens sync` refuses anything else. Its `dev-dependencies` are free.

A lint at `"allow"` leaves its step, as `rest_pattern_accessible_field` must on a Clippy older than 1.99. An entry leaves the file by a filter:

```nickel
cargo.shell.lints.rest_pattern_accessible_field = "allow",
clippy-core.disallowed-methods =
  loqui.rust.clippy-core.disallowed-methods |> std.array.filter (fun path => path != "str::split_at"),
```

The filtered list holds the package's entries only, so a project that extends `clippy.disallowed-methods` appends its own here as well. In the source, `#[expect]` exempts a place from a lint in `cargo.core.lints`. It cannot exempt one from an entry that only `clippy-core` lists: `rust-clippy` does not have the entry and reports the `expect` as unfulfilled.

## Rust release

The `rust` package releases a Cargo workspace with [release-plz](https://release-plz.dev), and its binaries with [cargo-dist](https://axodotdev.github.io/cargo-dist/):

1. Every push to `main` runs `release-pr`, which opens or updates a release PR with the version bumps and changelogs (git-cliff, `cliff.toml`).
2. Merging it runs `release`; with `release_always = false` nothing releases before a release PR merges. release-plz pushes the `v<version>` tag. With the seeded `git_only = true` it versions the crates from their git tags and publishes nothing; a workspace that drops it publishes its unpublished crates to crates.io through trusted publishing.
3. When the workspace ships a binary, the `release` job dispatches cargo-dist's `release.yml` for that tag, which builds the binaries, attests them, and creates the GitHub Release.

gens seeds `release-plz.toml` and writes `[profile.dist]` into `Cargo.toml`. When a package of the workspace builds a binary, gens also seeds `dist-workspace.toml` and keeps its `[dist] cargo-dist-version` on the pinned cargo-dist; the `rust-dist` gate step runs `dist generate` after the `gens` step and fails when `release.yml` drifts from `dist-workspace.toml`. A library-only workspace gets no `dist-workspace.toml` and stops at step 2; the first sync after a binary appears adds it. A workspace whose binaries ship no release sets `cargo-dist = { workspace = {}, dist = {} }`, and gets none either.

The repository needs the git package's `.github/settings.yml` applied with `gh-settings sync`, which lets `release-pr` open the release PR, and, once:

| Setting | Why |
|---|---|
| for a workspace that publishes, a crates.io trusted publisher per crate: this repository, workflow `release-plz.yml` | `release` publishes without a stored token; crates.io accepts trusted publishing only after the first `cargo publish` from a maintainer's machine |
| for a private repository owned by a user, `github-attestations = false` in `dist-workspace.toml` | GitHub attests artifacts there only for public repositories, and the failed attestation fails every build |
| optional: variable `RELEASE_APP_CLIENT_ID` (the app's client ID) and secret `RELEASE_APP_PRIVATE_KEY` of a GitHub App with contents and pull-request write | the release PR then triggers CI, which a PR opened with `GITHUB_TOKEN` does not |

The seeded `release-plz.toml` sets `git_only = true` under `[workspace]`, so release-plz versions the crates from their git tags and skips `cargo publish`; cargo-dist still builds the binaries. A workspace that publishes to crates.io removes it, or sets `git_only = false` under the `[[package]]` of each crate it publishes. Every package tags `v<version>`, so in a workspace shipping a binary the seed lists each library member under `package` with `release = false`, and only the binaries release; otherwise the first library to release takes the tag and the binary's release fails.

A workspace under `'Proprietary` terms, or any whose `license.private` holds, carries `publish = false`, and nothing reaches crates.io. release-plz, with the seeded `git_only = true`, still versions and tags its crates; cargo-deny's `[licenses.private] ignore = true` skips their own license, which no `allow` entry names; cargo-dist, told `dist = true`, builds every binary package into the GitHub Release, as private as the repository; one kept out of it, such as an `xtask`, sets `[package.metadata.dist] dist = false` in its `Cargo.toml`. A workspace publishing to a private registry names it in `gens.ncl`, as `cargo.package.publish = ["acme"]` and `cargo-deny.licenses.private.registries = ["acme"]`.
