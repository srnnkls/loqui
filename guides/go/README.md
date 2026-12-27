---
paths: "**/*.go, **/go.mod, **/go.work"
---

# Go Style Guide

Put the four rules before everything else here, before the style of existing code and convenience. They hold for the code the task touches; name what breaks them elsewhere and leave it. Where one does not seem to fit, decide yourself, stay as close to it as the case allows, and say so in your report.

Read [concurrency](concurrency.md) before code that starts goroutines, waits, or serves requests, and [versions](modernization.md) before you use an API newer than 1.23, return an iterator, or work on several modules. Check with `hk check --all`; without the go package with `golangci-lint run`, `go vet ./...` and `go test -race ./...`. The examples leave out the doc comments the gate asks for.

## 1. Model the domain in types and functions

- Give each concept a defined type in the domain's words, `type Cents int64`, not `int64` and not the alias `type Cents = int64`. Hide the value in an unexported field only where a parser refuses something: `type Title string` is enough where every text is legal.
- Give each feature that decides something a package of its own, its core. Features that work on the same states share one. Code that only passes data on has none.

## 2. Make illegal states unrepresentable

- Write one struct per state with exactly the data that state has, not a status field beside pointers that are set together. What every state has stands once beside it, `type Parcel struct { ID ParcelID; State State }`. A transition is a method with a value receiver that returns the next state's type: `func (s Stored) Collect(code PickupCode) (Opening, error)`.
- Go moves nothing. Check the error first, then store the result in the old state's place, `parcels[id] = opening`: `parcels[id], err = stored.Collect(code)` stores the zero value when it is refused, and the parcel is gone. The caller still holds the refused state, so an error carries one only when the refusal changed it.
- Where one operation may only follow another, let the second take a proof: a struct with unexported fields that only the first returns.
- Anyone can build the zero value of a proof. Let the core's method that acts on one refuse it, `if o == (Opening{})`. Check no other parsed value for it. Begin constants with `iota + 1`, so that 0 is no variant.
- Write a closed set of names as a defined type with constants, and one of two or more variants with data as an interface with an unexported method. Put `//sumtype:decl` alone on the line above `type (`, with this one type and its doc comment inside: without it no lint checks the switches.
- Handle every variant in a `switch` without a `default` where a new one would need a decision; in a type switch a `default` that returns, `s.(Circle)` with `ok` and `==` hide it. After the `switch` handle what the types cannot rule out, `Kind(7)` or a nil interface, with an error. Where every variant has an answer, make it a method of the interface, `interface{ state(); Rank() int }`: the compiler asks a new variant for it, and no error is needed.
- Implement a variant's methods on the value, and store values: `&Circle{}` matches no `case Circle`, and no lint reports it.
- Fill every field of a struct literal of your own, but for the empty `T{}` beside an error. One added later is zero without a word.
- Use a pointer for one value that may be missing; two that are nil together are two states, so two types.
- Write two modes as constants of a type, not as a `bool` argument.
- Keep fields exported while every combination is legal. Hide them once one constrains another: only code of its package can then build it past the parser.
- Prefer `struct { First Shelf; Rest []Shelf }` to a slice that was checked. Store no fact twice.

```go
type PickupCode struct{ digits string }

type Stored struct {
	Tracking TrackingNumber
	Code     PickupCode
}

// Opening proves that the code has matched.
type Opening struct{ stored Stored }

type WrongCodeError struct{ Tracking TrackingNumber }

func (*WrongCodeError) Error() string { return "wrong pickup code" }

func (s Stored) Collect(presented PickupCode) (Opening, error) {
	if s.Code != presented {
		return Opening{}, &WrongCodeError{Tracking: s.Tracking}
	}
	return Opening{stored: s}, nil
}

// Door names what the locker driver opens.
func (o Opening) Door() (TrackingNumber, error) {
	if o == (Opening{}) {
		return "", ErrNotOpened
	}
	return o.stored.Tracking, nil
}
```

## 3. Parse, don't validate

