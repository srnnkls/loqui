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
$ take() { load "smaller/$1" "$1" && gens_sync "$1"; }
```

```scrut
$ brings() { hooks "$1" | jq -c '."pre-commit".steps | keys - ["gens","release-workflow","tool-lock","workflows"]' && yq -p toml -o json -I0 '.tools | del(.arbitre, .hk, .shellcheck, .uv)' "$1/mise.toml"; }
```

## ruff and ty

ruff comes without ty, and the project's settings reach it.

```scrut
$ take ruff >/dev/null && ls ruff && yq -p toml '.line-length' ruff/ruff.toml && brings ruff
LICENSE
gens.ncl
hk.pkl
mise.toml
ruff.toml
72
["python-format","python-ruff"]
{"ruff":"0.17.6"}
```

```scrut
$ take ty >/dev/null && ls ty && yq -p toml '.rules.division-by-zero' ty/ty.toml && brings ty
LICENSE
gens.ncl
hk.pkl
mise.toml
ty.toml
warn
["python-ty"]
{"ty":"0.0.107"}
```

## clippy and rustfmt

Both bring the Rust toolchain, at one version.

```scrut
$ take clippy >/dev/null && ls clippy && yq -p toml '.allow-dbg-in-tests' clippy/clippy.toml && brings clippy
LICENSE
clippy.toml
gens.ncl
hk.pkl
mise.toml
false
["rust-clippy"]
{"rust":{"components":["clippy","rustfmt"],"version":"1.100.1"}}
```

```scrut
$ take rustfmt >/dev/null && ls rustfmt && yq -p toml '.max_width' rustfmt/rustfmt.toml && brings rustfmt
LICENSE
gens.ncl
hk.pkl
mise.toml
rustfmt.toml
72
["rust-fmt"]
{"rust":{"components":["clippy","rustfmt"],"version":"1.100.1"}}
```

```scrut
$ take toolchain >/dev/null && brings toolchain
["rust-clippy","rust-fmt"]
{"rust":{"components":["clippy","rustfmt"],"version":"1.99.0"}}
```

## hk

`hk` alone runs the gate's own steps and the project's.

```scrut
$ take hk >/dev/null && ls hk && hooks hk | jq -c '."pre-commit".steps | keys'
gens.ncl
hk.pkl
mise.toml
["gens","mdbook","release-workflow","tool-lock","workflows"]
```

## gh-settings

Without `ci`, the project names the checks a merge waits for, and the sync says so until it does.

```scrut
$ take settings >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' settings/.github/settings.yml && brings settings
["test"]
[]
{"github:noirbizarre/gh-settings":"0.3.0"}
```

```scrut
$ take settings-unnamed | grep -o 'loqui.ci fills it'
loqui.ci fills it
```

With `ci`, they are the gate's.

```scrut
$ take settings-with-ci >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' settings-with-ci/.github/settings.yml
["gate (ubuntu-latest)","gate (macos-latest)"]
```

## Beside the package they are part of

A smaller package beside its larger one changes no file.

```scrut
$ same() { take "$1-whole" >/dev/null && take "$1-both" >/dev/null && diff -r -x gens.ncl -x .gens "$1-whole" "$1-both" && ls "$1-both" | wc -l | tr -d ' '; }; same python && same git
6
4
```

```scrut
$ same rust
11
```
