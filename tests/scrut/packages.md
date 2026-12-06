# The language packages beside rust

`common` is the gate every project merges; each language package adds its lint configuration,
gate module and tool pins.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ mkdir -p every && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.python & loqui.elisp & loqui.zig & loqui.bash\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n' >every/gens.ncl && gens_sync every | outcomes
   9 .github/workflows/ci.yml created
   1 .loqui/check-pins.py created
   1 .loqui/elisp/strict.el created
   1 .loqui/hk/bash.pkl created
   1 .loqui/hk/elisp.pkl created
   1 .loqui/hk/gate.pkl created
   1 .loqui/hk/languages.pkl created
   1 .loqui/hk/python.pkl created
   1 .loqui/hk/zig.pkl created
   1 .loqui/python/ruff.toml created
   1 .loqui/replay-ci.sh created
   1 .loqui/zig/check.zig created
   1 .shellcheckrc created
   1 LICENSE created
   1 hk.pkl created
  33 mise.toml created
   1 ruff.toml created
   1 ty.toml created
```

Whole files hold the package's files as written.

```scrut
$ cmp every/.loqui/hk/gate.pkl "$registry/common/gens/gate.pkl" && cmp every/.loqui/python/ruff.toml "$registry/python/gens/ruff.toml" && cmp every/.shellcheckrc "$registry/bash/gens/shellcheckrc" && echo same
same
```

`.loqui/hk/languages.pkl` gathers the gate steps of every merged language; the seeded `hk.pkl`
hands them to the gate.

```scrut
$ cat every/.loqui/hk/languages.pkl && cmp every/hk.pkl "$registry/common/gens/project-hk.pkl" && echo same
import "package://github.com/jdx/hk/releases/download/v2.14.0/hk@2.14.0#/Config.pkl"
import "bash.pkl"
import "elisp.pkl"
import "python.pkl"
import "zig.pkl"

fast: Mapping<String, Config.Step> = new { ...bash.fast; ...elisp.fast; ...python.fast; ...zig.fast }
heavy: Mapping<String, Config.Step> = new { ...bash.heavy; ...elisp.heavy; ...python.heavy; ...zig.heavy }
fixers: Mapping<String, Config.Step> = new { ...bash.fixers; ...elisp.fixers; ...python.fixers; ...zig.fixers }
same
```

A language merged later joins `languages.pkl`; the project's own steps in `hk.pkl` stay.

```scrut
$ mkdir -p gate && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n' >gate/gens.ncl && gens_sync gate >/dev/null && tail -n 3 gate/.loqui/hk/languages.pkl
fast: Mapping<String, Config.Step> = new {  }
heavy: Mapping<String, Config.Step> = new {  }
fixers: Mapping<String, Config.Step> = new {  }
```

```scrut
$ echo '// mine' >>gate/hk.pkl && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.bash\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n' >gate/gens.ncl && gens_sync gate | grep hk && tail -n 1 gate/hk.pkl
.loqui/hk/bash.pkl: created ← bash.hk @ loqui
.loqui/hk/languages.pkl: replaced ← hk.outputs.".loqui/hk/languages.pkl" @ loqui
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
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.python & loqui.elisp & loqui.zig & loqui.bash\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n& { python.tools.ruff = "0.17.7" }\n' >every/gens.ncl && gens_sync every && grep '^ruff' every/mise.toml
mise.toml#tools.ruff: replaced ← python.tools.ruff @ loqui, set in gens.ncl
ruff = "0.17.7"
```

## The project's mise.toml

The packages write their pins, tasks and settings into the project's `mise.toml`, value by
value; the project's own entries stay beside them.

```scrut
$ mkdir -p own && printf '[tools]\nrust = "1.98.1"\n\n[tasks.build]\nrun = "cargo build"\n' >own/mise.toml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.bash\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n%b' '' >own/gens.ncl && gens_sync own >/dev/null && grep -E '^(\[|rust|shfmt|run = "cargo)' own/mise.toml
[tools]
rust = "1.98.1"
shfmt = "3.14.1"
[tasks.build]
run = "cargo build"
[tasks."loqui:check"]
[tasks."loqui:check-pins"]
[tasks."loqui:ci"]
[tasks."loqui:fix"]
[tasks."loqui:update"]
[tasks."loqui:verify"]
[tasks.test]
[hooks]
[settings]
```

A `postinstall` hook of the project's own conflicts with the gate's, and `gens.ncl` resolves it.

```scrut
$ mkdir -p hooked && printf '[hooks]\npostinstall = "npm ci"\n' >hooked/mise.toml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.bash\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n%b' '' >hooked/gens.ncl && (set -o pipefail; gens_sync hooked | grep -v created)
mise.toml#hooks.postinstall: conflict, set outside gens; --adopt takes it over ← common.mise.hooks.postinstall @ loqui
[1]
```

```scrut
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.bash\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n%b' '& { common.mise.hooks.postinstall = "npm ci && hk install --mise" }\n' >hooked/gens.ncl && gens_sync hooked --adopt | grep postinstall && gens_sync hooked --check && echo clean
mise.toml#hooks.postinstall: replaced ← common.mise.hooks.postinstall @ loqui, set in gens.ncl
clean
```

## Test tasks

`mise run test` runs every `test:*` task: each language package's runner and the project's own
suites.

```scrut
$ mkdir -p suites && printf '[tasks."test:smoke"]\nrun = "./smoke.sh"\n' >suites/mise.toml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go & loqui.python\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" }, go.module = "example.com/suites" }\n' >suites/gens.ncl && gens_sync suites >/dev/null && MISE_TRUSTED_CONFIG_PATHS="$PWD/suites" mise -C suites tasks deps test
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
$ mkdir -p gofact && printf 'module example.com/fact\n\ngo 1.27\n' >gofact/go.mod && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n' >gofact/gens.ncl && gens_sync gofact >/dev/null && grep -c 'example.com/fact' gofact/.golangci.yml
2
```

A module set in `gens.ncl` overrides it, and stands in for a missing `go.mod`.

```scrut
$ mkdir -p gomod && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n& { go.module = "example.com/demo" }\n' >gomod/gens.ncl && gens_sync gomod | grep golangci && grep -n 'example.com' gomod/.golangci.yml
.golangci.yml: created ← go.outputs.".golangci.yml" @ loqui, set in gens.ncl
mise.toml#tools.golangci-lint: created ← go.tools.golangci-lint @ loqui
18:        - example.com/demo
66:        - example.com/demo/*
```

Without either, the sync fails and writes none of the packages' files.

```scrut
$ mkdir -p gobare && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n' >gobare/gens.ncl && gens_sync gobare | grep -o 'go.module: the project has no go.mod declaring a module; set go.module in gens.ncl' | sort -u; ls gobare
go.module: the project has no go.mod declaring a module; set go.module in gens.ncl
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
