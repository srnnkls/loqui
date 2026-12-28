---
shell: tests/scrut/fixture
---

# The go package's release

`gens/go/main.ncl` releases a Go module with release-please: a workflow keeping a release PR
open, release-please's config and manifest, and, for a module shipping binaries, the job that
builds them. Here `--registry` stands this checkout in for the loqui repository.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

## The Go toolchain

The package pins Go in mise's `go`, at the version `go.mod` asks for: its `toolchain`
directive, else its `go` directive, a bare minor version taken as that minor's first release.

```scrut
$ load go/toolchain toolchain && gens_sync toolchain | grep 'tools.go:' && yq -r '.tools.go' toolchain/mise.toml
mise.toml#tools.go: created "1.27.0", loqui default
1.27.0
```

```scrut
$ load go/toolchain-directive toolchain && gens_sync toolchain && yq -r '.tools.go' toolchain/mise.toml
mise.toml#tools.go: "1.27.0" → "1.27.2", loqui default
1.27.2
```

A `go = "…"` line of the project's own that differs conflicts; `--replace` replaces it, and
`mise.tools.go` in `gens.ncl` keeps the project's version.

```scrut
$ load go/own-go own-go && (set -o pipefail; gens_sync own-go | grep 'tools.go:')
mise.toml#tools.go: conflict, "1.26.4" set outside gens; gens would write "1.27.0", loqui default; --keep keeps it, --replace replaces it
[1]
```

```scrut
$ load go/own-go-declared own-go && gens_sync own-go >/dev/null && yq -r '.tools.go' own-go/mise.toml && gens_sync own-go --check && echo clean
1.26.4
clean
```

## The lint settings

`golangci-lint.config` holds golangci-lint's settings as values. The module's path fills the two
settings that name it, and a project extends a list with `@`.

```scrut
$ load go/linted linted && gens_sync linted >/dev/null && yq -o json -I 0 '[.formatters.settings.goimports.local-prefixes, .linters.settings.wrapcheck.ignore-package-globs, .linters.settings.gosec.excludes, .linters.settings.gochecksumtype]' linted/.golangci.yml
[["example.com/linted"],["example.com/linted/*"],["G204","G304","G404"],{"default-signifies-exhaustive":false}]
```

An error that a blank identifier drops beside a value kept is reported, and `_ = file.Close()`,
which keeps nothing, is not.

```scrut
$ yq -o json -I 0 '[.linters.settings.errcheck, (.linters.exclusions.rules[] | select(.linters[0] == "errcheck"))]' linted/.golangci.yml && yq -r '.linters.enable[]' linted/.golangci.yml | grep -xE 'bodyclose|contextcheck|noctx|rowserrcheck|sqlclosecheck'
[{"check-blank":true},{"linters":["errcheck"],"source":"(^|\\{)\\s*_(, _)* =\\s"}]
bodyclose
contextcheck
noctx
rowserrcheck
sqlclosecheck
```

The tests run under the race detector.

```scrut
$ yq -r '.tasks."test:go".run' linted/mise.toml
go test -race ./...
```

## Cores

`golangci-lint.packages.<directory>.core = true` marks a pure package. The settings of
`golangci-lint.core` join the project's, bound to the files of the cores without their tests. Two
cores may import each other.

```scrut
$ load go/cored cored && gens_sync cored >/dev/null && yq -o json -I 0 '.linters.settings.depguard.rules.core | [.list-mode, .files, .allow[0], .allow[-2:]]' cored/.golangci.yml
["strict",["${base-path}/internal/parcel/*.go","${base-path}/label/*.go","!$test"],"bytes$",["example.com/cored/internal/parcel$","example.com/cored/label$"]]
```

```scrut
$ yq -o json -I 0 '.linters.enable[-3:], .linters.exclusions.rules[-2:], .linters.settings.forbidigo.forbid[0]' cored/.golangci.yml
["depguard","forbidigo","gochecknoglobals"]
[{"linters":["depguard","forbidigo","gochecknoglobals"],"path-except":"^(\\Qinternal/parcel/\\E|\\Qlabel/\\E)[^/]+\\.go$"},{"linters":["depguard","forbidigo","gochecknoglobals"],"path":"_test\\.go$"}]
{"msg":"in a core: take the time as an argument","pattern":"^time\\.(Now|Since|Until|Sleep|After|AfterFunc|Tick|NewTicker|NewTimer)$","pkg":"^time$"}
```

