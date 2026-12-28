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
  29 mise.toml created
  29 ruff.toml created
   1 ty.toml created
```

Whole files hold the package's files as written.

```scrut
$ head -n "$(wc -l <"$registry/gens/git/hk/gate.pkl")" every/hk.pkl | cmp - "$registry/gens/git/hk/gate.pkl" && cmp every/.shellcheckrc "$registry/gens/bash/shellcheckrc" && echo same
same
```

gens writes `hk.pkl` whole: hk's hooks, with every merged language's steps in them.

```scrut
$ hooks every | jq -r '."pre-commit".steps | keys[]'
bash-fmt
bash-shellcheck
elisp-compile
elisp-compile-alone
elisp-lint
elisp-test-lint
gens
python-format
python-ruff
python-ty
tool-lock
workflows
zig-fmt
```

`check` runs every step of `pre-commit` and its own beside them.

```scrut
$ hooks every | jq -c '(.check.steps | keys) - (."pre-commit".steps | keys), [."pre-commit".steps, .check.steps | ."python-ruff"] == [."pre-commit".steps."python-ruff", ."pre-commit".steps."python-ruff"]'
["elisp-test","python-test","zig-test"]
true
```

`fix` runs the fix of every `pre-commit` step that has one, without its check.

```scrut
$ hooks every | jq -c '.fix.steps | keys, with_entries(select(.key | startswith("bash")))'
["bash-fmt","gens","python-format","python-ruff","tool-lock","workflows","zig-fmt"]
{"bash-fmt":{"fix":"shfmt --indent 2 --case-indent --binary-next-line --simplify --write {{ files }}","types":["sh","bash"]}}
```

The project adds its own steps at `hk.hooks`; a language merged later joins them.

```scrut
$ mkdir -p gate && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, hk.hooks.pre-commit.steps.mdbook = { glob = ["docs/**"], check = "mdbook build" } }\n' >gate/gens.ncl && gens_sync gate >/dev/null && hooks gate | jq -r '."pre-commit".steps | keys[]'
gens
mdbook
tool-lock
workflows
```

```scrut
$ sed -i.bak 's/& loqui.ci$/\& loqui.ci \& loqui.bash/' gate/gens.ncl && gens_sync gate >/dev/null && hooks gate | jq -r '."pre-commit".steps | keys[]'
bash-fmt
bash-shellcheck
gens
mdbook
tool-lock
workflows
```

A hook of the project's own joins the gate's, and a hook the gate has takes the project's steps and
settings beside its own.

```scrut
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, hk.hooks.post-checkout.steps.worktreeinclude = { check = "git worktreeinclude apply --quiet" }, hk.hooks.pre-push.steps.wip = { check = "scripts/no-wip" }, hk.hooks.pre-commit.stash = "git" }\n' >gate/gens.ncl && gens_sync gate >/dev/null && hooks gate | jq -c '."post-checkout", (."pre-push".steps | keys), (."pre-commit" | del(.steps))'
{"steps":{"worktreeinclude":{"check":"git worktreeinclude apply --quiet"}}}
["gate","wip"]
{"fail_on_fix":true,"fix":true,"stage":true,"stash":"git"}
```

hk reads the hooks as they are written.

```scrut
$ (cd gate && git init -q && hk validate 2>&1 | grep -c 'is valid')
1
```

A field `hk` does not have fails the sync, `hk.layers` of earlier releases among them.

```scrut
$ mkdir -p retired && cp gate/gens.ncl retired/ && printf '& { hk.layers.docs.fast.mdbook = { check = "mdbook build" } }\n' >>retired/gens.ncl && gens_sync retired | grep 'extra field `'
       extra field `layers`
