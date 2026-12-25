# Sources of the Python Rules

Look here when a rule is in doubt or about to change; writing Python does not need this page. Every line of the pages has a row, named by its opening words. A line without a published source says what it rests on. A probe ran on Python 3.14.10 with ruff 0.17.6, ty 0.0.107 and Pydantic 2.14.4.

- `py314/` and `py315/` are the documentation at `https://docs.python.org/3.14/` and `3.15/`, as plain text of December 2026.
- `peps/`, `typing/`, `pydantic/`, `hypothesis/`, `pytest/`, `uv/`, `ruff/` and `ty/` are paths in the project's repository, at the revision in [the last section](#names-of-the-sources), which resolves the short names as well.

## Where the sources differ

| Source | Says | The pages |
| --- | --- | --- |
| Django style | the style of the surrounding code first | the four rules first |
| Cosmic ch1, a footnote | no `NewType` for every primitive | one for each id the domain tells apart: ty reports two that are swapped |
| Hynek subclassing, `typing/docs/guides/libraries.rst` | a base class for shared fields, `ABC` for classes made to be subclassed | the fields again or a nested record, a `Protocol` |
| h11 state | a table from state and event to state | one type per state: h11's states carry no data |
| h2 stream | sets the state to closed, then raises | the old state stays when a transition is refused |
| Google 2.12 | defaults are fine | none on a domain field, where one added later is left out without a word |
| Google 3.8.3, ruff `FBT001` | a keyword-only `bool` | an enum |
| `pydantic/docs/concepts/dataclasses.md` | models first | frozen dataclasses, in the domain and in the adapter |
| Airflow, Zulip tests | replace the clock in a test | the time is an argument |
| Google 2.4.4 | built-in exceptions where they fit | the feature's own exception |
| Airflow | an exception type for each error | a subclass only for a failure that a caller handles in a way of its own: PEP 8 goes by what the catching code tells apart |
| ruff `EM`, `TRY003` | the text in a variable or in the class | in the `raise`, and the package leaves both out |
| Cosmic ch10 | retry what may fail | read the operation's contract first |
| `py314/howto/logging.txt` | `print` for ordinary output | `sys.stdout.write`, since the gate refuses `print` |
| Cosmic ch5, Zulip philosophy | tests at the edge | a test for each branch of a decision, whose functions are a stable interface here |
| Airflow | `spec` is enough for a mock | `create_autospec`: `Mock(spec=…)` takes wrong arguments |
| `py314/library/asyncio-subprocess.txt` | a child is killed when its object is collected | `kill()` and `wait()`: the child of the probe ran on |
| anyio why, Pydantic AI concurrency | no `asyncio.shield` | `shield` around a task that is awaited again after the cancellation |
| Google 2.20.4 | `from __future__ import annotations` | nothing on 3.14, quotes before |

## README.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Put the four rules before everything else | King 2019; Google 4; Zulip agents | Consider the principles in this blog post ideals to strive for, not strict requirements to meet. |
| Read [async] before code that awaits, repeats | ruff agents; `uv/docs/guides/projects.md`, "Running commands"; `peps/peps/pep-0723.rst`, "Specification" | Write all self-contained Python scripts as PEP 723 scripts, with inline metadata. |

### 1. Model the domain in types and functions

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Give each id and name the domain | Cosmic ch1 "More Types for More Type Hints"; King 2020; Pydantic AI index; 2 more | make sure that we don't pass a `Sku` where a `Reference` is expected |
| Write every value as `@dataclass(frozen=True, kw_only=True)`, with | Cosmic ch1 recap; `py314/library/dataclasses.txt`, `kw_only`; Pydantic AI api; 2 more | A value object is defined by its attributes. It's usually best implemented as an immutable type. |
| Write each workflow as functions from one | Google 2.17.4; Hynek subclassing; Pydantic AI api | Never use `staticmethod` unless forced to in order to integrate with an API defined in an existing library. Write a module-level function instead. |
| Write a class for a value, for | Cosmic ch1 recap; Cosmic ch7 | For every `FooManager`, `BarBuilder`, or `BazFactory`, there's often a more expressive and readable `manage_foo()` |
| Subclass only exceptions, `Protocol`, `Enum` and a | Hynek subclassing; Cosmic ch3; `peps/peps/pep-0008.rst`, "Programming Recommendations" | avoid subclassing in general, but *especially* don’t mix the various types of inheritance, and don’t use subclassing for code sharing |
| Give each feature that decides something a | Cosmic ch3; HA knowledge | Our domain model is entirely free of dependencies and side effects, so that's our functional core. |

