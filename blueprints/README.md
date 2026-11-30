# Blueprints

Strict lint, format, type-check, and hook configuration for projects that follow the loqui guides, distributed with [phora](https://github.com/srnnkls/phora).

## Start a project

A project pins the runner, `bin/loqui`, as a mise file task in its own `mise.toml`:

```toml
[tasks.loqui]
file = "git::https://github.com/srnnkls/loqui.git//bin/loqui?ref=main"
```

mise fetches the repository at `ref` into its cache and runs the script from there, so the blueprints it reads come from the same commit. `ref` takes a branch, tag, or commit. `loqui init` and `loqui update` rewrite it to the full commit they bind, like an exact tool pin: mise keeps a fetched branch in its cache and never refreshes it, so a branch `ref` would keep running whichever commit it first fetched.

mise loads `git::` file tasks only with `experimental` on, and the script runs under `uv`. The first `loqui init` needs both from the machine; afterwards the managed `.config/mise/conf.d/loqui.toml` sets `experimental` and pins `uv` for every checkout, CI included.

```bash
mise run loqui init rust python          # bind the blueprints at the runner's commit
mise run loqui init go --var go_module=example.com/demo
mise run loqui init rust-release         # add a layer to a bound project
mise run loqui init                      # the gate alone: hooks, CI task, tool pins
```

A language layer brings that language's strict lint configuration. A project that does not meet it yet binds the gate alone, lists its existing checks as steps in `hk.pkl`, and adds the language layer once those lints pass.

`loqui init` writes each layer's `phora.toml` into the project's and pins every `loqui-*` source to the commit the runner was fetched at, copies scaffold files the project lacks, writes `hk.pkl`, then runs `phora sync`, `mise trust`, and `mise install`.

## Update a project

`mise run loqui:update` fetches the runner at the tip of loqui's `main`, runs `loqui update`, then the full gate. `loqui update` does what `init` does for the layers the project already binds:

- `ref` in `[tasks.loqui]` is pinned to the runner's commit, so later `mise run loqui …` calls, including the gate's, run that runner;
- the `loqui-*` sources and the `loqui` target in `phora.toml` are rewritten from the runner's blueprints and pinned to its commit, so new, renamed, and dropped managed files arrive with the next sync;
- scaffold files a newer blueprint added are copied when the project lacks them;
- `hk.pkl` is regenerated while it is still the one loqui wrote; an edited `hk.pkl` is kept, with a note.

A project holds its loqui commit until it runs `loqui:update`. To bind another commit, for example a branch under review, set `ref` to it and run `mise run --no-cache loqui update`. Project sources and targets in `phora.toml` are never touched; bind them in a target other than `loqui`.

To develop loqui itself, point `file` at a checkout's `bin/loqui` and run `mise run loqui init --local rust`; the sources then bind the committed HEAD of that checkout through `phora.local.toml`.

After that, the project runs:

| Task | Runs |
|---|---|
| `mise run loqui:check` | every hk gate step, including tests |
| `mise run loqui:fix` | formatters and fixers |
| `mise run loqui:verify` | `phora sync --frozen --force`, then `git diff --exit-code`; fails on drifted managed files |
| `mise run loqui:update` | `loqui update` from the tip of loqui's `main`, then the full gate |

## Hooks and CI

The gate defines one step set and runs it in three places:

| Where | Runs |
|---|---|
| `pre-commit` | the fast steps on staged files, fixing what they can |
| `pre-push` | every gate step, tests included, for the files the pushed commits touch |
| CI | `mise run loqui:check`: every gate step on every file |

`mise install` runs `hk install --mise`, which wires git to hk in a fresh clone; on a machine with `hk install --global --mise` it leaves the global hooks in charge. Git 2.54 or newer is required for config-based hooks.

The gate's `workflows` step runs [jactionlint](https://jactionlint.jdx.dev) on the GitHub Actions workflows, composite actions and Dependabot configuration, offline, and `mise run loqui:fix` applies its safe fixes; `jactionlint update --pin-only --freeze --apply` pins each action to the commit of the release it names.

Every tool the project's own mise config requests carries an exact version (`1.100.1`, or `rev:<sha>`), so a laptop and CI run one compiler and one linter: the gate's `tool-pins` step, `mise run loqui check-pins`, fails on `latest`, `stable` or a bare major. Compilers and runtimes, such as `rust`, `go`, `zig` or `node`, belong in the project's `mise.toml`.

A project's CI workflow installs what mise does not (Emacs, a Rust cache), runs `jdx/mise-action`, then `mise run loqui:check` as its only check. Matrix axes such as Emacs versions stay in the workflow; checks belong in `hk.pkl`, so a push runs them before CI does.

`mise run loqui:protect` makes the gate's CI checks required on the default branch. The gate jobs are the workflow jobs with a step running `mise run loqui:check`; their check runs carry the names GitHub gives them: the job's `name:` or key, followed by each matrix combination's values in parentheses (`gate (ubuntu-latest)`), or with `${{ matrix.* }}` substituted when the name references the matrix. `include` and `exclude` expand as GitHub expands them. The command writes the repository ruleset `loqui gate`, which requires those checks from GitHub Actions on `~DEFAULT_BRANCH`; a second run replaces that ruleset's rules with the current gate jobs and keeps its bypass list, and other rulesets and branch protection stay as they are. It fails, naming the job, when a gate job's checks cannot be derived from the workflow alone (a name with expressions other than `matrix.*`, a matrix built by an expression, a matrix with no combination) or its workflow does not run on `pull_request`, and fails when no job runs the gate. `mise run loqui:protect --dry-run` prints the ruleset without contacting GitHub. Rulesets on private repositories need GitHub Pro, Team or Enterprise.

## Ownership

Each layer, `<layer>/`, holds its blueprint files under plain names; the `take` table in `<layer>/phora.toml` maps each one to its path in the project. Files under `<layer>/scaffold/` end in `.template`, so tools never read them as live configuration; they are copied once without that suffix, when the project lacks them, and then belong to the project.

Deployed blueprint files are phora artifacts: verbatim, hash-verified, overwritten on sync. A project never edits them; it adds exceptions on top, one rule at a time with a reason, per [Fix lint causes](../skills/loqui/SKILL.md#fix-lint-causes):

| Language | Managed | Project-owned extension point |
|---|---|---|
| all | `.loqui/hk/gate.pkl`, `.config/mise/conf.d/loqui.toml` | `hk.pkl` imports the gate and adds its own steps |
| Rust | `rustfmt.toml`, `clippy.toml`, `.loqui/rust/lints.toml` | `#[expect(lint, reason = "...")]` in source |
| Python | `ty.toml`, `.loqui/python/ruff.toml` | `ruff.toml` extends the base; `ignore` and `extend-per-file-ignores` only, never `select` |
| Go | `.golangci.yml` (rendered with `go_module`) | `//nolint:linter // reason` |
| Emacs Lisp | `.loqui/elisp/strict.el` | `Eask` loads it |
| Zig | `.loqui/zig/check.zig` | `build.zig` calls `addChecks` |
| Bash | `.shellcheckrc` | `# shellcheck disable=SCxxxx` with a reason |
| Rust release | `.github/workflows/release-plz.yml`, `.github/workflows/release.yml` (a copy of `.loqui/rust-release/release.yml`), `.loqui/rust-release/cliff.toml`; `[dist] cargo-dist-version` and `allow-dirty` in `dist-workspace.toml` | `release-plz.toml`, the rest of `dist-workspace.toml` |

Cargo has no way to extend a lint table from another file, so `loqui merge-lints` writes `.loqui/rust/lints.toml` into `[workspace.lints]` (or `[lints]` for a single package) on every sync, and the `rust-lints` gate step fails when the table or a member's `lints.workspace = true` drifts.

Toolchain pins for the lint tools live in the managed `.config/mise/conf.d/loqui*.toml`; compiler and runtime versions stay in the project's own `mise.toml`.

## Rust release

The `rust-release` layer releases a Cargo workspace with [release-plz](https://release-plz.dev), and its binaries with [cargo-dist](https://axodotdev.github.io/cargo-dist/):

1. Every push to `main` runs `release-pr`, which opens or updates a release PR with the version bumps and changelogs (git-cliff, `.loqui/rust-release/cliff.toml`).
2. Merging it runs `release`; with `release_always = false` nothing releases before a release PR merges. release-plz publishes the unpublished crates to crates.io through trusted publishing and pushes the `v<version>` tag.
3. When the workspace ships a binary, the `release` job dispatches `release.yml` for that tag, which builds the binaries with cargo-dist, attests them, and creates the GitHub Release.

`release.yml` is cargo-dist's release workflow, hardened and owned by loqui: it installs cargo-dist and Rust with `jdx/mise-action` from the project's mise config, grants each job only the permissions it uses, and passes the tag to its scripts through the environment. `allow-dirty = ["ci"]` in `dist-workspace.toml` keeps cargo-dist from regenerating it, so `dist-workspace.toml` settings that change cargo-dist's generated workflow, such as `publish-jobs` or `github-build-setup`, take no effect.

`loqui init rust-release` copies `release-plz.toml`. When a package of the workspace builds a binary, it also copies `dist-workspace.toml`, adds `[profile.dist]` to `Cargo.toml`, and copies `.loqui/rust-release/release.yml` to `.github/workflows/release.yml`; the `rust-release-dist` gate step then fails when the two differ, and `mise run loqui:fix` copies it again. A library-only workspace gets no `dist-workspace.toml` and no `release.yml`, and stops at step 2; a later `loqui update` adds cargo-dist once a binary appears. `loqui update` keeps `[dist] cargo-dist-version` on the pinned cargo-dist.

The repository needs, once:

| Setting | Why |
|---|---|
| Settings → Actions → "Allow GitHub Actions to create and approve pull requests" | `release-pr` opens the release PR |
| a crates.io trusted publisher per crate: this repository, workflow `release-plz.yml` | `release` publishes without a stored token; crates.io accepts trusted publishing only after the first `cargo publish` from a maintainer's machine |
| optional: variable `RELEASE_APP_CLIENT_ID` (the app's client ID) and secret `RELEASE_APP_PRIVATE_KEY` of a GitHub App with contents and pull-request write | the release PR then triggers CI, which a PR opened with `GITHUB_TOKEN` does not |

A crate that cannot be published, for example because it depends on a git revision, sets `git_only = true` under its `[[package]]` (or `[workspace]`) in `release-plz.toml`: release-plz then versions it from its git tags and skips `cargo publish`, and cargo-dist still builds it. A workspace releasing several crates at one version keeps one tag by setting `git_tag_enable = false` on every package but the one whose binary ships.
