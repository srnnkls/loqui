# The language packages beside rust

`common` is the gate every project merges; each language package adds its lint configuration,
gate module and tool pins.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ mkdir -p every && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.python & loqui.elisp & loqui.zig & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >every/gens.ncl && gens_sync every | outcomes
   9 .github/workflows/ci.yml created
   1 .loqui/check-pins.py created
   1 .loqui/elisp/strict.el created
   1 .loqui/hk/gate.pkl created
   1 .loqui/hk/languages.pkl created
  10 .loqui/hk/layers/bash.json created
   9 .loqui/hk/layers/elisp.json created
  44 .loqui/hk/layers/python.json created
  13 .loqui/hk/layers/zig.json created
   1 .loqui/python/ruff.toml created
   1 .loqui/zig/check.zig created
   1 .shellcheckrc created
   1 LICENSE created
   1 hk.pkl created
  36 mise.toml created
   1 ruff.toml created
   1 ty.toml created
```

Whole files hold the package's files as written.

```scrut
$ cmp every/.loqui/hk/gate.pkl "$registry/common/gens/gate.pkl" && cmp every/.loqui/python/ruff.toml "$registry/python/gens/ruff.toml" && cmp every/.shellcheckrc "$registry/bash/gens/shellcheckrc" && echo same
same
```

Each merged language writes its gate steps as data to `.loqui/hk/layers/<language>.json`;
`.loqui/hk/languages.pkl` reads every layer, and the seeded `hk.pkl` hands them to the gate.

```scrut
$ ls every/.loqui/hk/layers && cmp every/.loqui/hk/languages.pkl "$registry/common/gens/languages.pkl" && cmp every/hk.pkl "$registry/common/gens/project-hk.pkl" && echo same
bash.json
elisp.json
python.json
zig.json
same
```

A fixer joins `fixers` for every fast step with a fix, without its check.

```scrut
$ jq -c '.fixers' every/.loqui/hk/layers/bash.json
{"bash-fmt":{"fix":"shfmt --indent 2 --case-indent --binary-next-line --simplify --write {{ files }}","glob":["**/*.sh","**/*.bash"]}}
```

A language merged later adds its layer; the project's own steps in `hk.pkl` stay.

```scrut
$ mkdir -p gate && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >gate/gens.ncl && gens_sync gate >/dev/null && ls gate/.loqui/hk
gate.pkl
languages.pkl
```

```scrut
$ echo '// mine' >>gate/hk.pkl && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >gate/gens.ncl && gens_sync gate >/dev/null && ls gate/.loqui/hk/layers && tail -n 1 gate/hk.pkl
bash.json
// mine
```

The project's `ruff.toml` is seeded: it extends the managed base and is the project's from then on.

```scrut
$ head -n 1 every/ruff.toml && printf '[lint.extend-per-file-ignores]\n"scripts/*" = ["T201"]\n' >>every/ruff.toml && gens_sync every --check && echo clean
extend = ".loqui/python/ruff.toml"
clean
```

A tool pin is a value the project overrides in `gens.ncl`.

```scrut
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.python & loqui.elisp & loqui.zig & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n& { python.tools.ruff = "0.17.7" }\n' >every/gens.ncl && gens_sync every && grep '^ruff' every/mise.toml
mise.toml#tools.ruff: replaced ← python.tools.ruff @ loqui, set in gens.ncl
ruff = "0.17.7"
```

## The project's mise.toml

The packages write their pins, tasks and settings into the project's `mise.toml`, value by
value; the project's own entries stay beside them.

```scrut
$ mkdir -p own && printf '[tools]\nrust = "1.98.1"\n\n[tasks.build]\nrun = "cargo build"\n' >own/mise.toml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n%b' '' >own/gens.ncl && gens_sync own >/dev/null && grep -E '^(\[|rust|shfmt|run = "cargo)' own/mise.toml
[tools]
rust = "1.98.1"
shfmt = "3.14.1"
[tasks.build]
run = "cargo build"
[tasks."loqui:check"]
[tasks."loqui:check-pins"]
[tasks."loqui:ci"]
[tasks."loqui:fix"]
[tasks."loqui:gens"]
[tasks."loqui:update"]
[tasks."loqui:verify"]
[tasks.test]
[hooks]
[settings]
```

A `postinstall` hook of the project's own conflicts with the gate's, and `gens.ncl` resolves it.

```scrut
$ mkdir -p hooked && printf '[hooks]\npostinstall = "npm ci"\n' >hooked/mise.toml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n%b' '' >hooked/gens.ncl && (set -o pipefail; gens_sync hooked | grep -v created)
mise.toml#hooks.postinstall: conflict, set outside gens; --adopt takes it over ← common.mise.hooks.postinstall @ loqui
[1]
```

```scrut
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n%b' '& { common.mise.hooks.postinstall = "npm ci && hk install --mise" }\n' >hooked/gens.ncl && gens_sync hooked --adopt | grep postinstall && gens_sync hooked --check && echo clean
mise.toml#hooks.postinstall: replaced ← common.mise.hooks.postinstall @ loqui, set in gens.ncl
clean
```

## Test tasks

`mise run test` runs every `test:*` task: each language package's runner and the project's own
suites.

```scrut
$ mkdir -p suites && printf '[tasks."test:smoke"]\nrun = "./smoke.sh"\n' >suites/mise.toml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go & loqui.python\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, go.module = "example.com/suites", go.tools.go = "1.27.0", go.release = \047Off }\n' >suites/gens.ncl && gens_sync suites >/dev/null && MISE_TRUSTED_CONFIG_PATHS="$PWD/suites" mise -C suites tasks deps test
test
├── test:smoke
├── test:pytest
└── test:go
```

An empty record drops a package's runner.

```scrut
$ printf '& { python.tasks = {} }\n' >>suites/gens.ncl && gens_sync suites | grep pytest && MISE_TRUSTED_CONFIG_PATHS="$PWD/suites" mise -C suites tasks deps test
mise.toml#tasks."test:pytest".description: removed ← python.tasks."test:pytest".description @ loqui
mise.toml#tasks."test:pytest".run: removed ← python.tasks."test:pytest".run @ loqui
test
├── test:smoke
└── test:go
```

## Go

`.golangci.yml` takes the module path `go.mod` declares.

```scrut
$ mkdir -p gofact && printf 'module example.com/fact\n\ngo 1.27\n' >gofact/go.mod && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, go.release = \047Off }\n' >gofact/gens.ncl && gens_sync gofact >/dev/null && grep -c 'example.com/fact' gofact/.golangci.yml
2
```

A module set in `gens.ncl` overrides it, and, with `go.tools.go`, stands in for a missing `go.mod`.

```scrut
$ mkdir -p gomod && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, go.release = \047Off }\n& { go.module = "example.com/demo", go.tools.go = "1.27.0" }\n' >gomod/gens.ncl && gens_sync gomod | grep -E '^\.golangci\.yml|golangci-lint:' && grep -n 'example.com' gomod/.golangci.yml
.golangci.yml: created ← go.outputs.".golangci.yml" @ loqui, set in gens.ncl
mise.toml#tools.golangci-lint: created ← go.tools.golangci-lint @ loqui, set in gens.ncl
18:        - example.com/demo
66:        - example.com/demo/*
```

Without either, the sync fails and writes none of the packages' files.

```scrut
$ mkdir -p gobare && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, go.release = \047Off }\n' >gobare/gens.ncl && gens_sync gobare | grep -oE 'go\.[a-z.]+: the project has no go.mod [^;]*; set [a-z.]+ in gens.ncl' | sort -u; ls gobare
go.tools.go: the project has no go.mod with a go or toolchain directive; set go.tools.go in gens.ncl
gens.lock
gens.ncl
```

## The CI workflow

common's `ci` package writes the workflow every project runs; a project overrides a value of it
in `gens.ncl`, as the operating systems the gate runs on.

```scrut
$ printf '& { ci.workflow.jobs.gate.strategy.matrix.os = ["ubuntu-latest"] }\n' >>gate/gens.ncl && gens_sync gate | grep strategy | sed 's/ ← .*//' && yq -o json -I0 '.jobs.gate.strategy.matrix' gate/.github/workflows/ci.yml
.github/workflows/ci.yml#jobs.gate.strategy: replaced
{"os":["ubuntu-latest"]}
```

mise pins no gens: before the gate, the job runs `loqui:gens`, which installs gens globally at the
release `gens.lock` pins for the gens registry.

```scrut
$ yq -o json -I0 '[.jobs.gate.steps[].run | select(.)]' gate/.github/workflows/ci.yml && grep -c 'srnnkls/gens' gate/mise.toml && yq -p toml '.tasks."loqui:gens".run' gate/mise.toml | sed 's/^mise use -g/echo/' | (cd gate && sh)
["mise run loqui:gens","mise run loqui:check"]
1
github:srnnkls/gens@\d+\.\d+\.\d+ (regex)
```