### 2. Make illegal states unrepresentable

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write one type per state with exactly | Hynek subclassing; `typing/docs/spec/aliases.rst`, "`type` statement"; King 2019 | Having fields that need a *comment* to explain *when* to use them |
| Overwrite the old state at once, `parcels[key]` | h11 tests | Illegal transitions raise an error and nothing happens |
| Where one operation may only follow another | King 2020; Zulip philosophy | values of opaque newtypes are like *tokens*: the implementing module issues tokens via its constructor functions |
| Take a union apart with `match`, name | Pydantic AI complexity "part-ladder"; `typing/docs/guides/unreachable.rst`, "`assert_never()` and Exhaustiveness Checking"; `ty/docs/coming-from-mypy-or-pyright.md`, table; 1 more | with one `case` per part type and `case _: assert_never(part)` |
| Give a domain field but a tag | `py314/library/dataclasses.txt`, `replace` | Creates a new object of the same type as *obj*, replacing fields with values from *changes*. |
| Prefer `first: Shelf, rest: tuple[Shelf, ...]` to | King 2019; Google 2.13.4 | This conveniently models a non-empty list by storing the first element of the list separately from the list’s tail |
| Write two modes as an enum, not | King 2019 | Avoid the temptation to just stick a `Bool` in a record somewhere because it’s needed by the function you’re currently writing. |

### 3. Parse, don't validate

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Parse once, at the boundary, into a | King 2019; Cosmic validation; Sentry typing; 3 more | `parseNonEmpty` gives the caller access to the information it learned, while `validateNonEmpty` just throws it away |
| Check nothing again behind the parser, and | King 2019; Cosmic validation; Pydantic AI index; 1 more | once those checks have been performed, they never need to be checked again! |
| Point a `TypeAdapter` at the domain's own | `pydantic/docs/concepts/dataclasses.md`, stdlib dataclasses and `TypeAdapter`; probe on 2.14.4: a tagged union of plain dataclasses is read back as the domain's types, `__post_init__` runs, an unknown tag and a missing key are refused | validation is applied on standard library dataclasses |
| Read what others write or edit into | attrs why; Tin; Pydantic AI index; 1 more | Should the shape of your web API really apply design pressure on your business objects and therefore business code? |
| Read a foreign format no more precisely | Cosmic validation; `pydantic/pydantic/config.py`, `extra` | Validate as little as possible. Read only the fields you need, and don't overspecify their contents. |
| Validate a list from others entry by | owner's decision; trials: four of six programs lost such an entry without a word, one refused all the others | |
| Set `extra="forbid"` on every record of a | Pydantic's `extra` in `pydantic/config.py`; probe: the `config` of a record does not reach the records inside it | |
| Write `limit: int \| None` without a | Sentry typing; `pydantic/docs/migration.md`, "Required, optional, and nullable fields" | Preserve distinct states when they have different meanings. |
| Pass `strict=True` to `validate_json` where a wrong | Zulip style; `pydantic/docs/api/standard_library_types.md`, "Integers"; `pydantic/pydantic/types.py`, `AwareDatetime`; 1 more | Python allows datetime objects to not have an associated time zone, which can cause time-related bugs that are hard to catch with a test suite |
| Compare a number from outside with a | OWASP input; `py314/builtins/stdtypes.txt`, notes on sequences, 4; `py314/library/json.txt`, warning at the head; 1 more | Bound input length before matching |
| Walk input of unknown depth with a | `py314/builtins/exceptions.txt`, `RecursionError` | This exception is derived from `RuntimeError`. |

