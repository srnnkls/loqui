---
shell: tests/scrut/fixture
---

# Smaller packages

`hk`, `gh-settings`, `ruff`, `ty`, `clippy` and `rustfmt` each hold one tool of a larger package: its
settings, its version and its gate steps.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ take() { mkdir -p "$1" && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common %s\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n& {\n%s\n}\n' "$2" "${3:-}" >"$1/gens.ncl" && gens_sync "$1"; }
```

```scrut
$ brings() { hooks "$1" | jq -c '."pre-commit".steps | keys - ["gens","tool-lock","workflows"]' && yq -p toml -o json -I0 '.tools | del(.arbitre, .hk, .shellcheck, .uv)' "$1/mise.toml"; }
```

## ruff and ty

ruff comes without ty, and the project's settings reach it.

```scrut
$ take ruff '& loqui.ruff' '  ruff.line-length = 72,' >/dev/null && ls ruff && grep '^line-length' ruff/ruff.toml && brings ruff
LICENSE
gens.ncl
hk.pkl
mise.toml
ruff.toml
line-length = 72
["python-format","python-ruff"]
{"ruff":"0.17.6"}
```

```scrut
$ take ty '& loqui.ty' '  ty.rules.division-by-zero = "warn",' >/dev/null && ls ty && grep division ty/ty.toml && brings ty
LICENSE
gens.ncl
hk.pkl
mise.toml
ty.toml
division-by-zero = "warn"
["python-ty"]
{"ty":"0.0.107"}
```

## clippy and rustfmt

Both bring the Rust toolchain, at one version.

```scrut
$ take clippy '& loqui.clippy' '  clippy.allow-dbg-in-tests = false,' >/dev/null && ls clippy && grep allow-dbg clippy/clippy.toml && brings clippy
LICENSE
clippy.toml
gens.ncl
hk.pkl
mise.toml
allow-dbg-in-tests = false
["rust-clippy"]
{"rust":{"components":["clippy","rustfmt"],"version":"1.100.1"}}
```

```scrut
$ take rustfmt '& loqui.rustfmt' '  rustfmt.max_width = 72,' >/dev/null && ls rustfmt && grep max_width rustfmt/rustfmt.toml && brings rustfmt
LICENSE
gens.ncl
hk.pkl
mise.toml
rustfmt.toml
max_width = 72
["rust-fmt"]
{"rust":{"components":["clippy","rustfmt"],"version":"1.100.1"}}
```

```scrut
$ take toolchain '& loqui.clippy & loqui.rustfmt' '  mise.tools.rust.version = "1.99.0",' >/dev/null && brings toolchain
["rust-clippy","rust-fmt"]
{"rust":{"components":["clippy","rustfmt"],"version":"1.99.0"}}
```

## hk

`hk` alone runs the gate's own steps and the project's.

```scrut
$ mkdir -p hk && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.hk\n& { hk.hooks.pre-commit.steps.mdbook = { check = "mdbook build" } }\n' >hk/gens.ncl && gens_sync hk >/dev/null && ls hk && hooks hk | jq -c '."pre-commit".steps | keys'
gens.ncl
hk.pkl
mise.toml
["gens","mdbook","tool-lock","workflows"]
```

## gh-settings

Without `ci`, the project names the checks a merge waits for, and the sync says so until it does.

```scrut
$ take settings '& loqui.gh-settings' '  github-actions.checks = ["test"],' >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' settings/.github/settings.yml && brings settings
["test"]
[]
{"github:noirbizarre/gh-settings":"0.3.0"}
```

```scrut
$ take unnamed '& loqui.gh-settings' | grep -o 'loqui.ci fills it'
loqui.ci fills it
```

With `ci`, they are the gate's.

```scrut
$ take gated '& loqui.ci & loqui.gh-settings' >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' gated/.github/settings.yml
["gate (ubuntu-latest)","gate (macos-latest)"]
```

## Beside the package they are part of

A smaller package beside its larger one changes no file.

```scrut
$ same() { take "$1-whole" "& loqui.ci $2" "${4:-}" >/dev/null && take "$1-both" "& loqui.ci $2 $3" "${4:-}" >/dev/null && diff -r -x gens.ncl -x .gens "$1-whole" "$1-both" && ls "$1-both" | wc -l | tr -d ' '; }; same python '& loqui.python' '& loqui.ruff & loqui.ty' && same git '& loqui.git' '& loqui.hk & loqui.gh-settings'
6
4
```

```scrut
$ same rust '& loqui.rust' '& loqui.clippy & loqui.rustfmt' '  cargo.package.repository = "https://github.com/adavos/demo",'
11
```
