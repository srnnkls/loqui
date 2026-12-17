---
shell: tests/scrut/fixture
---

# The language packages beside rust

`common` is the gate every project merges; each language package adds its lint configuration,
gate module and tool pins.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ mkdir -p every && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.python & loqui.elisp & loqui.zig & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >every/gens.ncl && gens_sync every | outcomes
  11 .github/workflows/ci.yml created
   1 .shellcheckrc created
   1 LICENSE created
   1 hk.pkl created
  25 mise.toml created
  17 ruff.toml created
   1 ty.toml created
```

Whole files hold the package's files as written.

```scrut
$ head -n "$(wc -l <"$registry/gens/common/gate.pkl")" every/hk.pkl | cmp - "$registry/gens/common/gate.pkl" && cmp every/.shellcheckrc "$registry/gens/bash/shellcheckrc" && echo same
same
```

gens writes `hk.pkl` whole: the gate, then every merged language's gate steps as data.

```scrut
$ layers every | jq -r '.fast | keys[]'
bash-fmt
bash-shellcheck
elisp-compile
elisp-lint
python-format
python-ruff
python-ty
zig-fmt
```

A fixer joins `fixers` for every fast step with a fix, without its check.

```scrut
$ layers every | jq -c '.fixers | with_entries(select(.key | startswith("bash")))'
{"bash-fmt":{"fix":"shfmt --indent 2 --case-indent --binary-next-line --simplify --write {{ files }}","glob":["**/*.sh","**/*.bash"]}}
```

The project adds its own steps under a name of its own in `hk.layers`; a language merged later
joins them.

```scrut
$ mkdir -p gate && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, hk.layers.docs.fast.mdbook = { glob = ["docs/**"], check = "mdbook build" } }\n' >gate/gens.ncl && gens_sync gate >/dev/null && layers gate | jq -r '.fast | keys[]'
mdbook
```

```scrut
$ sed -i.bak 's/& loqui.ci$/\& loqui.ci \& loqui.bash/' gate/gens.ncl && gens_sync gate >/dev/null && layers gate | jq -r '.fast | keys[]'
bash-fmt
bash-shellcheck
mdbook
```

A hook of the project's own joins the gate's hooks from `hk.hooks`.

```scrut
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, hk.hooks.post-checkout.steps.worktreeinclude = { check = "git worktreeinclude apply --quiet" } }\n' >gate/gens.ncl && gens_sync gate >/dev/null && layers gate | jq -c '.hooks'
{"post-checkout":{"steps":{"worktreeinclude":{"check":"git worktreeinclude apply --quiet"}}}}
```

A test task the project drops takes its gate step with it.

```scrut
$ mkdir -p untested && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.python\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, mise.tasks."test:pytest" = {} }\n' >untested/gens.ncl && gens_sync untested >/dev/null && layers untested | jq -c '.heavy'
{}
```

gens writes the base into `ruff.toml` value by value; the project's own entries stay beside them.

```scrut
$ grep '^select' every/ruff.toml && printf '[lint.extend-per-file-ignores]\n"scripts/*" = ["T201"]\n' >>every/ruff.toml && gens_sync every --check && echo clean
select = ["ALL"]
clean
```

A tool pin is a value the project overrides in `gens.ncl`.

```scrut
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.python & loqui.elisp & loqui.zig & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n& { mise.tools.ruff = "0.17.7" }\n' >every/gens.ncl && gens_sync every && grep '^ruff' every/mise.toml
mise.toml#tools.ruff: "0.17.6" → "0.17.7", set in gens.ncl:5
ruff = "0.17.7"
```

## The project's mise.toml

The packages write their pins, tasks and settings into the project's `mise.toml`, value by
value; the project's own entries stay beside them.

```scrut
$ mkdir -p own && printf '[tools]\nrust = "1.98.1"\n\n[tasks.build]\nrun = "cargo build"\n' >own/mise.toml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n%b' '' >own/gens.ncl && gens_sync own >/dev/null && grep -E '^(\[|rust|shfmt|run = "cargo)' own/mise.toml
[tools]
rust = "1.98.1"
shfmt = "3.14.1"
[tasks.build]
run = "cargo build"
[tasks."loqui:gens"]
[tasks.test]
[hooks]
[settings]
```

A `postinstall` hook of the project's own conflicts with the gate's, and `gens.ncl` resolves it.

```scrut
$ mkdir -p hooked && printf '[hooks]\npostinstall = "npm ci"\n' >hooked/mise.toml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n%b' '' >hooked/gens.ncl && (set -o pipefail; gens_sync hooked | grep -v created)
mise.toml#hooks.postinstall: conflict, "npm ci" set outside gens; gens would write "hk install --mise", loqui default; --keep keeps it, --replace replaces it
[1]
```

```scrut
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n%b' '& { mise.hooks.postinstall = "npm ci && hk install --mise" }\n' >hooked/gens.ncl && gens_sync hooked --replace | grep postinstall && gens_sync hooked --check && echo clean
mise.toml#hooks.postinstall: "npm ci" → "npm ci && hk install --mise", set in gens.ncl:5
clean
```

## Test tasks

`mise run test` runs every `test:*` task: each language package's runner and the project's own
suites.

```scrut
$ mkdir -p suites && printf '[tasks."test:smoke"]\nrun = "./smoke.sh"\n' >suites/mise.toml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.go & loqui.python\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, golangci-lint.module = "example.com/suites", mise.tools.go = "1.27.0", release-please.release = \047Off }\n' >suites/gens.ncl && gens_sync suites >/dev/null && MISE_TRUSTED_CONFIG_PATHS="$PWD/suites" mise -C suites tasks deps test
test
├── test:smoke
├── test:pytest
└── test:go
```

An empty record drops a package's runner.

```scrut
$ printf '& { mise.tasks."test:pytest" = {} }\n' >>suites/gens.ncl && gens_sync suites | grep pytest && MISE_TRUSTED_CONFIG_PATHS="$PWD/suites" mise -C suites tasks deps test
mise.toml#tasks."test:pytest".description: removed "Run the pytest suite", set in gens.ncl
mise.toml#tasks."test:pytest".run: removed "uv run pytest", set in gens.ncl
test
├── test:smoke
└── test:go
```

## Go

`.golangci.yml` takes the module path `go.mod` declares.

```scrut
$ mkdir -p gofact && printf 'module example.com/fact\n\ngo 1.27\n' >gofact/go.mod && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.go\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, release-please.release = \047Off }\n' >gofact/gens.ncl && gens_sync gofact >/dev/null && grep -c 'example.com/fact' gofact/.golangci.yml
2
```

A module set in `gens.ncl` overrides it, and, with `mise.tools.go`, stands in for a missing `go.mod`.

```scrut
$ mkdir -p gomod && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.go\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, release-please.release = \047Off }\n& { golangci-lint.module = "example.com/demo", mise.tools.go = "1.27.0" }\n' >gomod/gens.ncl && gens_sync gomod | grep -E '^\.golangci\.yml|golangci-lint:' && grep -n 'example.com' gomod/.golangci.yml
.golangci.yml: created, set through the package, from values the project sets
mise.toml#tools.golangci-lint: created "2.15.0", set through the package, from values the project sets
18:        - example.com/demo
66:        - example.com/demo/*
```

Without either, the sync fails and writes none of the packages' files.

```scrut
$ mkdir -p gobare && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.go\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, release-please.release = \047Off }\n' >gobare/gens.ncl && gens_sync gobare | grep -oE '[a-z.-]+: the project has no go.mod [^;]*; set [a-z.-]+ in gens.ncl' | sort -u; ls gobare
golangci-lint.module: the project has no go.mod declaring a module; set golangci-lint.module in gens.ncl
gens.lock
gens.ncl
```

## The CI workflow

The `ci` package writes the workflow that runs the gate; a project overrides a value of it in
`gens.ncl`, as the operating systems the gate runs on.

```scrut
$ printf '& { github-actions.workflow.jobs.gate.strategy.matrix.os = ["ubuntu-latest"] }\n' >>gate/gens.ncl && gens_sync gate | grep strategy && yq -o json -I0 '.jobs.gate.strategy.matrix' gate/.github/workflows/ci.yml
.github/workflows/ci.yml#jobs.gate.strategy: {"fail-fast": false, "matrix": {"os": [… → {"fail-fast": false, "matrix": {"os": […, set through the package, from values the project sets
{"os":["ubuntu-latest"]}
```

mise pins no gens: before the gate, the job runs `loqui:gens`, which installs gens globally at the
release `gens.lock` pins for the gens registry.

```scrut
$ yq -o json -I0 '[.jobs.gate.steps[].run | select(.)]' gate/.github/workflows/ci.yml && grep -c 'srnnkls/gens' gate/mise.toml
["mise run loqui:gens","hk check --all"]
1
```

```scrut
$ yq -p toml '.tasks."loqui:gens".run' gate/mise.toml | sed 's/^MISE_LOCKED=0 mise use -g/echo/' >loqui-gens.sh && mkdir -p older newer && printf '#!/bin/sh\necho gens 0.0.9\n' >older/gens && printf '#!/bin/sh\necho gens 9.0.0\n' >newer/gens && chmod +x older/gens newer/gens && echo ready
ready
```

It installs gens where `PATH` has none, or an older one.

```scrut
$ (PATH="$PWD/older:$PATH" && cd gate && sh ../loqui-gens.sh)
github:srnnkls/gens@\d+\.\d+\.\d+ (regex)
```

A newer gens reads an older project, so the task leaves one in place.

```scrut
$ (PATH="$PWD/newer:$PATH" && cd gate && sh ../loqui-gens.sh) && echo kept
kept
```

common alone writes no workflow.

```scrut
$ mkdir -p bare && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >bare/gens.ncl && gens_sync bare >/dev/null && test ! -e bare/.github && echo none
none
```