```

A test task the project drops takes its gate step with it.

```scrut
$ mkdir -p untested && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.python\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, mise.tasks."test:pytest" = {} }\n' >untested/gens.ncl && gens_sync untested >/dev/null && hooks untested | jq -c '(.check.steps | keys) - (."pre-commit".steps | keys)'
[]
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
$ printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n%b' '& { hk.mise.hooks.postinstall = "npm ci && hk install --mise" }\n' >hooked/gens.ncl && gens_sync hooked --replace | grep postinstall && gens_sync hooked --check && echo clean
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
12:      - example.com/demo
85:      - example.com/demo/*
```

Without a module, the sync fails and writes none of the packages' files.

```scrut
$ mkdir -p gobare && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.go\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, release-please.release = \047Off, mise.tools.go = "1.27.0" }\n' >gobare/gens.ncl && gens_sync gobare | grep -oE '[a-z.-]+: the project has no go.mod [^;]*; set [a-z.-]+ in gens.ncl' | sort -u; ls gobare
golangci-lint.module: the project has no go.mod declaring a module; set golangci-lint.module in gens.ncl
gens.ncl
```

## Bash

The steps take a script by its extension or by its first line.

```scrut
$ mkdir -p shell/lib && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.bash\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >shell/gens.ncl && gens_sync shell >/dev/null && git -C shell init -q && linted() { git -C shell add deploy lib && (cd shell && hk check --all --step bash-shellcheck 2>&1 | grep -oE 'SC[0-9]+ \([a-z]+\): .*|✔ bash-shellcheck' | sort -u); }
```

```scrut
$ printf '# shellcheck shell=bash\nname() { printf "%%s\\n" "${1}"; }\n' >shell/lib/name.sh && printf 'a table\n' >shell/lib/table && cat >shell/deploy <<'EOF'
> #!/usr/bin/env bash
> set -euo pipefail
> : "${DEPLOY_TOKEN:?}"
> case ${1-} in
>   start) printf '%s\n' "${DEPLYO_TOKEN}" ;;
> esac
> EOF
> linted
SC2154 (warning): DEPLYO_TOKEN is referenced but not assigned.
SC2249 (info): Consider adding a default *) case, even if it just exits with error.
```

```scrut
$ cat >shell/deploy <<'EOF'
> #!/usr/bin/env bash
> set -euo pipefail
> : "${DEPLOY_TOKEN:?}"
> case ${1-} in
>   start) printf '%s\n' "${DEPLOY_TOKEN}" ;;
>   *) exit 2 ;;
> esac
> EOF
> linted
✔ bash-shellcheck
```

The shell that `cli` writes for scrut suites is such a script, and passes.

```scrut
$ mkdir -p both && sed 's/& loqui.bash/\& loqui.bash \& loqui.cli/' shell/gens.ncl >both/gens.ncl && gens_sync both >/dev/null && (cd both && shellcheck tests/scrut/fixture) && echo clean
clean
```

## Zig

`zig fmt` reads every file but the dependencies, and the tests run in both modes, each test for at
most a minute.

```scrut
$ hooks every | jq -c '."pre-commit".steps."zig-fmt"' && yq -r '.tasks."test:zig".run[]' every/mise.toml
{"check":"zig fmt --check --exclude zig-pkg .","fix":"zig fmt --exclude zig-pkg .","glob":["**/*.zig","**/*.zon"]}
zig build test --test-timeout 60s
zig build test --test-timeout 60s --release=safe
```

## Emacs Lisp

Beside Eask's compile, every Elisp file, the tests included, compiles in an Emacs of its own, and
the test files pass the linters that need no package header.

```scrut
$ hooks every | jq -c '."pre-commit".steps | (."elisp-compile-alone" | [.glob, .exclude, (.check | [scan("xargs -0 -n 1 -P 4 emacs -Q --batch|byte-compile-error-on-warn t|load-prefer-newer t|-f batch-byte-compile$")])]), ."elisp-test-lint".check'
[["**/*.el"],["**/.dir-locals.el"],["xargs -0 -n 1 -P 4 emacs -Q --batch","byte-compile-error-on-warn t","load-prefer-newer t","-f batch-byte-compile"]]
"eask lint declare --strict {{ files }} && eask lint regexps --strict {{ files }}"
```

Eask's compile never returns on some errors that the other compile reports, so it waits for that one.
The tests load no bytecode of an earlier source, and both tasks have a time limit.

```scrut
$ hooks every | jq -c '."pre-commit".steps."elisp-compile" | [.check, .depends]'
["mise run compile:eask","elisp-compile-alone"]
```

```scrut
$ yq -o json -I 0 '.tasks | [."compile:eask", ."test:eask"] | map([.run, .timeout])' every/mise.toml
[["eask compile --clean --strict","5m"],[["eask clean elc","eask run script test"],"10m"]]
```

## The CI workflow

The `ci` package writes the workflow that runs the gate; a project overrides a value of it in
`gens.ncl`, as the operating systems the gate runs on.

```scrut
$ printf '& { github-actions.workflow.jobs.gate.strategy.matrix.os = ["ubuntu-latest"] }\n' >>gate/gens.ncl && gens_sync gate | grep strategy && yq -o json -I0 '.jobs.gate.strategy.matrix' gate/.github/workflows/ci.yml
.github/workflows/ci.yml#jobs.gate.strategy: {"fail-fast": false, "matrix": {"os": [… → {"fail-fast": false, "matrix": {"os": […, set through the package, from values the project sets
{"os":["ubuntu-latest"]}
```

mise pins no gens: before the gate, the job installs globally the oldest gens the project and loqui allow, `gens.min_version`.

```scrut
$ yq -o json -I0 '[.jobs.gate.steps[].run | select(.)]' gate/.github/workflows/ci.yml && grep -c 'srnnkls/gens' gate/mise.toml
["MISE_LOCKED=0 mise use -g github:srnnkls/gens@0.5.0","hk check --all"]
0
[1]
```

common alone writes no workflow.

```scrut
$ mkdir -p bare && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >bare/gens.ncl && gens_sync bare >/dev/null && test ! -e bare/.github && echo none
none
```

## Names

A package keeps each setting under the tool it configures. Only a package that is itself one tool
holds a field of its own name.

```scrut
$ load packages/names names && gens_sync names >/dev/null && jq -c '."named-after-themselves"' names/names.json
["clippy","gh-settings","hk","ruff","rustfmt","ty"]
```
