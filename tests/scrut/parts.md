---
shell: tests/scrut/fixture
---

# Parts of a package

`hk`, `gh-settings` and `github-actions` are parts: a project takes one as a field, without the rest
of its package, and its own settings still reach it.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ part() { mkdir -p "$1" && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n& {\n%s\n}\n' "$2" >"$1/gens.ncl" && gens_sync "$1"; }
```

## github-actions

The workflow comes without `ci`, with the project's matrix and setup step in it.

```scrut
$ part workflow '  github-actions = loqui.ci.github-actions,
>   github-actions.workflow.jobs.gate.strategy.matrix.os = ["ubuntu-latest"],
>   github-actions.setup.pdf = { run = "echo pdf" },' >/dev/null && yq -o json -I0 '.jobs.gate | [.strategy.matrix.os, [.steps[].run | select(. == "echo*")]]' workflow/.github/workflows/ci.yml
[["ubuntu-latest"],["echo pdf"]]
```

## gh-settings

`inputs.checks` names the checks a merge waits for, here those of a project with a CI of its own.

```scrut
$ part settings '  gh-settings = loqui.git.gh-settings & { inputs.checks = ["test"] },
>   gh-settings.rulesets.ci.enforcement = "evaluate",' >/dev/null && yq -o json -I0 '.rulesets[0] | [.enforcement, [.rules[0].parameters.required_status_checks[].context]]' settings/.github/settings.yml && grep gh-settings settings/mise.toml
["evaluate",["test"]]
"github:noirbizarre/gh-settings" = "0.3.0"
```

The part has no checks of its own: without the input the sync fails.

```scrut
$ part unfilled '  gh-settings = loqui.git.gh-settings,' | head -n 1
error: missing definition for `checks`
```

An input the part does not have fails the sync too.

```scrut
$ part misspelt '  gh-settings = loqui.git.gh-settings & { inputs.check = ["test"] },' | grep 'extra field `'
       extra field `check`
```

`git` fills the input from `github-actions.checks`; without `ci`, the sync names the package that
sets it.

```scrut
$ part lonely '} & loqui.git & {' | grep -o 'loqui.ci fills it'
loqui.ci fills it
```

## hk

hk comes with its pin and its installation, and takes the project's steps.

```scrut
$ mkdir -p gate && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& { hk = loqui.git.hk, hk.hooks.pre-commit.steps.mdbook = { check = "mdbook build", fix = "mdbook fix" } }\n' >gate/gens.ncl && gens_sync gate | outcomes
   1 hk.pkl created
   2 mise.toml created
```

```scrut
$ hooks gate | jq -c '."pre-commit", .check, .fix | .steps.mdbook'
{"check":"mdbook build","fix":"mdbook fix"}
{"check":"mdbook build","fix":"mdbook fix"}
{"fix":"mdbook fix"}
```

A language package brings hk along, so its steps run without `common`.

```scrut
$ mkdir -p python && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.python\n' >python/gens.ncl && gens_sync python >/dev/null && hooks python | jq -c '."pre-commit".steps | keys' && grep '^hk' python/mise.toml
["gens","python-format","python-ruff","python-ty","tool-lock","workflows"]
hk = "2.14.0"
```

## Other packages

ruff is no part: taken as a field it brings loqui's values, and the project's settings do not reach it.

```scrut {timeout: 20s}
$ part ruff '  ruff = loqui.python.ruff,
>   ruff.line-length = 72,' >/dev/null; grep '^line-length' ruff/ruff.toml
line-length = 100
```
