---
shell: tests/scrut/fixture
---

# Parts of a package

`hk`, `gh-settings`, `github-actions`, `satz`, `henia`, `fas` and `lychee` are parts:
a project takes one as a field, without the rest of its package, and its own settings still reach it.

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

## satz, henia, fas and lychee

`satz` lints the reading paths its input names, with the project's own limit; it brings no henia and
sets up no harness.

```scrut
$ part form '  satz = loqui.agents.satz & { inputs = { reading-paths.deploy = ["skills/deploy/**/*.md"], exclude = [] } },
>   satz.lint.config.over-budget.max-page."SKILL.md" = 900,
>   hk = loqui.git.hk & { hooks = satz.hk.hooks },' | outcomes | grep -E 'satz|henia|fas' && yq -p toml -o json -I0 '.lint.config."over-budget"' form/satz.toml && hooks form | jq -c '."pre-commit".steps | keys' && grep -E 'satz|henia|fas' form/mise.toml
   1 .satz/lint/agents.md created
   6 satz.toml created
{"max-page":{".md":600,"SKILL.md":900}}
["gens","satz-deploy","satz-rules","tool-lock","workflows"]
"github:srnnkls/satz" = "0.3.1"
```

`henia` checks links and metadata, and installs nothing while its input names no hook.

```scrut
$ part links '  henia = loqui.agents.henia & { inputs = { pages = ["skills/**/*.md"], hooks = {} } },
>   henia.lint.disable = loqui.agents.henia.lint.disable @ ["unprovided-slot"],
>   hk = loqui.git.hk & { hooks = henia.hk.hooks },' >/dev/null && yq -p toml -o json -I0 '.' links/henia.toml && hooks links | jq -c '[."pre-commit".steps | keys, has("post-checkout")]'
{"lint":{"disable":["duplicate-content","duplicate-heading","unprovided-slot"]}}
[["gens","henia","tool-lock","workflows"],false]
```

`fas` writes its rules for the harnesses its input names, with the project's own path in them.

```scrut
$ part rules '  fas = loqui.agents.fas & { inputs.harnesses = ["claude"] },
>   fas.managed = loqui.agents.fas.managed @ ["ty.toml"],' >/dev/null && grep -o 'ty.\.toml' rules/.fas/rules/loqui/loqui.cue && grep -E 'satz|henia|fas' rules/mise.toml
ty\.toml
"github:srnnkls/fas" = "0.1.0-alpha.15"
```

`lychee` checks the web links of the pages the project names, with its own links to skip.

```scrut
$ part web '  lychee = loqui.agents.lychee,
>   lychee = { pages = ["**/*.md"], config.exclude = ["^https://example\\.com/"] },' | outcomes | grep -E 'links|lychee' && yq -p toml -o json -I0 '.exclude' web/lychee.toml && grep -E 'satz|henia|fas|lychee' web/mise.toml
   9 .github/workflows/links.yml created
   5 lychee.toml created
["^https://example\\.com/"]
run = "git ls-files -- ':(glob)**/*.md' | lychee --no-progress --files-from -"
lychee = "0.24.2"
```

## Other packages

ruff is no part: taken as a field it brings loqui's values, and the project's settings do not reach it.

```scrut {timeout: 20s}
$ part ruff '  ruff = loqui.python.ruff,
>   ruff.line-length = 72,' >/dev/null; grep '^line-length' ruff/ruff.toml
line-length = 100
```
