# loqui packages

Strict lint, format, type-check, and hook configuration for projects that follow the loqui guides, distributed as [gens](https://github.com/srnnkls/gens) packages. The loqui repository is a gens registry: the root `gens.ncl` names it, the gens it needs, and one package per language, each in `<language>/gens/main.ncl`, plus `common`, the gate every project gets.

## Start a project

A project pins the runner, `bin/loqui`, as a mise file task in its own `mise.toml`:

```toml
[tasks.loqui]
file = "git::https://github.com/srnnkls/loqui.git//bin/loqui?ref=main"
```

mise fetches the repository at `ref` into its cache and runs the script from there. `ref` takes a branch, tag, or commit.

mise loads `git::` file tasks only with `experimental` on, and the script runs under `uv`; it runs the gens that `common` pins, through `mise exec`. Afterwards the managed `.config/mise/conf.d/loqui.toml` sets `experimental` and pins `uv` and `gens` for every checkout, CI included.

```bash
mise run loqui init rust python          # merge common, rust and python into gens.ncl
mise run loqui init python               # add a language to a bound project
mise run loqui init                      # the gate alone: hooks, CI task, tool pins
```

A language package brings that language's strict lint configuration. A project that does not meet it yet binds the gate alone, lists its existing checks as steps in `hk.pkl`, and adds the language once those lints pass.

`loqui init` runs `gens init . --git github:srnnkls/loqui common <language>...`, which declares the registry in the project's `gens.ncl`, merges the packages, sets the [license](#license), and syncs; it then writes `hk.pkl` and runs `mise trust` and `mise install`. The go package reads the module path from `go.mod` for `.golangci.yml`; a project without one sets it in `gens.ncl`, as `& { go.module = "example.com/demo" }`.

## License

`common` also holds the `license` package, which every project merges. `gens.ncl` sets three values, with no defaults:

```nickel
& { license = { id = 'MitOrApache2, holder = "Ada Vos", year = "2026" } }
```

`id` is `'MIT`, `'Apache2` or `'MitOrApache2`; it picks the files, `LICENSE` or `LICENSE-MIT` and `LICENSE-APACHE`, seeded from loqui's texts with `holder` and `year`, and the SPDX string manifests carry, as Cargo's `package.license`. `loqui init` sets the values the project's `gens.ncl` lacks: `--license`, else the license its Cargo manifest names; `--license-holder`, else `git config user.name`; `--license-year`, else this year.

## Update a project

`mise run loqui:update` refetches the runner at `ref`, runs `loqui update`, then the full gate. `loqui update`:

- moves the loqui registry pin in `gens.lock` with `gens update` and syncs what changed;
- regenerates `hk.pkl` while it is still the one loqui wrote; an edited `hk.pkl` is kept, with a note;
- moves a project still bound to loqui's retired phora blueprints to the gens packages: it drops the `loqui-*` sources and the `loqui` target from `phora.toml`, prunes what they deployed, and adopts their values in gens. phora keeps a deployed file the project edited, with a warning. phora tracks deployments per checkout path, so a fresh clone, copy or move of the project runs `phora rebuild-registry` before `loqui update`; otherwise the prune finds nothing of loqui's to remove.

To develop loqui itself, point `file` at a checkout's `bin/loqui` and run `mise run loqui init --local rust`; `gens.ncl` then names the checkout as a `path` registry.

After that, the project runs:

| Task | Runs |
|---|---|
| `mise run loqui:check` | every hk gate step, including tests |
| `mise run loqui:fix` | formatters and fixers |
| `mise run loqui:verify` | `gens sync --check .`; fails on drifted managed files |
| `mise run loqui:update` | `mise run --no-cache loqui update`, then the full gate |

## Hooks and CI

The gate defines one step set and runs it in three places:

| Where | Runs |
|---|---|
| `pre-commit` | the fast steps on staged files, fixing what they can |
| `pre-push` | every gate step, tests included, for the files the pushed commits touch |
| CI | `mise run loqui:check`: every gate step on every file |

The gate's `gens` step runs `gens sync --check .`, so a managed file that drifted from its package fails before a commit lands.

`mise install` runs `hk install --mise`, which wires git to hk in a fresh clone; on a machine with `hk install --global --mise` it leaves the global hooks in charge. Git 2.54 or newer is required for config-based hooks.

The gate's `workflows` step runs [jactionlint](https://jactionlint.jdx.dev) on the GitHub Actions workflows, composite actions and Dependabot configuration, offline, and `mise run loqui:fix` applies its safe fixes; `jactionlint update --pin-only --freeze --apply` pins each action to the commit of the release it names.

Every tool the project's own mise config requests carries an exact version (`1.100.1`, or `rev:<sha>`), so a laptop and CI run one compiler and one linter: the gate's `tool-pins` step, `mise run loqui check-pins`, fails on `latest`, `stable` or a bare major. Compilers and runtimes, such as `rust`, `go`, `zig` or `node`, belong in the project's `mise.toml`.

A project's CI workflow installs what mise does not (Emacs, a Rust cache), runs `jdx/mise-action`, then `mise run loqui:check` as its only check. Matrix axes such as Emacs versions stay in the workflow; checks belong in `hk.pkl`, so a push runs them before CI does.

## Ownership

Each `<language>/gens/` holds a package's files under plain names; `outputs` in its `main.ncl` maps each one to its path in the project. gens edits structured files in place and keeps every key it did not write; files written whole are replaced while they hold what gens wrote, and an edit is a conflict. A value marked `gens.Seed` is written once and then belongs to the project.

A project never edits managed values; it overrides a package value in `gens.ncl` at the package's path, or adds exceptions in source, one rule at a time with a reason, per [Fix lint causes](../../skills/loqui/SKILL.md#fix-lint-causes):

| Package | Managed | Project-owned extension point |
|---|---|---|
| common | `.loqui/hk/gate.pkl`, `.config/mise/conf.d/loqui.toml`; `LICENSE` files seeded | `hk.pkl` imports the gate and adds its own steps |
| rust | see [rust/gens](../../rust/gens/README.md) | `gens.ncl`, or `#[expect(lint, reason = "...")]` in source |
| python | `ty.toml`, `.loqui/python/ruff.toml`; `ruff.toml` seeded | `ruff.toml` extends the base; `ignore` and `extend-per-file-ignores` only, never `select` |
| go | `.golangci.yml` (rendered with `go.module`) | `//nolint:linter // reason` |
| elisp | `.loqui/elisp/strict.el` | `Eask` loads it |
| zig | `.loqui/zig/check.zig` | `build.zig` calls `addChecks` |
| bash | `.shellcheckrc` | `# shellcheck disable=SCxxxx` with a reason |

Toolchain pins for the lint tools live in the managed `.config/mise/conf.d/loqui*.toml`; compiler and runtime versions stay in the project's own `mise.toml`.

`mise run test-scrut` runs the end-to-end suite in the repository's `tests/scrut` against gens built from `GENS_SRC`, a sibling checkout `../gens` by default.
