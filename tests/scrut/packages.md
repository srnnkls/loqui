# The language packages beside rust

`common` is the gate every project merges; each language package adds its lint configuration,
gate module and tool pins.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ mkdir -p every && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.python & loqui.elisp & loqui.zig & loqui.bash\n& { license = { id = "MIT", holder = "Ada Vos", year = "2026" } }\n' >every/gens.ncl && gens_sync every | outcomes
   2 .config/mise/conf.d/loqui-bash.toml created
   3 .config/mise/conf.d/loqui-elisp.toml created
   3 .config/mise/conf.d/loqui-python.toml created
   1 .config/mise/conf.d/loqui.toml created
   1 .loqui/elisp/strict.el created
   1 .loqui/hk/bash.pkl created
   1 .loqui/hk/elisp.pkl created
   1 .loqui/hk/gate.pkl created
   1 .loqui/hk/python.pkl created
   1 .loqui/hk/zig.pkl created
   1 .loqui/python/ruff.toml created
   1 .loqui/zig/check.zig created
   1 .shellcheckrc created
   1 LICENSE created
   1 ruff.toml created
   1 ty.toml created
```

Whole files hold the package's files as written.

```scrut
$ cmp every/.loqui/hk/gate.pkl "$registry/common/gens/gate.pkl" && cmp every/.config/mise/conf.d/loqui.toml "$registry/common/gens/mise.toml" && cmp every/.loqui/python/ruff.toml "$registry/python/gens/ruff.toml" && cmp every/.shellcheckrc "$registry/bash/gens/shellcheckrc" && echo same
same
```

The project's `ruff.toml` is seeded: it extends the managed base and is the project's from then on.

```scrut
$ head -n 1 every/ruff.toml && printf '[lint.extend-per-file-ignores]\n"scripts/*" = ["T201"]\n' >>every/ruff.toml && gens_sync every --check && echo clean
extend = ".loqui/python/ruff.toml"
clean
```

A tool pin is a value the project overrides in `gens.ncl`.

```scrut
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.python & loqui.elisp & loqui.zig & loqui.bash\n& { license = { id = "MIT", holder = "Ada Vos", year = "2026" } }\n& { python.tools.ruff = "0.17.7" }\n' >every/gens.ncl && gens_sync every && grep '^ruff' every/.config/mise/conf.d/loqui-python.toml
.config/mise/conf.d/loqui-python.toml#tools.ruff: replaced ← python.tools.ruff @ loqui, set in gens.ncl
ruff = "0.17.7"
```

## Go

`.golangci.yml` takes the module path `go.mod` declares.

```scrut
$ mkdir -p gofact && printf 'module example.com/fact\n\ngo 1.27\n' >gofact/go.mod && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license = { id = "MIT", holder = "Ada Vos", year = "2026" } }\n' >gofact/gens.ncl && gens_sync gofact >/dev/null && grep -c 'example.com/fact' gofact/.golangci.yml
2
```

A module set in `gens.ncl` overrides it, and stands in for a missing `go.mod`.

```scrut
$ mkdir -p gomod && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license = { id = "MIT", holder = "Ada Vos", year = "2026" } }\n& { go.module = "example.com/demo" }\n' >gomod/gens.ncl && gens_sync gomod | grep golangci && grep -n 'example.com' gomod/.golangci.yml
.config/mise/conf.d/loqui-go.toml#tools.golangci-lint: created ← go.tools.golangci-lint @ loqui
.golangci.yml: created ← (import "golangci.yml" as 'Template) { module = go.module } @ loqui, set in gens.ncl
18:        - example.com/demo
66:        - example.com/demo/*
```

Without either, the sync fails and writes none of the packages' files.

```scrut
$ mkdir -p gobare && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.go\n& { license = { id = "MIT", holder = "Ada Vos", year = "2026" } }\n' >gobare/gens.ncl && gens_sync gobare | grep -o 'go.module: the project has no go.mod declaring a module; set go.module in gens.ncl' | sort -u; ls gobare
go.module: the project has no go.mod declaring a module; set go.module in gens.ncl
gens.lock
gens.ncl
```