### 4. Functional core, imperative shell

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Hand a decision every value it needs | Cosmic ch3; Bernhardt FCIS | It takes simple data structures and returns simple data structures |
| Let the functions of a core take | Bernhardt Boundaries; Sans-I/O | not just for holding data, but also as the boundaries between components and subsystems |
| Let the shell branch only on what | Bernhardt FCIS; Cosmic ch3 | It also leads to an imperative shell with few conditionals |
| Describe what the shell needs of an | Hynek subclassing; `py314/library/typing.txt`, `Protocol` | that definition can live along with the *consumer* of the interface |
| Make every decision that could call a | King 2019; Cosmic ch3 | a program that does not parse all of its input up front runs the risk of acting upon a valid portion of the input |
| What was read can change before the | `py314/library/sqlite3.txt`, "Transaction control via the `isolation_level` attribute"; Cosmic ch7 "Optimistic Concurrency" | for other statements, no implicit transaction handling is performed |
| Write a file that is read again | `py314/library/os.txt`, `replace` | If successful, the renaming will be an atomic operation (this is a POSIX requirement). |
| Change no module-level dict or list, and | Google 2.5.4; `py314/library/functools.txt`, `cache` | Avoid mutable global state. |
| Where the running program waits for the | Sans-I/O | contains no code that does any form of network I/O or any form of asynchronous flow control |
| Move existing code one decision at a | Cosmic epilogue | This is a good opportunity to pull any data-access or orchestration code out of the domain model and into the use cases. |
| Name a module for its subject, not | owner's decision | |

### Errors

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Raise the feature's one exception with a | Cosmic validation; `peps/peps/pep-0008.rst`, "Programming Recommendations"; `py314/tutorial/errors.txt`, "User-defined Exceptions" | We use a common base class for errors that mean a message is invalid. |
| Return failures as values only to collect | owner's decision; probe: `gather` and a batch lose the rest at the first raise | |
| Catch where the program retries, adds context | Google 2.4.4; Airflow; `py314/tutorial/errors.txt`, "Exception Chaining" | creating an isolation point in the program where exceptions are not propagated but are recorded and suppressed instead |
| Catch the one failure you expect, `except` | Pydantic AI index; `py314/tutorial/errors.txt`, "Handling Exceptions"; `py314/library/contextlib.txt`, `suppress`; 2 more | Catch specific exception types instead of bare `except Exception` when failure modes are known |
| Name the operation and the file: only | `py314/builtins/exceptions.txt`, `OSError.filename`; Google 3.10.2 | is the file name passed to the function |
| Hold a secret as `field(repr=False)`, in a | OWASP log "Data to exclude"; HA guidelines; King 2020; 3 more | should usually not be recorded directly in the logs, but instead should be removed, masked, sanitized, hashed, or encrypted |
| Read an operation's contract before a retry | Cosmic epilogue "Footguns" | make handlers idempotent so that calling them repeatedly with the same message will not make repeated changes to state |

### Input and output

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write results with `sys.stdout.write`; the gate refuses | `py314/library/signal.txt`, "Note on SIGPIPE" | redirect remaining output # to devnull to avoid another BrokenPipeError at shutdown |
| Log through `logging.getLogger(__name__)`; only the entry point | `py314/howto/logging.txt`, "Advanced Logging Tutorial" | A good convention to use when naming loggers is to use a module-level logger |
| Pass `encoding="utf-8"` to every `open`, `read_text` and | `py314/builtins/functions.txt`, `open`, `encoding`; `py315/whatsnew/3.15.txt`, "Python now uses UTF-8 as the default encoding" | the encoding used is platform-dependent |
| Refuse a name from outside unless `root.resolve()` | OpenStack path; `py314/library/pathlib.txt`, "Operators" | they are able to access any file on the system |
| Sort what comes from a `set` or | `py314/library/pathlib.txt`, `iterdir`; `py314/reference/datamodel.txt`, `__hash__`; Sentry tests; 1 more | The children are yielded in arbitrary order |
| Limit what a read over a network | `py314/library/subprocess.txt`, `Popen.communicate`; h11 connection | The data read is buffered in memory, so do not use this method if the data size is large or unlimited. |
| Capture stderr and add `error.stderr` to the | `py314/library/subprocess.txt`, `CalledProcessError.stderr` | Stderr output of the child process if it was captured by `run()`. Otherwise, `None`. |
| Write `with closing(sqlite3.connect(path)) as connection, connection:`. `closing` | `py314/library/sqlite3.txt`, "How to use the connection context manager" | If this commit fails, or if the body of the `with` statement raises an uncaught exception, the transaction is rolled back. |