- Parse once, at the boundary, with `ParseEmail(text string) (Email, error)` into a type with unexported fields. A check that returns only an `error` loses what it learned; join several with `errors.Join`.
- Take the parsed type behind the boundary and check nothing again. Its parsers aside, pass no raw `string` and no `map[string]any` into a core.
- Decode JSON of others, flags and rows into a wire struct with pointers for what must be there, then convert it. Decoding into a domain type goes around its parser: a missing key leaves the zero value without an error.
- Write a file of your own without wire structs: one field for each state holds the state itself, ``Stored *Stored `json:"stored,omitzero"` ``, and a type with a parser reads itself by it in `UnmarshalText`. Refuse a file without its version number, since a missing key still leaves the zero value.
- Read a foreign format no more precisely than its owner promises: an id that comes as text stays text, `type TicketID string`, and an unknown value becomes a variant. Reject unknown keys only in a format of your own, such as a settings file, with `json.RejectUnknownMembers(true)` of `encoding/json/v2` (1.27), or with `DisallowUnknownFields` and a second `Decode` that must return `io.EOF`.
- Convert a list from others entry by entry and report the entry that does not parse: skipped with `continue` it is lost without a word.
- Take no zero value for a missing one: `n, _ := strconv.Atoi(s)`, `s, _ := v.(string)` and `cmp.Or(n, 10)` turn bad or legal input into a default. No lint reports the last two.
- Check a number from outside before it indexes, before `make([]byte, n)`, and before it is added or multiplied: integers wrap in every build, so for two that are not negative ask `if b > math.MaxInt64-a`. Write a float's limits as `if !(x >= 0 && x <= limit)`: `x < 0 || x > limit` lets NaN pass, which `strconv.ParseFloat` accepts. `text[:n]` cuts a character in two.
- Open a name from outside with `os.OpenInRoot(dir, name)` (1.24), and write or remove one through `os.OpenRoot(dir)`. `filepath.Clean` silences the lint and contains nothing.
- Read at most `limit+1` bytes and report more than `limit`: `io.LimitReader` ends as if the input were complete. In a handler use `http.MaxBytesReader`.
- Call `Scanner.Buffer` where a line may exceed 64 KiB, and return `scanner.Err()` after the loop.

## 4. Functional core, imperative shell

- Hand a decision every value it needs, today's date, random values and settings included.
- Let the functions of a core take and return data only: no function, interface with behavior, reader, channel or `context.Context`. A core imports no `os`, `net`, `io`, `log/slog` or `database/sql`, calls no `time.Now`, and starts no goroutine. Mark it in `gens.ncl`, `golangci-lint.packages.<directory>.core = true`, to lint imports and clock; goroutines and arguments with behavior pass.
- Let the shell branch only on what the core returned, on whether its own I/O failed, and on `--dry-run` or the user's answer to a plan. The default and the limits of a setting are decisions as well.
- Make every decision that could call a write off before the write. Writes that belong together come out as one value, which `--dry-run` prints.
- What was read can change before the write. Hold one lock from the read to the write: in a database `SELECT … FOR UPDATE` or a serializable transaction, between processes `syscall.Flock(int(lock.Fd()), syscall.LOCK_EX)` on a file of its own beside the data, since a rename takes a lock on the data file away. Open it with `os.OpenFile`: two processes that create one file through `os.Root` fail at random on macOS. Create a file with `os.O_WRONLY|os.O_CREATE|os.O_EXCL` and match `fs.ErrExist` instead of calling `os.Stat` first.
- Where attempts are counted, or a past is needed that the shell cannot keep, return a step: an interface below `//sumtype:decl` whose variants say what to do and carry the next state, `Send{After, Next}` and `GiveUp{Reason}`. The shell loops over it, ends each case with `continue` or `return`, and sleeps; the time is an argument. Where something else can arrive meanwhile, one method takes every input, a closed interface of the answer, the end and `Woke`, and the time.
- Declare an interface beside the code that calls it, with only the methods it calls, and only for a second implementation. A fake that tests the shell is one.

## Packages

```text
cmd/lockers/main.go     # calls run() error, the only place that ends the process
parcel/                 # core: types and decisions
internal/files/         # adapter: one package for each format or service
internal/sms/
```

- Beside the cores start with one package and split by feature or direction of dependency, not by layer or size. Adapters import the core, never the reverse, and never each other.
- Name a package for its subject, not `utils` or `models`.
- Embed only what should become public. A struct that embeds `time.Time` encodes to the time alone.
- Call the function of a command in the `case` that parses its arguments. A type for each command writes the list three times.
- Hold state in a value that is passed. At package level only constants, sentinel errors and tables nobody changes belong. A marked core has no table: write a function with a `switch`. Perform no I/O in `init` or a package-level variable.

## Errors

- Wrap with the purpose, `fmt.Errorf("load settings: %w", err)`, in lowercase: an `*fs.PathError` names operation and path already. To hide a cause at a published API, return an error type of your own; the lint rejects `%v`.
- Give callers who react to a failure a sentinel or a type, and take it out with `errors.AsType[*WrongCodeError](err)` (1.26). Every other refusal is a `fmt.Errorf`.
- Catch the one failure you expect, `errors.Is(err, fs.ErrNotExist)`, and return the rest. `continue`, `return 0` and `if err == nil { … }` pass the lints, and so does a search in `err.Error()`.
- Return a plain `nil` for success, never a nil `*MyError`.
- Panic only for a programmer's mistake, never in a core.
- Log no secret. Its `String()` and `LogValue()` are not called in an unexported field: hold it as `struct{ text unique.Handle[string] }`, which prints as an address and still has `==`. Compare one from a network with `subtle.ConstantTimeCompare`, and draw it with `rand.Text()` of `crypto/rand` (1.24). Report one that does not parse by its name alone, since `url.Parse`, `strconv` and `time.ParseDuration` quote their input. Send it in a header, since `*url.Error` prints the query, and take it from no flag, which `ps` shows.

