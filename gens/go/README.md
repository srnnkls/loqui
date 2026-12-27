# The go package

The `go` package, `gens/go/main.ncl`, writes into the project:

| File | What | Owner after the first write |
|---|---|---|
| `.golangci.yml` | golangci-lint's linters and formatters, `golangci-lint.config`, with the module path from `go.mod`, or `golangci-lint.module` in `gens.ncl` | gens |
| `mise.toml` | `[tools]` pins for Go, golangci-lint and GoReleaser, and the `test:go` task | gens, per value; the project's own entries stay beside them |
| `hk.pkl` | the Go gate steps, `go-*` in `hk.hooks` | gens, through hk |
| `.github/workflows/release-please.yml` | the release workflow | gens |
| `release-please-config.json`, `.release-please-manifest.json` | release settings and the released version | seeded, then the project's |
| `.goreleaser.yaml`, for a CLI | GoReleaser's builds and archives | seeded, then the project's |

The package keeps each tool's values under the tool's name: `golangci-lint` for `.golangci.yml`, `release-please` and `goreleaser` for the release; its pins and the `test:go` task join common's `mise`. Every value is a default: a project overrides it in `gens.ncl` with a plain field at its path, as `mise.tools.golangci-lint = "2.15.1"`. The `golangci-lint.core` settings hold in the [cores](#cores) only. A list replaces the package's, unless it extends it, as `golangci-lint.config.linters.settings.gosec.excludes = loqui.go.golangci-lint.config.linters.settings.gosec.excludes @ ["G404"]`.

mise's `go` pin, `mise.tools.go`, is the version `go.mod` asks for: its `toolchain` directive, else its `go` directive, with a bare minor version such as `go 1.27` taken as `1.27.0`. go.mod stays the one source: `go mod edit -toolchain=go1.27.2` moves the pin at the next sync, and the release jobs, which read `go.mod`, build with the same Go. A module without `go.mod` sets `mise.tools.go` in `gens.ncl`, as it sets `golangci-lint.module`; a project whose own `go = "…"` line differs resolves it as [common](../../gens/common/README.md#update-a-project) describes.

`test:go` runs the tests under the race detector, which needs cgo and a C compiler on Linux. A module that cannot have them sets the whole task, `mise.tasks."test:go" = { description = "Run the Go module's tests", run = "go test ./..." }`.

Setup, updates, hooks and CI follow [common](../../gens/common/README.md).

## Dropped errors

`errcheck` reports `n, _ := strconv.Atoi(text)`, which keeps a value that may be wrong. `_ = file.Close()` passes: it keeps nothing. A module not ready for this sets `golangci-lint.config.linters.settings.errcheck.check-blank = false`.

## Cores

`golangci-lint.packages.<directory>.core = true` marks a pure package, as [the guide](../../guides/go/README.md#4-functional-core-imperative-shell) describes it, by its directory from `go.mod`; `"."` is the package beside it:

```nickel
golangci-lint.packages = {
  parcel.core = true,
  "internal/pickup".core = true,
},
```

The `go-lint` step then holds each core, its tests aside, to `golangci-lint.core`:

| Linter | Reports |
|---|---|
| `depguard` | an import that is no other core and not on the list of standard packages that only compute |
| `forbidigo` | the clock, `time.LoadLocation`, and `fmt`'s functions that print and scan |
| `gochecknoglobals` | a variable at package level, but for sentinel errors, compiled regular expressions and embedded files |

The mark holds for one directory, not for those below it. `gens sync` refuses one on a directory without a Go package, or on a binary. No linter sees a goroutine or a function that takes an interface.

A dependency that only computes joins the list, with a `$` for the exact path:

```nickel
golangci-lint.core.linters.settings.depguard.rules.core.allow =
  loqui.go.golangci-lint.core.linters.settings.depguard.rules.core.allow @ ["github.com/shopspring/decimal$"],
```

A table that nobody changes takes `//nolint:gochecknoglobals` with the reason, or becomes a function with a `switch`.

## Go release

The `go` package releases a Go module with [release-please](https://github.com/googleapis/release-please), and its binaries with [GoReleaser](https://goreleaser.com) or [gh-extension-precompile](https://github.com/cli/gh-extension-precompile):

1. Every push to `main` runs the `release-please` job, which opens or updates a release PR with the next version and `CHANGELOG.md` from the conventional commits since the last release.
2. Merging it runs the job again: release-please pushes the `v<version>` tag and creates the GitHub Release with the changelog section as its notes.
3. When the module ships binaries, the next job of the same workflow builds them from the tag and attaches them to that release, with build provenance attestations. A tag pushed with `GITHUB_TOKEN` triggers no workflow, so the build runs where the release was created.

release-please keeps the release PR for a Go module that release-plz keeps for a Cargo workspace; GoReleaser builds and publishes but keeps no release PR, and semantic-release releases on every push without one.

`release-please.release` in `gens.ncl` names what a release builds and the version the module was last released at:

| `release-please.release` | Release |
|---|---|
| `'Library { version = "…" }` | the release PR, the tag and the GitHub Release |
| `'Cli { version = "…" }` | the same, and the `goreleaser` job: GoReleaser, at mise's `goreleaser` pin, builds Linux, macOS and Windows binaries for amd64 and arm64 into the release, per the seeded `.goreleaser.yaml` |
| `'GhExtension { version = "…" }` | the same, and the `gh-extension` job: gh-extension-precompile builds the binaries `gh extension install` and `gh extension upgrade` fetch, named `gh-<name>-<os>-<arch>` |
| `'Off` | no release workflow; a sync removes the one written before, and the seeded files stay the project's |

`version` seeds `.release-please-manifest.json`: the version of the module's latest `v*` tag, or `0.1.0` before its first, which release-please then releases as is. A sync reads no git tags, so `gens.ncl` holds it; `gens init` writes `'Library { version = "0.1.0" }`, and a module with tags sets its latest:

```nickel
& { release-please.release = 'GhExtension { version = "0.5.0" } }
```

release-please moves the manifest's version with every release; `version` only seeds it. The seeded `release-please-config.json` tags `v<version>`, groups the changelog like the rust package's, and, before 1.0.0, bumps the minor version for a breaking change. A CLI whose `main` package is not at the module root sets `main` in `.goreleaser.yaml`, as `./cmd/<name>`; the `go-release` gate step runs `goreleaser check` on it. Both jobs build with the Go version `go.mod` names.

The repository needs the git package's `.github/settings.yml` applied with `gh-settings sync`, which lets the workflow open the release PR, and, once:

| Setting | Why |
|---|---|
| optional: variable `RELEASE_APP_CLIENT_ID` (the app's client ID) and secret `RELEASE_APP_PRIVATE_KEY` of a GitHub App with contents and pull-request write | the release PR then triggers CI, which a PR opened with `GITHUB_TOKEN` does not; without it, the ruleset's required gate checks run once someone closes and reopens the PR or pushes to its branch |

A module releasing from a workflow of its own on `v*` tags drops it when it enables the release: a tag release-please pushes with `GITHUB_TOKEN` never triggers it, and one pushed with the app's token builds the binaries twice.