Without a core none of these linters runs.

```scrut
$ yq -o json -I 0 '[.linters.enable[] | select(test("depguard|forbidigo|gochecknoglobals"))], (.linters.settings | has("depguard"))' linted/.golangci.yml
[]
false
```

The project allows a core a dependency at `golangci-lint.core`, and its own `forbidigo` patterns
hold in every package, the cores included.

```scrut
$ load go/mixed mixed && gens_sync mixed >/dev/null && yq -o json -I 0 '(.linters.settings.depguard.rules.core | [.files[0], .allow[-2:]]), (.linters.settings.forbidigo.forbid | [length, .[0]]), .linters.exclusions.rules[-4:-2]' mixed/.golangci.yml
["${base-path}/*.go",["github.com/shopspring/decimal$","example.com/mixed$"]]
[5,{"pattern":"^os\\.Exit$"}]
[{"linters":["depguard","gochecknoglobals"],"path-except":"^(\\Q\\E)[^/]+\\.go$"},{"linters":["forbidigo"],"path-except":"^(\\Q\\E)[^/]+\\.go$","text":"in a core: "}]
```

A mark on a directory without a package, or on a binary, fails the sync.

```scrut
$ refused() { load "go/cored-$1" cored && gens_sync cored | grep -m1 -o 'golangci-lint.packages: .*'; }; refused unknown; refused dotted; refused binary
golangci-lint.packages: no Go package in parsel; name one by its directory from go.mod, as internal/parcel
golangci-lint.packages: no Go package in ./label; name one by its directory from go.mod, as internal/parcel
golangci-lint.packages: the core cmd builds a binary
```

## The release a module declares

`release-please.release` names what a release builds and the version it counts from; a sync never reads git
tags, so a module leaving it out fails, and `gens init` fills it.

```scrut
$ load go/unset unset && gens_sync unset
error: gens.ncl leaves values to set:
  release-please.release: What a release builds beside its tag, and the version it counts from; 'Off writes no release workflow; `gens init` fills it with 'Library { version = "0.1.0" }
[1]
```

```scrut
$ load go/started started && git -C started init -q && git -C started config user.name "Kim Oyelaran" && run gens -C "$PWD/started" init --path "$registry" common go | grep -E '^go\.release|release-please'
release-please.release = 'Library { version = "0.1.0" }: set in gens.ncl from 'Library { version = "0.1.0" }
.github/workflows/release-please.yml: created, loqui default
.release-please-manifest.json#".": created "0.1.0", set in gens.ncl:21
release-please-config.json#"$schema": created "https://raw.githubusercontent.com/goog…, loqui default
release-please-config.json#bump-minor-pre-major: created true, loqui default
release-please-config.json#changelog-sections: created [{"section": "Features", "type": "feat"…, loqui default
release-please-config.json#include-component-in-tag: created false, loqui default
release-please-config.json#initial-version: created "0.1.0", loqui default
release-please-config.json#packages.".".release-type: created "go", loqui default
```

## A library

A library's release is its tag: the workflow holds release-please's job alone.

```scrut
$ load go/library library && gens_sync library | outcomes | grep -E 'release|goreleaser'
   1 .github/workflows/release-please.yml created
   1 .release-please-manifest.json created
   6 release-please-config.json created
```

```scrut
$ cmp library/.github/workflows/release-please.yml "$registry/gens/go/release-please.yml" && test ! -e library/.goreleaser.yaml && echo same
same
```

The config and the manifest are seeded: once written, they are the module's, and release-please
moves the manifest's version with every release.

```scrut
$ cat library/.release-please-manifest.json && jq -c '{packages, "include-component-in-tag", "initial-version"}' library/release-please-config.json
{
  ".": "0.1.0"
}
{"packages":{".":{"release-type":"go"}},"include-component-in-tag":false,"initial-version":"0.1.0"}
```

