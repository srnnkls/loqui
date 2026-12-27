# The git package

Use `git` for its two smaller packages: `hk`, the gate's hooks, and `gh-settings`, the rules GitHub enforces on a merge. A project merges `loqui.git`, or one of them as `loqui.hk` or `loqui.gh-settings`; see [take one part of a package](../../gens/common/README.md#take-one-part-of-a-package). Setup, updates, hooks and CI follow [common](../../gens/common/README.md).

## Require CI before a merge

`gh-settings` takes its checks from `ci` and makes GitHub refuse a merge into the default branch until CI passes, for everyone, administrators included:

```bash
gens init loqui.git
gh-settings sync
```

It writes `.github/settings.yml`, the repository settings [gh-settings](https://github.com/noirbizarre/gh-settings) applies: a ruleset, `ci`, requiring the checks of CI's gate job, `github-actions.checks`, from GitHub Actions, with no bypass, and the workflow token set to read by default and allowed to create and approve pull requests, which release-plz and release-please need to open their release PRs. `gh-settings sync` shows the changes and applies them once confirmed; `gh-settings plan` shows them alone. It needs `gh` signed in as a repository administrator. Rulesets on a private repository need GitHub Pro or higher; on a free account the API answers 403.

A project adds rulesets of its own in `gens.ncl`, keyed by name beside the git package's, as `gh-settings.rulesets.signed = { target = "branch", … }`, and changes any value of the git package's at its path, as `gh-settings.rulesets.ci.enforcement = "evaluate"`. A ruleset's `rules` are keyed by rule type, the body of each its `parameters`: `gh-settings.rulesets.ci.rules.required_linear_history = {}` adds a rule beside git's, and `gh-settings.rulesets.ci.rules.required_status_checks.parameters.strict_required_status_checks_policy = true` changes one parameter and keeps the rest.

gens writes each field of a ruleset and each rule on its own, a rule's `parameters` as one value: an edit to one of these in the file is a conflict, and a rule or ruleset added there stays the project's, as do other settings, such as `repository` or `labels`.

GitHub names a job's check after the job and, in a matrix, its values in key order: the gate job on Ubuntu and macOS reports `gate (ubuntu-latest)` and `gate (macos-latest)`. `github-actions.checks` derives them from the gate job's matrix, so a matrix a project changes in `gens.ncl` changes the ruleset at the next sync; a matrix with `include` or `exclude` fails the sync until `gens.ncl` sets `github-actions.checks`.

A job the project adds to the workflow is not required; it joins the ruleset beside the gate's checks with `github-actions.checks = loqui.ci.github-actions.checks @ ["docs"]` while the project keeps loqui's gate matrix. `loqui.ci.github-actions.checks` reads that matrix, so a project that changes it lists `github-actions.checks` whole. A check another app reports takes its own `integration_id`: `gens.ncl` then sets `gh-settings.rulesets.ci.rules.required_status_checks.parameters.required_status_checks` whole.

## Publish a smaller package

Publish one when a project needs it. It is a directory with a `main.ncl` and a line in `packages` in the root `gens.ncl`, and the larger package imports it.

- It imports what it needs, such as `hk`, or declares it without a value for another package to fill, as `gh-settings` does with `github-actions.checks`.
- What two packages share is in one file both import, as `gens/rust/toolchain/main.ncl` holds the Rust version for `clippy` and `rustfmt`.
- A larger package that reads a smaller one's value by name declares it: `rust` names `clippy,` for `clippy-core`.
- `tests/scrut/smaller.md` syncs it alone beside `common`, and beside its larger package.

## Write a part

A part's files are in `gens/<package>/<part>/`, its content in `part.ncl`. The package's `main.ncl` names it and is the only place that connects it to another part.

- `part.ncl` never names the part. It reads another of its fields as `hooks`, never as `hk.hooks`: the longer path keeps loqui's value whatever the project sets. So do a `let`, an import, and a neighbour within one `gens.defaults { … }`.
- `inputs` holds what the part needs from outside, each field with a contract, a `doc` and no value. A contract closes it, so a misspelt input fails the sync.
- The part pins its own tool, in a `mise.toml` beside it.
- `tests/scrut/parts.md` takes each part by itself, changes one of its values and reads the change in the file.

A package a tool reads whole, as `"ruff.toml" = ruff`, names itself and so cannot be a part.
