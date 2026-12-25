---
paths: "**/*.go, **/go.mod, **/go.work"
---

# New Go

Keep to the `go` version of `go.mod`, and do not raise it because the compiler is newer: `go build` passes a newer library call, `go vet` reports it. Read an API you do not know with `go doc errors.AsType` instead of refusing it.

| Since | Write | Instead of |
| --- | --- | --- |
| 1.21 | `context.WithoutCancel`, `AfterFunc`, `WithTimeoutCause` | a goroutine that waits for the context |
| 1.22 | `for i := range n` | `for i := 0; i < n; i++` |
| 1.22 | no copy: a variable the loop declares is new in each round, one assigned with `=` is shared | `v := v` |
| 1.24 | `os.OpenRoot`, `rand.Text`, `t.Chdir`, `t.Context`, `omitzero` | |
| 1.24 | `for b.Loop()`, in exactly this form | `b.N` |
| 1.24 | `strings.SplitSeq` where the parts are read once | `strings.Split` |
| 1.25 | `workers.Go(f)` on a `sync.WaitGroup` | `Add`, `go`, `Done` |
| 1.26 | `errors.AsType[*E](err)` | `errors.As` with a variable |
| 1.26 | `new(expr)` for a pointer to a value | a helper `ptr(v)` |
| 1.26 | `slog.NewMultiHandler`, `t.ArtifactDir` | |
| 1.27 | a method with type parameters, `func (b Batch) Take[T any](…)`; an interface method has none, and a generic method implements none | a free function |
| 1.27 | `encoding/json/v2` for new code | `encoding/json` |
| 1.27 | the package `uuid`: `New`, `NewV7`, `Parse`; `strings.CutLast` | a dependency |

- Do not swap an import from `encoding/json` to v2 (1.27) without a comparison. In v2 names match by case, duplicate names and invalid UTF-8 are errors, a nil slice is `[]`, map keys come unsorted without `Deterministic(true)`, `omitempty` keeps a 0, `null` empties a string, and a `time.Duration` needs `jsonv1.FormatDurationAsNano(true)`.

## `go fix`

- Preview with `go fix -diff ./...`, which exits with 1 when there is something to change. Pick an analyzer with `-any`, leave one out with `-any=false`; `-fix=any` is ignored.
- Apply it on a clean tree and commit it alone. `hk fix` runs it on the whole module.
- It covers one build configuration and skips generated files. Run it, the lints and the tests for each `GOOS` and tag that gates code, and change the generator.
- Mark an old API of your own with `//go:fix inline` while others call it.

## Iterators

- Return `iter.Seq` where the elements come from I/O or do not fit into memory, otherwise a slice. One over I/O is an `iter.Seq2[T, error]` that yields the error last.
- Say in the doc comment whether it can start again and outlive its owner.

## Several modules

- Develop them together with `go.work`, not with local `replace` lines, and leave a personal `go.work` out of git.
- `go test ./...` at the workspace's root covers the module there, or fails without one: run `go test work` (1.25), and `GOWORK=off go test ./...` in a module that is released alone.
- Without the go package, register a tool with `go get -tool path@version` and run it with `go tool name`; delete `tools.go`.