```scrut
$ yq -i -o json '."." = "0.2.0"' library/.release-please-manifest.json && yq -i -o json '.packages."."."changelog-path" = "docs/CHANGELOG.md"' library/release-please-config.json && gens_sync library --check && echo clean
clean
```

## A module with tags

A module released before seeds the manifest with its latest tag's version, so release-please
counts from it.

```scrut
$ load go/tagged tagged && gens_sync tagged >/dev/null && jq -r '."."' tagged/.release-please-manifest.json
0.5.0
```

## A CLI

`'Cli` adds the `goreleaser` job, which builds the binaries into the release once release-please
created it, and seeds `.goreleaser.yaml`. The job runs GoReleaser at the package's pin.

```scrut
$ load go/cli cli && gens_sync cli | outcomes | grep -E 'release|goreleaser'
   1 .github/workflows/release-please.yml created
   6 .goreleaser.yaml created
   1 .release-please-manifest.json created
   6 release-please-config.json created
```

```scrut
$ yq -r '.jobs | keys | .[]' cli/.github/workflows/release-please.yml && yq -r '.jobs.goreleaser.if' cli/.github/workflows/release-please.yml && yq -r '.jobs.goreleaser.steps[] | select(.uses == "goreleaser/*") | .with.version' cli/.github/workflows/release-please.yml && yq -r '.tools.goreleaser' cli/mise.toml
release-please
goreleaser
needs.release-please.outputs.release_created == 'true'
v2.20.5
2.20.5
```

```scrut
$ yq -r '.version, .release.mode, .changelog.disable' cli/.goreleaser.yaml && hooks cli | jq -r '."pre-commit".steps."go-release".check'
2
keep-existing
true
goreleaser check
```

```scrut
$ yq -i '.builds[0].main = "./cmd/cli"' cli/.goreleaser.yaml && gens_sync cli --check && echo clean
clean
```

A GoReleaser pin set in `gens.ncl` moves the workflow's too.

```scrut
$ load go/cli-older-goreleaser cli && gens_sync cli && yq -r '.jobs.goreleaser.steps[] | select(.uses == "goreleaser/*") | .with.version' cli/.github/workflows/release-please.yml
.github/workflows/release-please.yml: replaced, set through the package, from values the project sets
mise.toml#tools.goreleaser: "2.20.5" → "2.20.4", set in gens.ncl:11
v2.20.4
```

## A gh extension

`'GhExtension` adds the `gh-extension` job, which builds with `cli/gh-extension-precompile` and
names the assets `gh-<name>-<os>-<arch>`, as `gh extension install` expects; it writes no
`.goreleaser.yaml`.

```scrut
$ load go/gh-demo gh-demo && gens_sync gh-demo >/dev/null && yq -r '.jobs | keys | .[]' gh-demo/.github/workflows/release-please.yml && yq -r '.jobs.gh-extension.steps[1].with.release_tag' gh-demo/.github/workflows/release-please.yml && test ! -e gh-demo/.goreleaser.yaml && echo none
release-please
gh-extension
${{ needs.release-please.outputs.tag_name }}
none
```

## Opting out

`'Off` writes no release workflow, and a sync removes the one written before; the seeded config
and manifest stay the module's.

```scrut
$ load go/library-off library && gens_sync library && ls -A library
.github/workflows/release-please.yml: removed, loqui default
.release-please-manifest.json#".": released to the project, set in gens.ncl
release-please-config.json#"$schema": released to the project, loqui default
release-please-config.json#bump-minor-pre-major: released to the project, loqui default
release-please-config.json#changelog-sections: released to the project, loqui default
release-please-config.json#include-component-in-tag: released to the project, loqui default
release-please-config.json#initial-version: released to the project, loqui default
release-please-config.json#packages.".".release-type: released to the project, loqui default
.gens
.github
.golangci.yml
.release-please-manifest.json
LICENSE
gens.ncl
go.mod
hk.pkl
mise.toml
release-please-config.json
```