### Lints

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Fix the cause. Otherwise write `# noqa` | Google 2.1.4; Zulip mypy; `ruff/docs/linter.md`, "Line-level"; 2 more | If the reason for the suppression is not clear from the symbolic name, add an explanation. |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Write one test for each branch of | owner's decision; Cosmic ch5 and Zulip philosophy test at the edge | |
| Test a parser, a round trip or | King 2020; Hyp encode; Hyp stateful; 2 more | thoroughly testing the module’s API using fuzzing or property-based testing techniques |
| Parametrize over a list of frozen dataclass | HA agents; `pytest/doc/en/example/parametrize.rst`, "Different options for test IDs"; Pydantic AI tests; 1 more | Use `pytest.param` with an `id` parameter to name the test cases clearly. |
| Test the shell with a small fake | Cosmic ch3; Hynek mock; Zulip tests; 3 more | Tests that use mocks _tend_ to be more coupled to the implementation details |
| Keep a file of every released format | Pydantic AI tests; Zulip philosophy | verify playback without the flag, and review diffs |
| Run git without the caller's repository and | `py314/library/subprocess.txt`, "Popen Constructor" | To change only some variables, it is simpler to start from a copy of `os.environ`. |
| A program given another repository's path removes | probe: a caller's `GIT_DIR` wins over the path | |

## async-io.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Read the [opening page] first: its rules | Trio core | whenever you execute a checkpoint, you need to be prepared to handle a :exc:`Cancelled` error |

