# Sources of the Go Rules

Look here when a rule is in doubt or about to change; writing Go does not need this page. Every line of the pages has a row, named by its opening words. A line without a published source says what it rests on. A probe ran with Go 1.27.5 and golangci-lint 2.15.0.

- `ref/`, `doc/`, `blog/` and `wiki/` are pages below `https://go.dev/` in December 2026; `go doc` and `GOROOT` are those of Go 1.27.5.
- A linter's file is that of the version golangci-lint 2.15.0 builds in.
- Short names are resolved in [the last section](#names-of-the-sources); a number behind one is the line at that revision.

## Where the sources differ

| Source | Says | The pages |
| --- | --- | --- |
| uber, etcd, cheney-practical | the style of the neighboring code first | the four rules first |
| cheney-practical | fewer, larger packages | a package for each core; beside them one, split by feature |
| `wiki/CodeReviewComments` | a pointer receiver when in doubt | a value receiver for a transition |
| proverbs, `doc/effective_go` | make the zero value useful | the core refuses it where it proves or names something |
| uber, google-decisions | leave zero fields out of a literal | name them: one added later is zero without a word |
| go-check-sumtype's example | variants on the pointer | variants on the value; one form everywhere |
| google-decisions | an error in the `default` of a switch | the error behind the switch, so that the lint asks for a new variant |
| google-best | a `bool` for a binary setting | constants of a type |
| ryer | `Valid` checks and gives back the same type | a parser with a type of its own |
| temporal, coder-go | `cmp.Or` for a default | a missing value apart from a zero |
| thanos | the clock as a function | the time as a value |
| bourgon-2016, raft | dependencies as interfaces | data only in a core |
| raft, tls, quic-go, zikade | a machine that changes behind a pointer, one struct with everything to do | a step that carries the next state |
| `doc/modules/layout` | a server's packages below `internal/` | the core beside `cmd/`, adapters below `internal/` |
| thanos, cheney-const | no global but `const` | sentinel errors and tables nobody changes as well |
| uber, `blog/go1.13-errors` | hide a cause with `%v` | an error type of its own, since the lint rejects `%v` |
| cheney-errors | match errors by behavior | sentinels and types: `errors.Is` came later |
| google-best, ryer | the real client against a test server, the whole program | a small fake that fails when an effect stays undone |
| google-best | return `ctx.Err()` | return `context.Cause(ctx)`, which names the reason |

## README.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Put the four rules before everything else | google-guide:485, Local consistency; tf-aws:119, Non-negotiable Rules | local consistency is no longer a valid justification for violating the style guide for new code |
| Read [concurrency] before code that starts goroutines | k6:131, Development Guidelines; `doc/articles/race_detector`, Usage; caddy:147, Build & Test | Use `go test -race` for concurrency testing |

### 1. Model the domain in types and functions

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Give each concept a defined type in | google-decisions:2700, Type aliases; cheney-practical, 6.1.1. Be wary of functions which take several parameters of the same type; `ref/spec`, Type definitions; 1 more | Use a *type definition*, `type T1 T2`, to define a new type. |
| Give each feature that decides something a | bourgon-industrial, Structuring your code and repository; google-best:634, Package size; grafana:126, Backend (`pkg/`) | orient them around the business domain, rather than around accidents of implementation |

### 2. Make illegal states unrepresentable

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write one struct per state with exactly | king-parse, Parsing, not validating, in practice; `doc/faq#methods_on_values_or_pointers`; zikade, `query.go`, `Advance`, line 224 | Use a data structure that makes illegal states unrepresentable. |
| Go moves nothing. Check the error first | probe: `parcels[id], err = stored.Collect(code)` stores the zero value when it is refused | |
| Where one operation may only follow another | king-names, Newtypes as tokens; `ref/spec`, Exported identifiers | values of opaque newtypes are like *tokens*: the implementing module issues tokens via its constructor functions |
| Anyone can build the zero value of | uber:555, Start Enums at One; cockroach-style:20, Go Conventions; `ref/spec`, Composite literals; 1 more | Since variables have a 0 default value, you should usually start your enums on a non-zero value. |
| Write a closed set of names as | go-check-sumtype:47, Usage; go-check-sumtype:120, Details and motivation; temporal:105, 9. API and Proto Design; 4 more | `MySumType` must be *sealed*. That is, part of its interface definition contains an unexported method. |
| Handle every variant in a `switch` without | go-check-sumtype:88, Usage; go-check-sumtype `README.md`; `ref/spec`, Type switches | Adding either a `default` clause or a clause to handle `*VariantB` will cause exhaustive checks to pass. |
| Implement a variant's methods on the value | uber:243, Receivers and Interfaces; `ref/spec`, Method sets; go-check-sumtype:85, Usage | an interface can be satisfied by a pointer, even if the method has a value receiver |
| Fill every field of a struct literal | ryer, Long argument lists; bourgon-2016, Program design; `ref/spec`, Composite literals | I can make a struct skipping any fields that I don’t like, but a function forces my hand. |
| Use a pointer for one value that | grafana-style:204, Pointers; k8s-api:870, Serialization of optional/required fields; `doc/go1.26`, Changes to the language | In general, use value types and only reach for pointers when there's a real need. |
| Write two modes as constants of a | uber:3337, Avoid Naked Parameters; k8s-api:607, Primitive types | replace naked `bool` types with custom types for more readable and type-safe code. |
| Keep fields exported while every combination is | king-names, Newtypes as tokens; king-parse, Parsing, not validating, in practice | If a newtype’s constructor is not exported, it becomes opaque to other modules. |
| Prefer `struct { First Shelf; Rest []Shelf` | king-parse, Paying it forward; cheney-practical, 6.2.2. Prefer var args to []T parameters | This conveniently models a non-empty list by storing the first element of the list separately from the list’s tail |

### 3. Parse, don't validate

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Parse once, at the boundary, with `ParseEmail(text` | king-parse, The power of parsing; temporal:71, 6. Proper Error Handling; `go doc errors.Join`; 1 more | `parseNonEmpty` gives the caller access to the information it learned, while `validateNonEmpty` just throws it away. |
| Take the parsed type behind the boundary | king-parse, The power of parsing; proverbs, the list | once those checks have been performed, they never need to be checked again! |
| Decode JSON of others, flags and rows | k8s-api:918, Serialization of optional/required fields; king-parse, Parsing, not validating, in practice; ryer, An opportunity to hide the request/response types away; 1 more | For `bool` types, the zero value is `false`, which is always a valid user choice. |
| Write a file of your own without | owner's decision; probe: `UnmarshalText` refuses `../x` and names its place, a missing key leaves the zero value | |
| Read a foreign format no more precisely | k8s-api:1170, Concurrency Control and Consistency; `go doc encoding/json.Decoder.DisallowUnknownFields` | This value MUST be treated as opaque by clients and passed unmodified back to the server. |
| Convert a list from others entry by | owner's decision; trials in Python: four of six programs lost such an entry without a word | |
| Take no zero value for a missing | google-decisions:1143, Handle errors; cheney-options, Functional options for friendly APIs; `wiki/CodeReviewComments`, Handle Errors; 4 more | It is not usually appropriate to discard errors using `_` variables. |
| Check a number from outside before it | gvisor-review:12, Priorities; k8s-api:2045, Numeric fields; `ref/spec`, Integer overflow | Flag missing validation of sizes, offsets, counts and flags, integer overflow in size or offset arithmetic |
| Open a name from outside with `os.OpenInRoot(dir` | coder-go:153, New capabilities; `go doc os.OpenInRoot`; gosec `rules/readfile.go`; 1 more | Confined directory access that prevents symlink escape. |
| Read at most `limit+1` bytes and report | `go doc io.LimitReader`; k8s-api:2035, String fields | returns a Reader that reads from r but stops with EOF after n bytes. |
| Call `Scanner.Buffer` where a line may exceed | cheney-practical, 7.1.1. Counting lines; `go doc bufio.MaxScanTokenSize`; 1 more | we can recover that error once we’ve exited the loop using the `sc.Err()` method. |

### 4. Functional core, imperative shell

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Hand a decision every value it needs | raft, README, introduction, line 14; etcd:7, Constraints; uber:1340, Avoid Mutable Globals | For state machines with the same state, the same state machine input should always generate the same state machine output. |
| Let the functions of a core take | johnson, 1. Root package is for domain types; quic-go, `internal/ackhandler/interfaces.go`, line 36; probe: a marked core that starts a goroutine passes | it should not call out to external services or save to a database |
| Let the shell branch only on what | cheney-practical, 5.2. Keep package main small as small as possible | you should aim to move as much of your business logic out of your main function and ideally out of your main package. |
| Make every decision that could call a | king-parse, The danger of validation | a program that does not parse all of its input up front runs the risk of acting upon a valid portion of the input |
| What was read can change before the | `go doc os.O_EXCL`; `blog/osroot`, Path traversal attacks | used with O_CREATE, file must not exist. |
| Where attempts are counted, or a past | zikade, `coordt/coretypes.go`, `StateMachine`, line 20 | Advance(context.Context, E) S |
| Declare an interface beside the code that | google-decisions:2370, Interfaces; bourgon-industrial, How much interface do I need?; google-best:3879, Avoid unnecessary interfaces; 2 more | The consumer of the interface should define it (not the package implementing the interface), ensuring it includes only the methods they actually use. |

### Packages

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Beside the cores start with one package | grafana-hierarchy:3, Package hierarchy; bourgon-industrial, Structuring your code and repository; johnson, 2. Group subpackages by dependency | should be packaged by feature, keeping packages as small as reasonable while retaining a clear sole ownership |
| Name a package for its subject, not | google-decisions:117, Package names; bourgon-industrial, Structuring your code and repository; k8s-coding:51, Directory and file conventions; 1 more | Avoid uninformative package names like `util`, `utility`, `common`, `helper`, `model`, `testhelper` |
| Embed only what should become public. A | uber:2950, Embedding in Structs; uber:1381, Avoid Embedding Types in Public Structs; `doc/effective_go`, Embedding; 1 more | would all of these exported inner methods/fields be added directly to the outer type |
| Call the function of a command in | owner's decision; trials: four of five programs wrote a type for each command, a method for each type and a switch over them | |
| Hold state in a value that is | uber:1304, Avoid Mutable Globals; bourgon-theory, the only section; uber:1614, Avoid `init()`; probe: gochecknoglobals reports a map | Avoid mutating global variables, instead opting for dependency injection. |

### Errors

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Wrap with the purpose, `fmt.Errorf("load settings: %w"` | google-best:917, Adding information to errors; uber:920, Error Wrapping; google-decisions:1104, Error strings; 3 more | When adding information to errors, avoid redundant information that the underlying error already provides. |
| Give callers who react to a failure | google-best:813, Error structure; temporal:72, 6. Proper Error Handling; `doc/go1.26`, errors; 1 more | give the error value structure so that this can be done programmatically rather than having the caller perform string matching |
| Catch the one failure you expect, `errors.Is(err` | uber:1110, Handle Errors Once; google-best:880, Error structure; `go doc errors`; 2 more | match on that error case and degrade gracefully. For all other cases, wrap the error and return it. |
| Return a plain `nil` for success, never | uber:1039, Handle Errors Once; cheney-practical, 7.2. Only handle an error once; google-decisions:1082, Returning errors; 1 more | The caller should not, for example, log the error and then return it |
| Panic only for a programmer's mistake, never | google-decisions:2127, Don't panic; google-best:1384, When to panic; `wiki/CodeReviewComments`, Don't Panic; 1 more | Do not use `panic` for normal error handling. |
| Log no secret. Its `String()` and `LogValue()` | otel-contributing:542, Diagnostics; owasp, `data-protection/README.md`; bourgon-industrial, Program configuration; 7 more | In errors and logs, report the setting name and a static reason. |

### Data

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Clone a slice or map that a | uber:374, Receiving Slices and Maps; cockroach-style:28, Go Conventions; temporal:113, 10. Concurrency and Safety; 3 more | users can modify a map or slice you received as an argument if you store a reference to it. |
| A map has no order: `slices.Sorted(maps.Keys(m))`. | coder-go:118, Replace these patterns; `ref/spec`, For statements with range clause | slices.Sorted(maps.Keys(m)) |
| Move a calendar day with `AddDate(0, 0` | uber:689, Use `time` to handle time; k8s-api:1227, Units | If we want the same time of the day, but on the next calendar day, we should use |
| Flush a `bufio.Writer` and check the error | `go doc bufio.Writer`; thanos:37, Defers: Don't Forget to Check Returned Errors | the client should call the Writer.Flush method to guarantee all data has been forwarded to the underlying io.Writer. |
| Print to `os.Stdout` after the last write | `go doc os/signal` | file descriptors 1 or 2 (standard output or standard error) will cause the program to exit with a SIGPIPE signal. |
| Replace a file by a temporary one | `go doc os.CreateTemp`; `go doc os.Create` | The file is created with mode 0o600 (before umask). |

### Lints

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Fix the cause. Otherwise write `//nolint:gosec //` | containerd:25, Build and validation; prometheus:135, Code Style; golangci-lint `docs/content/docs/linters/false-positives.md` | Fix failing checks at the cause, or explain to the human contributor why the check is wrong. |
| `gosec` reports a path only where it | gosec `rules/readfile.go`; `blog/osroot`, Who should use os.Root? | probe: a field, a slice's element, `os.WriteFile` and `os.Remove` pass |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write one test for each branch of | kubernetes:19, Contributor Guidelines | Do not add trivial unit tests just for the sake of code coverage. |
| Fuzz a parser by comparing the parsed | `go doc testing`, Fuzzing; `doc/security/fuzz` | the fuzzing engine writes the inputs that caused the failure to a file in the directory testdata/fuzz/<Name> |
| Test the shell with a small fake | cli-testing:86, HTTP doubles and generated mocks; grafana-hierarchy:71, Separate store and logic | always arrange `defer reg.Verify(t)` so unused stubs fail the test |
| Run git through one helper | lazygit:175, Unit tests that run git must unset GIT_DIR | Without it, git can operate on the lazygit repository instead of the test's own one. |

## concurrency.md

### Goroutines

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write the API synchronous and let the | google-decisions:2677, Synchronous functions; google-decisions:2243, Goroutine lifetimes; uber:1976, Don't fire-and-forget goroutines; 2 more | Prefer synchronous functions over asynchronous functions. |
| Start one per item of an input | mills, backup slides; `golang.org/x/sync/errgroup/errgroup.go`, `SetLimit`; `ref/mem`, Advice; 1 more | limit the amount of concurrent work in flight |
| Run tasks that return errors in `errgroup.WithContext` | bourgon-industrial, Goroutine lifecycle management; `golang.org/x/sync/errgroup/errgroup.go`, `Wait` | errgroup implicitly assumes all execute funcs will respond to the parent context provided to the group |
| A panic in any goroutine ends the | `go doc sync.WaitGroup.Go`; `golang.org/x/sync/errgroup/errgroup.go` | The function f must not panic. |

### Context and time

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Pass on the context you got, and | google-decisions:2878, Contexts; traefik:79, Common patterns; coder-go:148, New capabilities; 2 more | It is very rare for code in the middle of a callchain to require creating a base context of its own |
| A context stops no lock and no | coder-go:147, New capabilities; `go doc net.Conn`; mills, slide 46; 1 more | Register cleanup that fires on context cancellation without spawning a goroutine that blocks on |
| Run a write that must end after | coder-go:146, New capabilities; `go doc context.WithoutCancel`; ryer, The `NewServer` constructor | Background work that must outlive the request |
| `select` picks at random among ready cases. | `ref/spec`, Select statements; ryer, Gracefully shutting down | a single one that can proceed is chosen via a uniform pseudo-random selection. |
| Set `http.Client{Timeout: …}`: `http.DefaultClient` waits for ever. | thanos:106, Exhaust Readers; `go doc net/http.Client`; bourgon-2016, Logging and instrumentation | One of the most common bugs is forgetting to close or fully read the bodies of HTTP requests and responses, especially on error. |
| `exec.CommandContext` kills the direct child only, and | `go doc os/exec.Cmd`, `WaitDelay` | I/O pipes will be read until EOF, which might not occur until orphaned subprocesses of the command have also closed their descriptors |
| Start `run` with `signal.NotifyContext`: `os.Exit` in `main` | `go doc net/http.Server.Shutdown`; ryer, `func main()` only calls `run()`; probe: contextcheck reports `context.Background()` | Make sure the program doesn't exit and waits instead for Shutdown to return. |

### Channels

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Select on `ctx.Done()` in the send as | mills, slide 64; `blog/pipelines`, Explicit cancellation | To support cancellation, select on operations that block indefinitely. |
| Read with `value, ok`, and set a | google-decisions:2250, Goroutine lifetimes; `blog/pipelines`, Fan-out, fan-in; `ref/spec`, Channel types | Sending on a channel that has been closed causes a panic. |
| Make the channel for one answer `make(chan` | cheney-practical, 8.3. Never start a goroutine without knowning when it will stop; uber:524, Channel Size is One or None; `blog/goroutine-leak-profiles`; 2 more | sending to the `done` channel will not block, as this will block the shutdown the of goroutine, causing it to leak |

### Locks

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Hold a lock with `defer mu.Unlock()` and | cockroach-style:32, Go Conventions; google-best:1371, Program checks and panics; `go doc net/http.Handler`; 1 more | always use `defer` for releasing locks, closing files, and similar cleanup. |
| Call nothing that waits under a lock | temporal:112, 10. Concurrency and Safety; gvisor-review:23, Priorities | I/O occurs outside critical sections, with side-effect tasks carrying work that must happen after a lock is released. |
| `sync.OnceValues` keeps an error for good: there | `go doc sync.OnceValues`; ryer, `sync.Once` to defer setup | returns a function that invokes f only once and returns the values returned by f. |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Test timers with `synctest.Test`, new in 1.25 | grafana:24, Principles; temporal:51, 4. Testing Correctness and Reliability; `go doc testing/synctest` | for Go code, use `testing/synctest` over sleeps and time-based assertions |
| `t.Context()` ends just before the cleanups: join | google-decisions:2920, Contexts; `go doc testing.T.Context` | Contexts from `(testing.TB).Context()` are canceled before cleanup functions passed to [`(testing.TB).Cleanup`] are run. |
| Look for goroutines blocked for good with | `go doc runtime/pprof.Profile`; `doc/go1.27`, Goroutine leak profile | goroutineleak  - stack traces of all leaked goroutines |

## modernization.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Keep to the `go` version of `go.mod` | coder-go:5, Modern Go (1.18-1.26); traefik:74, Code style; `ref/mod`, go directive; 2 more | don't emit features from a version newer than what the module declares |
| 1.21 \| `context.WithoutCancel`, `AfterFunc`, `WithTimeoutCause` \| a | coder-go:147, New capabilities; `doc/go1.21`, context | \| `context.AfterFunc(ctx, fn)` \| 1.21 \| |
| 1.22 \| `for i := range n` | `doc/go1.22` | probe |
| 1.22 \| no copy: a variable the | coder-go:68, How modern Go thinks differently; `doc/go1.22`, Changes to the language; `ref/spec`, For statements with range clause | The `v := v` shadow trick is dead. Remove it when you see it. |
| 1.24 \| `os.OpenRoot`, `rand.Text`, `t.Chdir`, `t.Context`, `omitzero` | coder-go:153, New capabilities; `doc/go1.24`, Directory-limited filesystem access | \| `os.Root` / `OpenRoot` \| 1.24 \| |
| 1.24 \| `for b.Loop()`, in exactly this | coder-go:102, Replace these patterns; `go doc testing.B.Loop`; `doc/go1.24`, New benchmark function | `for b.Loop()` (correct timing, future-proof) |
| 1.24 \| `strings.SplitSeq` where the parts are | coder-go:115, Replace these patterns; `doc/go1.24`, strings; `go doc strings.SplitSeq` | `strings.Split` + loop when no slice is needed |
| 1.25 \| `workers.Go(f)` on a `sync.WaitGroup` \| | coder-go:104, Replace these patterns; `doc/go1.25`, sync | wg.Go(func(){…}) |
| 1.26 \| `errors.AsType[*E]` \| `errors.As` with a | coder-go:106, Replace these patterns; `doc/go1.26`, errors | `t, ok := errors.AsType[*E](err)` |
| 1.26 \| `new(expr)` for a pointer to | coder-go:105, Replace these patterns; `doc/go1.26`, Changes to the language | `new(expr)` e.g. `new(time.Now())` |
| 1.26 \| `slog.NewMultiHandler`, `t.ArtifactDir` | `doc/go1.26`, log/slog | that invokes all the given Handlers. |
| 1.27 \| a method with type parameters | `doc/go1.27`, Changes to the language | type parameters nor can interface methods be implemented by generic methods. |
| 1.27 \| `encoding/json/v2` for new code \| | `doc/go1.27`, New encoding/json/v2 and encoding/json/jsontext packages; `go doc encoding/json` | package is a major revision of |
| 1.27 \| the package `uuid`: `New`, `NewV7` | `doc/go1.27`, New uuid package | package generates and parses UUIDs. |
| Do not swap an import from `encoding/json` | `doc/jsonv2-migration`; `go doc encoding/json`, Migrating to v2 | migration to v2 must involve careful testing to ensure compatibility. |

### `go fix`

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Preview with `go fix -diff ./...`, which | `go help fix`; `go tool fix help`; cli-testing:116, CI and live acceptance tests are different | exit with a non-zero status if the diff is not empty |
| Apply it on a clean tree and | cheney-practical, 2.6. Be a team player; `blog/gofix`, Running go fix | If you want to do a renaming across a code-base, do not mix this into another change. |
| It covers one build configuration and skips | kubernetes:11, Constraints; `blog/gofix`, Running go fix | Never hand-edit |
| Mark an old API of your own | `blog/inliner` | First we annotate the old function with `//go:fix inline`. |

### Iterators

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Return `iter.Seq` where the elements come from | probe; coder-go and `blog/range-functions` return an iterator over memory as well | |
| Say in the doc comment whether it | `go doc iter`, Single-Use Iterators | Doc comments for functions or methods that return single-use iterators should document this fact |

### Several modules

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Develop them together with `go.work`, not with | gopls:75, Repository structure; `blog/get-familiar-with-workspaces`; `ref/mod`, `go.work` files | We recommend creating a go.work file such as this in the root directory |
| `go test ./...` at the workspace's root | `ref/mod`, Workspaces | If `GOWORK` is set to `off`, the command will be in a single-module context. |
| Without the go package, register a tool | coder-go:129, Replace these patterns; `doc/modules/managing-dependencies`, Tool dependencies; `doc/go1.24`, Go command | `tool` directive in `go.mod` |

## Names of the sources

| Name | Where |
| --- | --- |
| bourgon-2016, bourgon-theory, bourgon-industrial | [Best practices, six years in](https://peter.bourgon.org/go-best-practices-2016/), [A theory of modern Go](https://peter.bourgon.org/blog/2017/06/09/theory-of-modern-go.html), [Go for Industrial Programming](https://peter.bourgon.org/go-for-industrial-programming/), 2016, 2017, 2018 |
| caddy | [`AGENTS.md`](https://github.com/caddyserver/caddy/blob/master/AGENTS.md), `5d7ae8cad` |
| cheney-errors, cheney-const, cheney-options | [Don't just check errors](https://dave.cheney.net/2016/04/27/dont-just-check-errors-handle-them-gracefully), [Constant errors](https://dave.cheney.net/2016/04/07/constant-errors), [Functional options](https://dave.cheney.net/2014/10/17/functional-options-for-friendly-apis), 2016, 2016, 2014 |
| cheney-practical | [Practical Go](https://dave.cheney.net/practical-go/presentations/qcon-china.html), Dave Cheney, undated, for QCon China |
| cli-testing | [`AGENTS.md`](https://github.com/cli/cli/blob/trunk/AGENTS.md), the guides on commands and on tests, `0c8853fe5` |
| cockroach-style | [`CLAUDE.md`](https://github.com/cockroachdb/cockroach/blob/master/CLAUDE.md), `docs/style.md`; Pebble's `CLAUDE.md`, `11147ab57`; `cc74a0dc6` |
| coder-go | [`.claude/docs/GO.md`](https://github.com/coder/coder/blob/main/.claude/docs/GO.md), `TESTING.md`, `AGENTS.md`, `26f01bac9` |
| containerd | [`AGENTS.md`](https://github.com/containerd/containerd/blob/main/AGENTS.md), `bc4f66495` |
| etcd | [`AGENTS.md`](https://github.com/etcd-io/etcd/blob/main/AGENTS.md), `f85a0b355` |
| go-check-sumtype | [`README.md`](https://github.com/alecthomas/go-check-sumtype), `ae6904d`, 2026-08-29, the commit golangci-lint 2.15.0 ships |
| golangci-lint | v2.15.0, 25c5369a93aa, 2026-10-16, `docs/content/docs/linters/false-positives.md`; `.golangci.reference.yml`: errcheck, errorlint, exhaustive, gochecksumtype, gosec, nilnil, nolintlint, wrapcheck |
| google-guide, google-decisions, google-best | [Go Style](https://google.github.io/styleguide/go/), `go/guide.md`, `decisions.md`, `best-practices.md`, `index.md`, `c0dac57`, 2026-12-16 |
| gopls | [`gopls/doc/contributing.md`](https://github.com/golang/tools/blob/master/gopls/doc/contributing.md), `CONTRIBUTING.md` of x/tools, `505531a88` |
| gosec | v2.29.0, `RULES.md`, `rules/readfile.go` |
| grafana, grafana-style, grafana-hierarchy | [`AGENTS.md`](https://github.com/grafana/grafana/blob/main/AGENTS.md), `contribute/backend/`: style guide, package hierarchy, errors, services; unified storage's `AGENTS.md`, `135da2206` |
| gvisor-review | [`AGENTS.md`](https://github.com/google/gvisor/blob/master/AGENTS.md) and the review guide, `40ea6580c` |
| johnson | [Standard Package Layout](https://www.gobeyond.dev/standard-package-layout/), Ben Johnson, 2016, the author's copy |
| k6 | [`AGENTS.md`](https://github.com/grafana/k6/blob/master/AGENTS.md), `b1c03a003` |
| k8s-coding, k8s-api | [`contributors/devel`](https://github.com/kubernetes/community/tree/master/contributors/devel): coding conventions, controllers, API conventions, `fe5206359` |
| king-parse, king-names | [Parse, don't validate](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/), [Names are not type safety](https://lexi-lambda.github.io/blog/2020/11/01/names-are-not-type-safety/), Alexis King, 2019, 2020 |
| kubernetes | [`AGENTS.md`](https://github.com/kubernetes/kubernetes/blob/master/AGENTS.md), `83ac48fc3` |
| lazygit | [`AGENTS.md`](https://github.com/jesseduffield/lazygit/blob/master/AGENTS.md), `2edbc5edc` |
| mills | [Rethinking Classical Concurrency Patterns](https://drive.google.com/file/d/1nPdvhB0PutEJzdCq5ms6UI58dp50fcAN/view), Bryan Mills, 2018 |
| otel-contributing | [`CONTRIBUTING.md`](https://github.com/open-telemetry/opentelemetry-go/blob/main/CONTRIBUTING.md) and `AGENTS.md`, `a8467500c` |
| owasp | [Go-SCP](https://github.com/OWASP/Go-SCP), `src/`, `e6c9235`, 2024-05-31 |
| prometheus | [`AGENTS.md`](https://github.com/prometheus/prometheus/blob/main/AGENTS.md), `e35825187` |
| proverbs | [Go Proverbs](https://go-proverbs.github.io/), Rob Pike, `9d61b39` |
| quic-go | [quic-go](https://github.com/quic-go/quic-go): `internal/ackhandler/interfaces.go`, `send_mode.go`, `internal/handshake/interface.go`, `91c67e6`, 2026-12-25 |
| raft | [etcd-io/raft](https://github.com/etcd-io/raft): `README.md`, `doc.go`, `node.go`, `storage.go`, the head of `rawnode.go`, `2acdff9`, 2026-12-11 |
| ryer | [How I write HTTP services](https://grafana.com/blog/2024/02/09/how-i-write-http-services-in-go-after-13-years/), Mat Ryer, 2024 |
| Source | Pin, Read |
| temporal | [`.github/copilot-instructions.md`](https://github.com/temporalio/temporal/blob/main/.github/copilot-instructions.md), `AGENTS.md`, the guide on tests, `3d5633b06` |
| tf-aws | [`AGENTS.md`](https://github.com/hashicorp/terraform-provider-aws/blob/main/AGENTS.md), HashiCorp's AWS provider; the guide on errors, `1666bf4cd` |
| thanos | [Coding style](https://github.com/thanos-io/thanos/blob/main/docs/contributing/coding-style-guide.md), `68cbf9134` |
| tls | `crypto/tls/quic.go`, Go 1.27.5 |
| traefik | [`AGENTS.md`](https://github.com/traefik/traefik/blob/master/AGENTS.md), `b66bd2d99` |
| uber | [Uber Go Style Guide](https://github.com/uber-go/guide/blob/master/style.md), `1d60a91`, 2026-04-15 |
| zikade | [plprobelab/zikade](https://github.com/plprobelab/zikade): `internal/coord/query/query.go`, `coordt/coretypes.go`, `2e81e6f`, 2025-04-22 |
