# loqui packages

Strict lint, format, type-check, and hook configuration for projects that follow the loqui guides, distributed as [gens](https://github.com/srnnkls/gens) packages. The loqui repository is a gens registry: the root `gens.ncl` names it, the gens it needs, and one package per language, each in `gens/<language>/main.ncl`, plus `common`, the gate every project gets, and `ci`, the workflow that runs it on GitHub.

## Start a project

```bash
mise use -g github:srnnkls/gens        # once per machine
gens init --git github:srnnkls/loqui common ci rust python
gens init loqui.python                 # add a language to a bound project
gens init --git github:srnnkls/loqui common   # the gate alone
```

`gens init` declares the registry in the project's `gens.ncl`, merges the packages and syncs. `common` writes the gate's tool pins, the `test` task, its `postinstall` hook and settings into the project's `mise.toml`, value by value beside the project's own entries; `mise trust` once admits the file, and mise installs the pinned tools on the first `mise run`. gens is not among them: it has to exist before a project does, so each machine installs it globally, and CI installs `gens.min_version` before the gate: the oldest gens the project and its registries allow, as loqui's manifest names it. A language package brings that language's strict lint configuration. A project that does not meet it yet merges `common` alone, lists its existing checks as steps at `hk.layers.<name>` in `gens.ncl`, and adds the language once those lints pass.

A project overrides a package's values in a record merged right after the package, so the package and its overrides come and go together. The order decides nothing: the project's value beats the package's anywhere in the chain.

```nickel
& loqui.ci
& { github-actions.workflow.jobs.gate.strategy.matrix.os = ["ubuntu-latest"] }
```

A list the project sets replaces the package's whole. The project adds to one with `@` on the package's value, and drops an item with `std.array.filter` on it, restating nothing:

```nickel
& loqui.rust
& {
  cargo-deny.licenses.allow =
    loqui.rust.cargo-deny.licenses.allow
    |> std.array.filter (fun id => id != "Apache-2.0 WITH LLVM-exception")
    |> (fun ids => ids @ ["Zlib"]),
}
```

The go package reads the module path from `go.mod` for `.golangci.yml`; a project without one sets it in `gens.ncl`, as `& { golangci-lint.module = "example.com/demo" }`. It releases the module as a library, a CLI or a gh extension, or not at all, as `release-please.release` in `gens.ncl` says, from the version of its latest tag; see [gens/go](../../gens/go/README.md#go-release).

gens writes `hk.pkl` whole: the gate, then the steps of every entry in `hk.layers`, so a language added later joins the gate. A step carries any field of hk's `Step`; `fixers` holds every fast step with a `fix`, without its `check`. A project adds its own steps in `gens.ncl` under a name of its own:

```nickel
& {
  hk.layers.docs.fast.mdbook = { glob = ["docs/**"], check = "mdbook build" },
}
```

adds hooks beside the gate's at `hk.hooks`, by hk's hook name, as `hk.hooks.post-checkout.steps.worktreeinclude = { check = "git worktreeinclude apply --quiet" }`, and changes a language's step at `hk.layers.<language>`; the change reaches its fixer too:

```nickel
& {
  hk.layers.python.fast.python-ruff.glob = loqui.python.hk.layers.python.fast.python-ruff.glob @ ["**/*.md"],
}
```

## License

`common` also holds the `license` package:

```nickel
& { license.terms = 'MitOrApache2 { holder = "Ada Vos", year = "2026" } }
```

`terms` is `'Mit`, `'Apache2`, `'MitOrApache2` or `'Proprietary`, each carrying the holder and year the notices name. Its tag picks the files, `LICENSE` or `LICENSE-MIT` and `LICENSE-APACHE`, seeded from loqui's texts, and the SPDX expression manifests carry, `license.spdx`, as Cargo's `package.license`. `gens init` writes `terms` into `gens.ncl`: `'MitOrApache2` unless `--set "license.terms:='Mit { holder = …, year = … }"` names another, `holder` from git's `user.name` and `year` from the current year. A sync reads them from `gens.ncl` only, so a later change of loqui's default never relicenses a project.

`'Proprietary` grants no license. Its seeded `LICENSE` reserves every right to the holder, as the text behind its SPDX value, `LicenseRef-Proprietary`, and takes the project's own terms in its place. It sets `license.private`, which keeps the packages off public registries: rust writes `publish = false`, see [gens/rust](../../gens/rust/README.md#rust-release). The other language packages write no manifest; a Python project's `pyproject.toml` carries `license = "LicenseRef-Proprietary"`, `license-files = ["LICENSE"]` and the classifier `Private :: Do Not Upload`, which PyPI refuses, and a Go module has `LICENSE` alone.

A sync seeds each license file once, so a change of terms leaves the files of the earlier ones to the project: it deletes `LICENSE-MIT` and `LICENSE-APACHE`, and rewrites a `LICENSE` the earlier terms seeded; a `LICENSE` they never seeded comes from the new terms.

## Require CI before a merge

`git` holds `gh-settings`, which needs `ci` and makes GitHub refuse a merge into the default branch until CI passes, for everyone, administrators included:

```bash
gens init loqui.git
gh-settings sync
```

It writes `.github/settings.yml`, the repository settings [gh-settings](https://github.com/noirbizarre/gh-settings) applies: a ruleset, `ci`, requiring the checks of CI's gate job, `github-actions.checks`, from GitHub Actions, with no bypass, and the workflow token set to read by default and allowed to create and approve pull requests, which release-plz and release-please need to open their release PRs. `gh-settings sync` shows the changes and applies them once confirmed; `gh-settings plan` shows them alone. It needs `gh` signed in as a repository administrator. Rulesets on a private repository need GitHub Pro or higher; on a free account the API answers 403.

A project adds rulesets of its own in `gens.ncl`, keyed by name beside the git package's, as `gh-settings.rulesets.signed = { name = "signed", … }`, and changes any value of the git package's at its path, as `gh-settings.rulesets.ci.enforcement = "evaluate"`. A ruleset's `rules` are keyed by rule type, the body of each its `parameters`: `gh-settings.rulesets.ci.rules.required_linear_history = {}` adds a rule beside git's, and `gh-settings.rulesets.ci.rules.required_status_checks.parameters.strict_required_status_checks_policy = true` changes one parameter and keeps the rest. gens writes `rulesets` whole, so an edit to it in the file is a conflict. Other settings, such as `repository` or `labels`, go into the file, which gens keeps.

GitHub names a job's check after the job and, in a matrix, its values in key order: the gate job on Ubuntu and macOS reports `gate (ubuntu-latest)` and `gate (macos-latest)`. `github-actions.checks` derives them from the gate job's matrix, so a matrix a project changes in `gens.ncl` changes the ruleset at the next sync; a matrix with `include` or `exclude` fails the sync until `gens.ncl` sets `github-actions.checks`. A job the project adds to the workflow is not required; it joins the ruleset beside the gate's checks with `github-actions.checks = loqui.ci.github-actions.checks @ ["docs"]` while the project keeps loqui's gate matrix. `loqui.ci.github-actions.checks` reads that matrix, so a project that changes it lists `github-actions.checks` whole. A check another app reports takes its own `integration_id`: `gens.ncl` then sets `gh-settings.rulesets.ci.rules.required_status_checks.parameters.required_status_checks` whole.

## Set up agents

`ai` holds `henia` and `fas`, which set up coding agents for the project:

```bash
gens init loqui.ai
henia sync
```

`henia` writes `henia.toml` value by value: a dependency on the loqui skill, and for Claude Code and Codex the hooks running `fas eval` on every event fas serves. `henia sync` fetches the skill at the commit `henia.lock` pins, then installs it into `.claude/` and `.codex/` and merges the hooks into `.claude/settings.json` and `.codex/config.toml`; `henia install` installs alone. hk runs `henia sync` after each checkout and merge, so a pulled `henia.lock` or `henia.toml` reaches the harnesses; once the lock is fetched it runs offline. A project adds a harness or a hook in `gens.ncl` at `henia.harness`, and other henia settings to the file, which gens keeps.

`fas` writes `.fas/rules/loqui/loqui.cue`, the rules fas evaluates beside the user's own:

| Rule | Does |
|---|---|
| `loqui-gens-managed` | denies an edit to a path gens writes whole, `fas.managed`: `hk.pkl`, `gens.lock` and `.gens/` |
| `loqui-guide-<language>` | points an agent editing the language's files to its loqui guide, once the project merges the language's package |

A project adds paths at `fas.managed`, as `fas.managed = loqui.ai.fas.managed @ ["ty.toml"]`, and changes a guide at `fas.guides.<language>`; its own rules go into `.fas/rules/` beside `loqui/`. The gate's `fas-vet` step runs `fas vet` on the rules.

## Lint the text agents read

`agent-docs` lints skills, guides, `CLAUDE.md` and package READMEs with satz and henia, on the pages the project names in `gens.ncl`; see [gens/agent-docs](../../gens/agent-docs/README.md). It also checks web links once a week, on the pages named for that. It needs neither `ai` nor its hooks.

## Update a project

`gens update` moves the loqui registry pin in `gens.lock` and syncs what changed; `hk check --all` then runs the full gate.

To develop loqui itself, declare a checkout as a `path` registry, `gens init --path ../loqui …`, or stand it in for one run with `gens sync --registry loqui=../loqui`.

A project whose `mise.toml` still pins gens runs that gens until a sync removes the pin; gens 0.1.9 dropped the positional project argument, so a project pinned to 0.1.8 deletes the pin by hand first. With gens installed globally, a project merging rust runs `gens init loqui.rust` in place of `gens sync`: it fills `package.repository` from the `origin` remote, then syncs.

```bash
mise use -g github:srnnkls/gens
gens sync
```

loqui needs gens 0.3.1, which settles a conflict with `gens sync --replace`, toward the package, or `--keep`, toward the file; `--adopt` records only the values that already agree.

Since loqui 9f6aa31 the rust package pins the compiler: one `mise.tools.rust.version` writes mise's `rust`, `rust-toolchain.toml`'s `channel` and, as its minor version, `package.rust-version`. mise's `rust` becomes a table carrying the version and the clippy and rustfmt components, so mise installs them. A project's `rust = "…"` line conflicts, as do its other values that differ; `gens sync --replace` replaces them, and setting `mise.tools.rust.version` and `cargo.package.rust-version` in `gens.ncl` first keeps the project's versions.

Since loqui 6ea324c common writes `.github/workflows/ci.yml` as values, where it wrote the whole file before. gens 0.1.14 releases the whole file on the next sync, and `gens sync --replace` once takes over its values, keeping the project's own jobs.

The go package pins Go: mise's `go` is the version of `go.mod`'s `toolchain` directive, else of its `go` directive, `go 1.27` as `1.27.0`, so CI installs Go on a runner that lacks it. A project's `go = "…"` line that differs conflicts; `gens sync --replace` replaces it, and a `toolchain` directive in `go.mod`, `go mod edit -toolchain=go<version>`, or `mise.tools.go` in `gens.ncl` keeps the project's version. A project without `go.mod` sets `mise.tools.go`.

The go package releases the module and fails a sync until `gens.ncl` sets `release-please.release`: `gens init loqui.go` writes `'Library { version = "0.1.0" }`; a module with `v*` tags sets the latest one's version, picks `'Cli` or `'GhExtension` to build binaries, or sets `'Off`; see [gens/go](../../gens/go/README.md#go-release).

The packages keep each tool's values under the tool's own name, as `cargo-deny` or `golangci-lint`, instead of the package's. Every package's `tools` and `tasks` move to `mise.tools` and `mise.tasks`, and `common.mise` to `mise`. A project's `gens.ncl` also moves:

| Package | From | To |
|---|---|---|
| rust | `rust.lints`, `rust.package`, `rust.resolver`, `rust.dist` | `cargo.lints`, `cargo.package`, `cargo.workspace.resolver`, `cargo.profile.dist` |
| rust | `rust.format`, `rust.clippy`, `rust.deny`, `rust.dist-workspace` | `rustfmt`, `clippy`, `cargo-deny`, `cargo-dist` |
| rust | `rust.changelog`, `rust.workflows.release` | `release-plz.changelog`, `release-plz.workflow` |
| python | `python.ruff`, `python.ty` | `ruff`, `ty` |
| go | `go.module`, `go.release`, `go.release-please`, `go.goreleaser` | `golangci-lint.module`, `release-please.release`, `release-please.config`, `goreleaser.config` |
| zig, elisp, bash | `zig.check`, `elisp.strict`, `bash.shellcheck` | `zig-build.check`, `eask.strict`, `shellcheck.config` |

A value read from the package loses its repeated name: `loqui.rust.rust.deny.licenses.allow` becomes `loqui.rust.cargo-deny.licenses.allow`. `rust.dist-workspace = {}` becomes `cargo-dist = { workspace = {}, dist = {} }`, and a dropped runner, as `python.tasks = {}`, becomes `mise.tasks."test:pytest" = {}`.

Managed files move to the paths their tools read by default. gens writes ruff's base into `ruff.toml` value by value in place of `.loqui/python/ruff.toml`: a project deletes the seeded `extend = ".loqui/python/ruff.toml"` line and its empty `ignore`, and moves any other ignores to `ruff.lint.ignore` in `gens.ncl`. The changelog format moves from `.loqui/rust/cliff.toml` to `cliff.toml`: a project sets `changelog_config = "cliff.toml"` in its `release-plz.toml`. hk's gate moves from `.loqui/hk/` into `hk.pkl`, which gens now writes whole: a project moves the steps its `hk.pkl` added to `hk.layers.<name>` in `gens.ncl` and its own hooks to `hk.hooks`, deletes `.loqui/hk/gate.pkl` and runs `gens sync --replace` once. A dropped test task, as `mise.tasks."test:pytest" = {}`, drops its gate step. A sync removes the old files.

The license moved into one variant: a project replaces `license = { id = 'Mit, holder = …, year = … }` with `license.terms = 'Mit { holder = …, year = … }`, keeping its tag.

common's CI workflow moves into the package `ci`, under `github-actions`: a project that runs it adds the package, `gens init loqui.ci`, or a sync removes `.github/workflows/ci.yml`, and its `ci.workflow` and `ci.setup` in `gens.ncl` become `github-actions.workflow` and `github-actions.setup`. forge requires the gate job's own checks and drops the `loqui-gate` job: a sync removes the job from `ci.yml`, its `github-gate-job` step and `.loqui/forge/github.py`, and `.github/settings.yml` holds the ruleset `ci` in place of `loqui gate`. gh-settings keeps a ruleset the file no longer lists, and `loqui gate` requires a check no job reports any more: after `gh-settings sync` applies `ci`, delete `loqui gate` in the repository's rules settings. The `loqui:protect` task goes; `gh-settings sync` applies the settings.

The package `forge` becomes `git`, and its settings move from `github` to `gh-settings`: a project merges `loqui.git` in place of `loqui.forge` and its `github.rulesets` and `github.actions` in `gens.ncl` become `gh-settings.rulesets` and `gh-settings.actions`. Their rulesets key `rules` by type: a project's `gh-settings.rulesets.<name>.rules = [{ type = "required_signatures" }]` in `gens.ncl` becomes `gh-settings.rulesets.<name>.rules.required_signatures = {}`, a rule's other fields its value; a list fails the sync.

The language packages write their gate steps as data, `.loqui/hk/layers/<language>.json`, in place of `.loqui/hk/<language>.pkl`, and a sync moves them. A `hk.pkl` that amends a language's step, as `glob = super.glob + …`, sets it in `gens.ncl` at `hk.layers.<language>` instead: hk's Pkl evaluator resolves no `super` for steps read from the layers.

The elisp and zig packages write no files: a project deletes the `strict.el` `load` from `Eask` and the `addChecks` call from `build.zig`, and a sync removes `.loqui/`.

A project still bound to loqui's retired phora blueprints moves once:

1. Drop the `loqui-*` sources and the `loqui` target from `phora.toml`, and the `[tasks.loqui]` file task from `mise.toml`.
2. `phora sync --prune` removes what they deployed; phora keeps a deployed file the project edited, with a warning. phora tracks deployments per checkout path, so a fresh clone, copy or move runs `phora rebuild-registry` first.
3. `gens init --git github:srnnkls/loqui --adopt common <language>...` takes the values the blueprints wrote.

After that, the project runs:

| Command | Runs |
|---|---|
| `hk check --all` | every hk gate step, including tests |
| `hk fix --all` | formatters and fixers |
| `gens sync --check` | fails on drifted managed files |
| `gens update` | moves the loqui registry pin and syncs what changed |
| `mise lock --check` | fails when `mise.lock` no longer matches the tool requests |
| `gh-settings sync` | with `git`: applies `.github/settings.yml`, the ruleset requiring CI's gate checks and workflows allowed to open pull requests |
| `mise run test` | every `test:*` task |
| `mise run test:<suite>` | one test suite |

## Test tasks

`common` defines `test`, which depends on `test:*`. Each language package adds its runner under that prefix, and the gate's test step runs the task, so a commit's gate and `mise run test` run the same command:

| Package | Task | Runs |
|---|---|---|
| rust | `test:cargo` | `cargo test --workspace` |
| python | `test:pytest` | `uv run pytest` |
| go | `test:go` | `go test ./...` |
| zig | `test:zig` | `zig build test` |
| elisp | `test:eask` | `eask run script test` |

A project adds its own suites to `mise.toml` under the same prefix, such as `[tasks."test:scrut"]`. It changes a runner in `gens.ncl` by setting the whole task, `mise.tasks."test:cargo" = { description = "…", run = "cargo nextest run" }`, and drops one with an empty record, as `mise.tasks."test:pytest" = {}`, which drops the gate step that runs it. With no `test:*` task, `mise run test` fails.

## Keep scrut suites out of the user's environment

`cli` holds `scrut`, the shell for [scrut](https://github.com/facebookincubator/scrut) suites. scrut starts each block's bash from the environment it was started in, which makes an `unset` in a setup block hold for that block alone. Git exports `GIT_DIR`, `GIT_INDEX_FILE` and more to its hooks, so a suite the gate runs creates its fixture repositories in the repository running the hook, and a suite reading `HOME` reads the user's configuration. The shell starts every block:

- without the variables `git rev-parse --local-env-vars` lists, `GIT_CEILING_DIRECTORIES`, `GIT_NAMESPACE`, `GIT_CONFIG_GLOBAL` and `GIT_CONFIG_SYSTEM`, and with `GIT_CONFIG_NOSYSTEM=1`;
- with `HOME` and the XDG base directories in `$TMPDIR/env`, one per document, where a `.gitconfig` names the user `scrut` and the default branch `main`.

```bash
gens init loqui.cli
```

gens writes `tests/scrut/fixture` executable. Only a document that calls git takes the shell, in its frontmatter:

```markdown
---
shell: tests/scrut/fixture
---
```

scrut resolves the path from its working directory, so the suite runs from the repository root, as `scrut test tests/scrut`. The shell joins the suites at `scrut.dir`, `tests/scrut` unless `gens.ncl` names another directory.

gens seeds `tests/scrut/fixture.md` once, the project's to keep: a document that takes the shell and runs it under the variables a hook exports, so the suite fails when the shell stops clearing them.

A document builds its inputs inline, in the block before the check that reads them. What every document needs to run reproducibly goes in `gens.ncl`: before every block the shell exports `scrut.environment` and runs `scrut.fixtures`, both by name in name order. A fixture runs before each block, so it checks for what it builds:

```nickel
& loqui.cli
& {
  scrut.environment = { TZ = "Europe/Berlin" },
  scrut.fixtures.core = "[ -d core ] || { git init -q core && git -C core commit -q --allow-empty -m core; }",
}
```

Helpers too large to read inline go in a file of the suites a document sources in its first block, `source "$TESTDIR/helpers.sh"`; scrut keeps their functions for the document's later blocks.

A project sets a shell of its own at `scrut.shell`.

## Hooks and CI

The gate defines one step set and runs it in three places:

| Where | Runs |
|---|---|
| `pre-commit` | the fast steps on staged files, fixing what they can |
| `pre-push` | `hk check --all`, when the push updates the remote's default branch or the project has no `.github/settings.yml`; with one, a feature branch's pull request runs CI instead |
| CI | `hk check --all`: every gate step on every file |

A remote added after the clone needs `git remote set-head <remote> --auto` before `pre-push` recognizes its default branch.

The gate's `gens` step runs `gens sync --check`, so a managed file that drifted from its package fails before a commit lands.

`mise install` runs `hk install --mise`, which wires git to hk in a fresh clone; on a machine with `hk install --global --mise` it leaves the global hooks in charge. Git 2.54 or newer is required for config-based hooks.

The gate's `workflows` step runs [arbitre](https://arbitre.jdx.dev) on the GitHub Actions workflows, composite actions and Dependabot configuration, offline, and `hk fix --all` applies its safe fixes; `arbitre update --pin-only --freeze --apply` pins each action to the commit of the release it names. Installing arbitre needs mise 2026.12.11 or newer.

The project commits `mise.lock`, the exact version, download URL and checksum of every tool for Linux x64 and macOS arm64, so a laptop and CI run one compiler and one linter: common sets `lockfile = true`, and the gate's `tool-lock` step, `mise lock --check`, fails when a request no longer matches its locked version, and `hk fix` runs `mise lock`. The rust package pins the Rust compiler, with clippy and rustfmt, overridden as `mise.tools.rust.version` in `gens.ncl`, and the go package pins Go at the version `go.mod` names; other compilers and runtimes, such as `zig` or `node`, belong in the project's `mise.toml`.

`ci` holds `github-actions`, which writes the CI workflow, `.github/workflows/ci.yml`, as data: on pushes to `main` and every pull request, its `gate` job checks out, installs mise with `jdx/mise-action`, then runs `hk check --all` as its only check, on Ubuntu and macOS. The job sets `MISE_LOCKED=1` with `MISE_LOCKED_SCOPES=project`, so the project's tools install only from `mise.lock`; gens stays outside it. A package adds a step that installs what mise does not between the two as `github-actions.setup.<name>`, as ci adds gens, `mise use -g github:srnnkls/gens@%{gens.min_version}`, and rust its cache; steps run in name order. A project overrides a value in `gens.ncl` at its path under `github-actions.workflow`, as `github-actions.workflow.jobs.gate.strategy.matrix.os = ["ubuntu-latest"]` or an Emacs version axis, and adds jobs of its own to the file, which gens keeps. Checks belong in the gate, at `hk.layers` in `gens.ncl`, so a push runs them before CI does. A leg on a self-hosted runner takes its label in the matrix, and the label goes into `arbitre`, which `common` writes 1:1 into `.github/arbitre.yaml` once the project sets a value there; arbitre fails a label it does not know:

```nickel
& loqui.ci
& {
  github-actions.workflow.jobs.gate.strategy.matrix.os = ["ubuntu-latest", "studio"],
  arbitre.self-hosted-runner.labels = ["studio"],
}
```

A self-hosted runner may lack tools hosted images ship, so the project pins in `mise.toml` what its checks call beyond the gate's own, as `ripgrep` or `python`.

A project whose `ci.yml` predates the package takes it over with `gens sync --replace`, which keeps the project's own jobs and comments.

## Ownership

Each `gens/<language>/` holds a package's files under plain names; `outputs` in its `main.ncl` maps each one to its path in the project. gens edits structured files in place and keeps every key it did not write; files written whole are replaced while they hold what gens wrote, and an edit is a conflict. A value marked `gens.Seed` is written once and then belongs to the project.

A project never edits managed values; it overrides a package value in `gens.ncl` at the package's path, or adds exceptions in source, one rule at a time with a reason, per [Fix lint causes](../../skills/loqui/SKILL.md#fix-lint-causes):

| Package | Managed | Project-owned extension point |
|---|---|---|
| common | `hk.pkl`, its values in `mise.toml`; `LICENSE` files seeded | `gens.ncl` adds steps and changes a language's at `hk.layers`, and hooks at `hk.hooks` |
| ci | its values in `.github/workflows/ci.yml` | `gens.ncl` at `github-actions`; `ci.yml` keeps the project's own jobs |
| rust | see [gens/rust](../../gens/rust/README.md) | `gens.ncl`, or `#[expect(lint, reason = "...")]` in source |
| python | `ty.toml`, its values in `ruff.toml` | `gens.ncl` at `ruff`; `ruff.toml` keeps the project's own entries, `extend-per-file-ignores` among them, never `select` |
| go | see [gens/go](../../gens/go/README.md) | `gens.ncl`, or `//nolint:linter // reason` in source |
| elisp, zig | their values in `mise.toml` and gate steps in `hk.pkl` | `gens.ncl` at `hk.layers.elisp` or `hk.layers.zig` |
| bash | `.shellcheckrc` | `# shellcheck disable=SCxxxx` with a reason |
| agent-docs | `.satz/lint/agent-docs.md`, its values in `satz.toml`, `henia.toml`, `lychee.toml` and `.github/workflows/links.yml` | `gens.ncl` at `agent-docs`, `satz`, `henia.lint` and `lychee`; rules of the project's own in `.satz/lint/` |
| cli | `tests/scrut/fixture`; `tests/scrut/fixture.md` once | a scrut document's frontmatter takes it, `shell: tests/scrut/fixture` |

The packages write the lint tools' pins into `mise.toml`'s `[tools]`, and rust's and go's compilers; other compiler and runtime pins there stay the project's. A project that needs a `postinstall` hook of its own sets `mise.hooks.postinstall` in `gens.ncl`.

`mise run test:scrut` runs the end-to-end suite in the repository's `tests/scrut` against the gens on `PATH`.