## Data

- Clone a slice or map that a value keeps or gives out, or say in the doc comment who may change it. `append(base[:2], x)` overwrites `base[2]` of the caller: append to `slices.Clip(base[:2])`.
- A map has no order: `slices.Sorted(maps.Keys(m))`.
- Move a calendar day with `AddDate(0, 0, 1)`: 24 hours are not a day when the clocks change. Name the unit of a duration on the wire, `TimeoutSeconds int`: `30` decoded into a `time.Duration` is 30 ns.
- Flush a `bufio.Writer` and check the error; no lint reports a missing one. Close what was only read with `defer func() { _ = file.Close() }()`.
- Print to `os.Stdout` after the last write: under `| head` the next print ends the process, without an error and without deferred calls. Check the error of `fmt.Fprintln` for every other failure; only on `os.Stderr` drop it, `_, _ =`.
- Replace a file by a temporary one beside it: `os.CreateTemp(dir, …)`, write, `Sync`, `Close`, `os.Rename`. `os.Create` empties the old one at once. The new file has mode 0600 without the `Chmod`, and the rename replaces a link: resolve it with `filepath.EvalSymlinks` first. Where nothing may be replaced, `os.Link(temp, path)` instead of the rename fails with `fs.ErrExist`; `O_EXCL` leaves half a file after a crash.

```go
func Replace(path string, data []byte, mode fs.FileMode) (err error) {
	file, err := os.CreateTemp(filepath.Dir(path), ".new-*")
	if err != nil {
		return fmt.Errorf("replace %q: %w", path, err)
	}
	defer func() {
		if err != nil {
			err = errors.Join(err, os.Remove(file.Name()))
		}
	}()
	_, writeErr := file.Write(data)
	if err := errors.Join(writeErr, file.Chmod(mode), file.Sync(), file.Close()); err != nil {
		return fmt.Errorf("replace %q: %w", path, err)
	}
	if err := os.Rename(file.Name(), path); err != nil {
		return fmt.Errorf("replace %q: %w", path, err)
	}
	return nil
}
```

## Lints

- Fix the cause. Otherwise write `//nolint:gosec // reason` on the smallest declaration, in an adapter once directly above `package`, with the reason why it is right. A rule wrong for the module goes off in `gens.ncl`: `golangci-lint.config.linters.settings.gosec.excludes = loqui.go.golangci-lint.config.linters.settings.gosec.excludes @ ["G404"]`; a plain list replaces the package's.
- `gosec` reports a path only where it sees it come from `os.Args` or a request (G703). A tool that opens the file its user names is right.

## Tests

- Write one test for each branch of a decision, and for each limit one on it and one on either side. Write the expected value out.
- Fuzz a parser by comparing the parsed value after a round trip, with a `-fuzztime`, and commit the failures under `testdata/fuzz/`. Keep a file of every released format and read each in a test.
- Test the shell with a small fake that fails when an effect stays undone, and that returns the errors its user relies on.
- Run git through one helper:

```go
func git(t *testing.T, dir string, args ...string) *exec.Cmd {
	t.Helper()
	out, err := exec.CommandContext(t.Context(), "git", "rev-parse", "--local-env-vars").Output()
	if err != nil {
		t.Fatalf("list git's local variables: %v", err)
	}
	local := strings.Fields(string(out))
	env := slices.DeleteFunc(os.Environ(), func(entry string) bool {
		name, _, _ := strings.Cut(entry, "=")
		return slices.Contains(local, name)
	})
	cmd := exec.CommandContext(t.Context(), "git", args...) //nolint:gosec // the arguments are the test's own
	cmd.Dir = dir
	cmd.Env = append(env, "XDG_CONFIG_HOME=/dev/null", "GIT_CONFIG_GLOBAL=/dev/null", "GIT_CONFIG_NOSYSTEM=1")
	for _, role := range []string{"AUTHOR", "COMMITTER"} {
		cmd.Env = append(cmd.Env, "GIT_"+role+"_NAME=Test", "GIT_"+role+"_EMAIL=test@example.invalid",
			"GIT_"+role+"_DATE=2026-01-01T00:00:00Z")
	}
	return cmd
}
```