### Tasks

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Make a function `async` only when it | Trio core | If you have a function that's not calling any async functions, then you should make it synchronous. |
| Start concurrent work in an `asyncio.TaskGroup`, not | Hynek waiting; Smith go; anyio tasks; 2 more | Otherwise if one of the awaitables raises an exception, `gather()` propagates it immediately to the caller. But the remaining tasks keep running. |
| Let a task that may fail alone | Smith go | when an unhandled exception occurs in a child, Trio immediately cancels all the other tasks in the same nursery |
| Bound running tasks with `asyncio.Semaphore(n)` and queued | anyio why; `py314/library/asyncio-sync.txt`, `Semaphore` | careless use of such queues may cause runaway memory use and thus lead to out of memory errors |
| Close an async generator that a loop | `py314/library/asyncio-dev.txt`, "Close asynchronous generators explicitly"; Trio core "Finalization" | It is recommended to manually close the *asynchronous generator*. |
| Keep a reference to every task and | Hynek waiting; Smith go; `py314/library/asyncio-task.txt`, `create_task` | Also note that you must keep track of your tasks, otherwise they may get garbage-collected |
| What was read before an `await` can | Trio core; Pydantic AI concurrency; `py314/library/asyncio-task.txt`, `Task` | or for another task to run and `rearrange some state out from under you |

### Deadlines

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Put one `asyncio.timeout(seconds)` around every whole request. | Smith timeouts; Trio core; `py314/library/asyncio-task.txt`, `timeout` | if a malicious or misbehaving server sends at least 1 byte every 10 seconds, then our `requests` call above will keep resetting its timeout |
| Catch both `TimeoutError` and `httpx.TimeoutException` around it | `py314/library/asyncio-task.txt`, `timeout` | can only be caught *outside* of the context manager |
| A deadline cancels the wait, not the | anyio threads; `py314/library/subprocess.txt`, `Popen.communicate` | Note, however, that the thread will still continue running – only its outcome will be ignored. |
| A deadline fires once: give an `await` | Trio core "Cancellation semantics" | since our timeout already fired, it wouldn't fire again, and at this point our application would lock up forever |
| Never swallow `CancelledError`: `except BaseException` raises again | anyio cancellation; anyio why; `py314/library/asyncio-task.txt`, "Task cancellation" | Always reraise the cancellation exception if you catch it. |
| In synchronous code compare `time.monotonic()` after each | Airflow; `py314/library/time.txt`, `monotonic`; Smith timeouts | `time.monotonic()` for durations, not `time.time()`. |

### Blocking work

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Call nothing that blocks in `async def`. | HA async; `py314/library/asyncio-dev.txt`, "Running Blocking Code" | can only detect the `open` call and cannot detect the blocking reads and writes |
| Run a long computation in `asyncio.to_thread` to | anyio processes; `py314/library/concurrent.futures.txt`, `ProcessPoolExecutor` | When you need to run CPU intensive code, worker processes are better than threads |

### Transactions

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Roll back on `BaseException`: a deadline arrives | Cosmic ch6; `py314/library/asyncio-task.txt`, "Task cancellation"; Trio core "Cancellation semantics"; 1 more | we prefer to roll back by default |
| Finish writes that belong together in one | `py314/library/asyncio-task.txt`, `shield` | Save a reference to tasks passed to this function, to avoid a task disappearing mid-execution. |

### A core that waits

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Also called sans-I/O. Where the program waits | Sans-I/O; h11 connection `next_event` | does not block or wait for any form of I/O |

### Tests

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| Order tasks in a test by events | Sentry tests; Pydantic AI tests | Never assert right after starting work, or after a fixed sleep. |

## modernization.md

| Rule | Sources | Quote from the first |
| --- | --- | --- |
| `requires-python` decides what the code may use | `ty/docs/python-version.md`, head | ensuring that features and symbols only available in newer Python versions are not used |
| 3.13 \| `asyncio.Queue.shutdown` \| a sentinel for | anyio why; `py314/library/asyncio-queue.txt`, `shutdown` | was upgraded in Python 3.13 to support the notion of shutting down |
| 3.13 \| `warnings.deprecated` \| a warning written | `py314/library/warnings.txt`, `deprecated` | Added in version 3.13: See PEP 702. |
| 3.13 \| `strict=True` for `itertools.batched(items, n)` \| | `py314/library/itertools.txt`, `batched` | Changed in version 3.13: Added the *strict* option. |
| 3.14 \| annotations that name later classes | HA agents; `py314/library/annotationlib.txt`, head; `py314/whatsnew/3.14.txt`, "`from __future__ import annotations`" | annotations can reference names defined later in the module without quoting them or using `from __future__ import annotations` |
| 3.14 \| `Path.copy`, `Path.move` \| `shutil` | `py314/library/pathlib.txt`, "Copying, moving and deleting" | Added in version 3.14. |
| 3.14 \| `uuid.uuid7()` for ids that sort | `py314/library/uuid.txt`, `uuid7` | guarantee monotonicity within a millisecond |
| 3.14 \| `compression.zstd` \| a dependency | `py314/library/compression.zstd.txt`, head | Added in version 3.14. |
| 3.14 \| `Executor.map(…, buffersize=n)` \| submitting everything | `py314/library/concurrent.futures.txt`, `Executor.map` | Changed in version 3.14: Added the *buffersize* parameter. |
| 3.15 \| `frozendict` in a frozen dataclass | `py315/whatsnew/3.15.txt` | It does not allow modification after creation. |
| 3.15 \| `sentinel("MISSING")`, compared with `is`, for | `peps/peps/pep-0661.rst`, "Specification" | Checking if a value is such a sentinel *should* be done using the `is` operator |
| 3.15 \| `TaskGroup.cancel()` \| an exception that | `py315/library/asyncio-task.txt`, `TaskGroup.cancel` | The task group context manager will exit *without* `asyncio.CancelledError` being raised. |
| 3.15 \| `lazy import x` \| an | `peps/peps/pep-0810.rst`, "Abstract" | defer the loading and execution of a module until the first time the imported name is used |
| ruff formats `except (A, B):` for 3.14 | HA agents; `peps/peps/pep-0758.rst`, "Abstract" | Python 3.14 explicitly allows `except TypeA, TypeB:` without parentheses. Never flag this as an issue. |

## Names of the sources

| Name | Where |
| --- | --- |
| `peps/` | `python/peps` e003f7d7 |
| `typing/` | `python/typing` 8e4590e7 |
| `pydantic/` | `pydantic/pydantic` v2.14.4 |
| `hypothesis/` | `HypothesisWorks/hypothesis` v6.179.0 |
| `pytest/`, `pytest-asyncio/` | `pytest-dev/pytest` 9.2.0, `pytest-dev/pytest-asyncio` v1.5.0 |
| `uv/`, `ruff/`, `ty/` | `astral-sh/uv` 0.13.9, `astral-sh/ruff` 0.17.6, `astral-sh/ty` 0.0.107 |
| Airflow | `apache/airflow` 0d61704, `AGENTS.md` |
| anyio | `agronholm/anyio` ba743cf, `docs/` |
| attrs why | https://www.attrs.org, "Why not … Pydantic?" |
| Bernhardt FCIS, Bernhardt Boundaries | https://www.destroyallsoftware.com, "Functional Core, Imperative Shell", "Boundaries" |
| Cosmic | `cosmicpython/book` d4522c4, "Architecture Patterns with Python" |
| Django style | `django/django` bb4be85, `docs/internals/contributing/writing-code/coding-style.txt` |
| Google | `google/styleguide` c0dac57, `pyguide.md` |
| h11, h2 | `python-hyper/h11` db194cf, `python-hyper/h2` f9a8eae |
| HA agents, HA knowledge | `home-assistant/core` 9a449f3, `AGENTS.md` and its integration skill |
| HA guidelines, HA async | `home-assistant/developers.home-assistant` 50b5188 |
| Hyp | https://hypothesis.works/articles/ |
| Hypothesis command | `HypothesisWorks/hypothesis` 8028226, `.claude/commands/hypothesis.md` |
| Hynek | https://hynek.me/articles/ |
| Itamar fakes | https://pythonspeed.com, "why you should use verified fakes" |
| King 2019, King 2020 | `guides/rust/reference/lexi-lambda`, "Parse, don't validate", "Names are not type safety" |
| Ned mocks | https://nedbatchelder.com, "Why your mock still doesn't work" |
| Okken | `guides/python/reference`, "Python Testing with pytest" |
| OpenStack | https://security.openstack.org/guidelines/ |
| OWASP | `OWASP/CheatSheetSeries` 46b98eb |
| Pydantic AI | `pydantic/pydantic-ai` 5d719e8, `AGENTS.md`, `agent_docs/` |
| ruff agents | `astral-sh/ruff` 5efba1a, `AGENTS.md` |
| Sans-I/O | https://sans-io.readthedocs.io |
| Sentry | `getsentry/sentry` 118ddba, `AGENTS.md`, `src/AGENTS.md`, `tests/AGENTS.md`, `docs/python-typing.md` |
| Smith go, Smith timeouts | https://vorpus.org/blog/, "Notes on structured concurrency", "Timeouts and cancellation for humans" |
| Tin | https://threeofwands.com, "Why I use attrs instead of pydantic" |
| Trio core | `python-trio/trio` 057924c, `docs/source/reference-core.rst` |
| Zulip | `zulip/zulip` c34b907, `AGENTS.md`, its path rules, code style, mypy and testing pages |
