# The rust package

The `rust` package, `rust/gens/main.ncl`, writes into the project:

| File | What | Owner after the first write |
|---|---|---|
| `Cargo.toml` | the lint table, `package.edition`, `package.license` from the [license package](../../common/gens/README.md#license), `workspace.resolver`, `[profile.dist]` | gens; `package.rust-version` is seeded, then the project's |
| `rustfmt.toml`, `clippy.toml`, `deny.toml` | format, clippy and cargo-deny policy | gens |
| `.config/mise/conf.d/loqui-rust.toml` | pins for cargo-deny, cargo-dist, release-plz | gens |
| `.loqui/hk/rust.pkl` | the Rust gate steps | gens |
| `.loqui/rust/cliff.toml`, `.github/workflows/release-plz.yml` | changelog format and release workflow | gens |
| `release-plz.toml`, `.github/workflows/ci.yml` | release settings and the CI workflow | seeded, then the project's |

gens edits these files in place and keeps every key it did not write. In a workspace, the lint table and `[package]` keys go into `[workspace.lints]` and `[workspace.package]`, and the root package and every member inherit them; `layouts."Cargo.toml".lints = 'package` gives each member its own `[lints]`. A member that holds lints of its own conflicts, `--adopt` included, since cargo cannot combine them with inherited ones; they move to `gens.ncl` or to `#[expect(lint, reason = "...")]` in source.

Every package value is a default: a project overrides or extends it in `gens.ncl` with a plain field at the package's path, as in `rust.lints.clippy.todo = "warn"` or `rust.deny.sources.allow-git = ["https://github.com/you/fork"]`. The heavy `rust-deny` gate step runs `cargo deny --all-features check`.

Setup, updates, hooks and CI follow [common](../../common/gens/README.md).

## Rust release

The `rust` package releases a Cargo workspace with [release-plz](https://release-plz.dev), and its binaries with [cargo-dist](https://axodotdev.github.io/cargo-dist/):

1. Every push to `main` runs `release-pr`, which opens or updates a release PR with the version bumps and changelogs (git-cliff, `.loqui/rust/cliff.toml`).
2. Merging it runs `release`; with `release_always = false` nothing releases before a release PR merges. release-plz publishes the unpublished crates to crates.io through trusted publishing and pushes the `v<version>` tag.
3. When the workspace ships a binary, the `release` job dispatches cargo-dist's `release.yml` for that tag, which builds the binaries, attests them, and creates the GitHub Release.

gens seeds `release-plz.toml` and writes `[profile.dist]` into `Cargo.toml`. When a package of the workspace builds a binary, `loqui init rust` also copies `dist-workspace.toml` and runs `dist generate`; the `rust-dist` gate step then fails when `release.yml` drifts from `dist-workspace.toml`. A library-only workspace gets no `dist-workspace.toml` and stops at step 2; a later `loqui update` adds cargo-dist once a binary appears. `loqui update` keeps `[dist] cargo-dist-version` on the pinned cargo-dist.

The repository needs, once:

| Setting | Why |
|---|---|
| Settings → Actions → "Allow GitHub Actions to create and approve pull requests" | `release-pr` opens the release PR |
| a crates.io trusted publisher per crate: this repository, workflow `release-plz.yml` | `release` publishes without a stored token; crates.io accepts trusted publishing only after the first `cargo publish` from a maintainer's machine |
| optional: variable `RELEASE_APP_CLIENT_ID` (the app's client ID) and secret `RELEASE_APP_PRIVATE_KEY` of a GitHub App with contents and pull-request write | the release PR then triggers CI, which a PR opened with `GITHUB_TOKEN` does not |

A crate that cannot be published, for example because it depends on a git revision, sets `git_only = true` under its `[[package]]` (or `[workspace]`) in `release-plz.toml`: release-plz then versions it from its git tags and skips `cargo publish`, and cargo-dist still builds it. A workspace releasing several crates at one version keeps one tag by setting `git_tag_enable = false` on every package but the one whose binary ships.
