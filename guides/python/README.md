---
paths: "**/*.py, **/pyproject.toml"
---

# Python Style Guide

Put the four rules before everything else here, before the style of existing code and convenience. They hold for the code the task touches; name what breaks them elsewhere and leave it. Where one does not seem to fit, decide yourself, stay as close to it as the case allows, and say so in your report.

Read [async](async-io.md) before code that awaits, repeats a failed request or waits, and [versions](modernization.md) before you raise `requires-python` or use a name newer than 3.12. Run everything through `uv run`, add packages with `uv add`, and name a one-file script's dependencies in its `# /// script` block. Check with `hk check --all`; without the python package with `uv run ruff check`, `uv run ruff format --check`, `uv run ty check --error-on-warning` and `uv run pytest`.

## 1. Model the domain in types and functions

- Give each id and name the domain tells apart a `NewType`, which checks nothing, or a dataclass that does where not every value is legal; `UserId = int` separates nothing. Type a fixed set of texts as `Literal` or an enum, not as `str`.
- Write every value as `@dataclass(frozen=True, kw_only=True)`, with `tuple` and `frozenset` inside, and a dict typed as `Mapping`: a list in it can still change.
- Write each workflow as functions from one state to the next. A method of a value needs only `self` and its arguments and returns the next state or a derived value; everything else is a module function.
- Write a class for a value, for state that changes between calls and only through its methods, or for an adapter's configuration, not as a namespace.
- Subclass only exceptions, `Protocol`, `Enum` and a base that a library asks for.
- Give each feature that decides something a pure module, its core. Code that only passes data on, such as a client for one API, has none.

## 2. Make illegal states unrepresentable

- Write one type per state with exactly the data that state has, not a status field beside fields that may be `None`. Join them, `type Parcel = Stored | Returned`, only where one of several can occur; a function takes the one state it needs. A fact that rules out no transition stays a `bool` field.
- Overwrite the old state at once, `parcels[key] = stored.extended()`: it stays usable, and nothing reports a dropped result. A refused transition raises, and the old one stays in place. Delete one after the call: `parcels.pop(key).collect(code)` loses a parcel that refuses.
- Where one operation may only follow another, let the second take a type that only the first returns. Python hides no constructor, so search for other calls of it in review.
- Take a union apart with `match`, name every variant with keyword patterns, and end with `case _: assert_never(parcel)`. Without that line ty misses a forgotten variant in a function that returns nothing. Over a union that a library or a server extends, let `case _:` skip or report.
- Give a domain field but a tag no default, and use `dataclasses.replace` only where every other field stays. Both leave out a field added later without a word, and ty checks no argument of `replace`.
- Prefer `first: Shelf, rest: tuple[Shelf, ...]` to a check for "not empty". Store no fact twice: compute a total in a property.
- Write two modes as an enum, not as a `bool` argument, a keyword-only one included.

```python
class ParcelError(Exception):
    """A step that a parcel refuses."""


class WrongCodeError(ParcelError):
    def __init__(self, tracking: TrackingNumber) -> None:
        super().__init__(tracking)
        self.tracking = tracking

    @override
    def __str__(self) -> str:
        return f"wrong pickup code for parcel {self.tracking}"


@dataclass(frozen=True, kw_only=True)
class Opening:
    """The code has matched, so the door may open: the locker driver takes one."""

    compartment: Compartment


@dataclass(frozen=True, kw_only=True)
class Stored:
    tracking: TrackingNumber
    compartment: Compartment
    code: PickupCode = field(repr=False)

    def collect(self, presented: PickupCode) -> Opening:
        if presented != self.code:
            raise WrongCodeError(self.tracking)
        return Opening(compartment=self.compartment)
```

## 3. Parse, don't validate

- Parse once, at the boundary, into a type whose `__post_init__` refuses what can never be legal; the annotation alone checks nothing at run time. A limit that may change is the decision's. Match a text with `re.fullmatch`: `$` lets a last newline pass. A check that returns `bool` or `None` loses what it learned, and `int(value or 80)` makes bad input legal.
- Check nothing again behind the parser, and let no `dict[str, Any]` past the reader.
- Point a `TypeAdapter` at the domain's own dataclasses for a file that only this program writes: they stay free of Pydantic, and their `__post_init__` runs. Each variant of a union carries its tag, `stage: Literal["stored"] = "stored"`.
- Read what others write or edit into a frozen Pydantic record in the adapter, and convert it there, an older format too. The core has no Pydantic.
- Read a foreign format no more precisely than its owner promises: an id that comes as text stays text, and a tag that may be new goes through `Discriminator(tag)` with a record for the rest, which the conversion makes a variant such as `Unknown`; `Field(discriminator=…)` takes `Literal` only.
- Validate a list from others entry by entry and report the entry that does not parse: skipped with `continue` it is lost without a word, and in one `tuple[Row, ...]` it refuses all the rest.
- Set `extra="forbid"` on every record of a file the project itself defines, the inner ones too, and on no other: there a misspelled key otherwise counts as a missing one. The `config` of a record does not reach the records inside it.
- Write `limit: int | None` without a default for a key that must be there. With `= None` a missing key and `null` are the same.
- Pass `strict=True` to `validate_json` where a wrong type would hide a fault: Pydantic reads `"12"` and `true` as numbers and `5` as a time. For `tomllib` write `Field(strict=True)` on the field, since a strict `validate_python` refuses every `dict`. Take `AwareDatetime`, and refuse a naive result of `datetime.fromisoformat`.
- Compare a number from outside with a constant before it sizes anything, and as `if not 0 <= rate <= 1: raise`: `if rate < 0 or rate > 1` lets NaN pass, which JSON and Pydantic accept. A slice never fails, `data[0:4]` of two bytes returns two, and an index of −1 takes the last item.
- Walk input of unknown depth with a stack, `stack.extend(reversed(node.children))`. `json.loads` raises `RecursionError` on deep nesting, which `except ValueError` misses.

```python
# Written by hand for this program, so other keys and tags are errors.
@dataclass(frozen=True, kw_only=True, config=ConfigDict(extra="forbid"))
class StoreRecord:
    action: Literal["store"]
    tracking: str
    compartment: int


@dataclass(frozen=True, kw_only=True, config=ConfigDict(extra="forbid"))
class ReturnRecord:
    action: Literal["return"]
    tracking: str


type EventRecord = Annotated[StoreRecord | ReturnRecord, Field(discriminator="action")]
EVENTS: TypeAdapter[tuple[EventRecord, ...]] = TypeAdapter(tuple[EventRecord, ...])


def read_events(path: Path) -> tuple[Event, ...]:
    try:
        return tuple(event(record) for record in EVENTS.validate_json(path.read_bytes()))
    except (ValidationError, ParcelError) as error:
        raise EventFileError(path, str(error)) from error
```

## 4. Functional core, imperative shell

- Hand a decision every value it needs, the current time, random values and settings included. It returns what to do, or what else it needs.
- Let the functions of a core take and return data only: no `Protocol`, `Callable`, open file or coroutine. No lint reports a clock, a read or an adapter's import there.
- Let the shell branch only on what the core returned, on whether its own I/O failed, and on `--dry-run` or the user's answer to a plan. The default and the limits of a setting are decisions as well.
- Describe what the shell needs of an object as a `Protocol`, and only for a second implementation. A fake that tests the shell is one.
- Make every decision that could call a write off before the write. Writes that belong together come out as one plan, which `--dry-run` prints.
- What was read can change before the write, and `exists()` is out of date at once. Hold one lock from the read to the write, or a transaction that locks at the read: `BEGIN IMMEDIATE` in SQLite, where `with connection` begins only at the first write, `SELECT … FOR UPDATE` elsewhere. Where nothing can be locked so long, read and decide again under the lock, or write `UPDATE … WHERE version = ?` and count the rows.
- Write a file that is read again under another name and move it into place whole, `temporary.replace(path)`, or `path.hardlink_to(temporary)`, which raises `FileExistsError`: a run cut off in `write_text` leaves half a file. Lock a file that is never replaced.
- Change no module-level dict or list, and put no `@cache` around a function that reads a file. Read settings in a function that the entry point calls, none at import.
- Where the running program waits for the next attempt, or something else arrives meanwhile, write [a core that waits](async-io.md#a-core-that-waits). One that tries once per run keeps the count in its saved state.
- Move existing code one decision at a time out from between its read and its write.

```text
src/lockers/
├── __init__.py
├── py.typed
├── cli.py              # parses arguments, wires, reports errors
├── names.py            # types several features share
├── parcels.py          # core of one feature: types and decisions; imports no adapter
├── parcels_file.py     # its adapter: I/O and records; imports parcels, cli.py imports it
└── reminders/          # a feature with several of either is a package, not models/ or services/
    └── __init__.py     # re-exports the core's public names in __all__; others import from here
tests/                  # every directory has an __init__.py
├── unit/test_parcels.py
└── integration/test_parcels.py    # drives the command
```

Name a module for its subject, not `utils`. Split one where a part performs I/O or a second feature needs it, not for its length.

## Errors

- Raise the feature's one exception with a sentence, `ParcelError(f"no parcel {tracking}")`, where every caller only reports it. Write a subclass with its data as attributes for a failure that a caller handles in a way of its own. Hand its every argument, by position, to `super().__init__` and build the text in `__str__`: otherwise it cannot be unpickled, and a process pool breaks on it. Write no frozen dataclass as an exception.
- Return failures as values only to collect a batch, concurrent tasks or all errors of one input, and to hand them to a core that waits.
- Catch where the program retries, adds context or reports, and chain with `raise … from error`; let the rest pass through.
- Catch the one failure you expect, `except FileNotFoundError`, around the one call that raises it. `except OSError: return None`, `continue` in a loop over files and `suppress(Exception)` turn a failure into "nothing there". So do `glob`, `rglob` and `walk`, which skip a directory they cannot read: where a missing file matters, use `root.walk(on_error=…)` with a function that raises.
- Name the operation and the file: only an `OSError` of `open` carries its path, one of a later write, such as a full disk, does not, nor do `JSONDecodeError`, `UnicodeDecodeError` and `ValidationError`.
- Hold a secret as `field(repr=False)`, in a record that is only read as `SecretStr`, which is written as asterisks. A `ValidationError` prints the whole input: set `hide_input_in_errors=True` in the `config` of the outermost record, for a collection in `TypeAdapter(tuple[Login, ...], config=ConfigDict(…))`; on a record inside it does nothing, and `error.errors()` holds the input in any case. Compare a token from a network with `hmac.compare_digest` on bytes. Create a file for one with `open(path, "x", opener=…)` and mode `0o600`.
- Read an operation's contract before a retry: a timeout does not say that nothing happened.

## Input and output

- Write results with `sys.stdout.write`; the gate refuses `print`. End quietly when the reader has gone: put these writes and a `flush` into a `try` of their own, and on `BrokenPipeError` point the descriptor of `stdout` at `os.devnull`. Around the whole program it would hide a broken socket.
- Log through `logging.getLogger(__name__)`; only the entry point configures logging.
- Pass `encoding="utf-8"` to every `open`, `read_text` and `write_text`.
- Refuse a name from outside unless `root.resolve() in (root / name).resolve().parents`: an absolute one replaces `root`, and `..` leaves it.
- Sort what comes from a `set` or `Path.iterdir`, and give a query an `ORDER BY` that ends with a unique column.
- Limit what a read over a network collects: `read(limit + 1)`, or count the chunks of a stream. `read(n)` of an `asyncio.StreamReader` returns what has arrived so far.
- Capture stderr and add `error.stderr` to the report of a `CalledProcessError`, whose text leaves it out.
- Write `with closing(sqlite3.connect(path)) as connection, connection:`. `closing` closes and drops what is not committed; the second `connection` commits.

## Lints

- Fix the cause. Otherwise write `# noqa: CODE` or `# ty: ignore[rule]` on the line, for an adapter `# ruff: noqa: CODE` once at the top, with a reason that says why the code is right. `cast` needs the same. A rule wrong for the whole project goes off in `gens.ncl`: `ruff.lint.ignore = loqui.python.ruff.lint.ignore @ ["CODE"]`; a plain list replaces the package's.

## Tests

- Write one test for each branch of a decision, and for each limit one on it and one on either side. Write the expected value out.
- Test a parser, a round trip or an invariant with Hypothesis, a state machine with `RuleBasedStateMachine`. Draw valid data, `st.builds(Compartment, number=st.integers(1, 40))`, instead of filtering, limit it only where the type does, build state inside the test, and pin an input that once failed with `@example`.
- Parametrize over a list of frozen dataclass cases, `ids=lambda case: case.id`.
- Test the shell with a small fake that fails when an effect stays undone. It matches the `Protocol` without inheriting from it. Where a call into a library must be asserted, use `create_autospec(Service, instance=True)`; `Mock(spec=…)` takes wrong arguments.
- Keep a file of every released format and read each in a test. Read a changed snapshot before you accept it.
- Run git without the caller's repository and settings:

```python
def git_environment() -> dict[str, str]:
    local = subprocess.run(
        ["git", "rev-parse", "--local-env-vars"], capture_output=True, text=True, check=True
    ).stdout.split()
    return {name: value for name, value in os.environ.items() if name not in local} | {
        "XDG_CONFIG_HOME": os.devnull,
        "GIT_CONFIG_GLOBAL": os.devnull,
        "GIT_CONFIG_NOSYSTEM": "1",
        "GIT_AUTHOR_NAME": "Test",
        "GIT_AUTHOR_EMAIL": "test@example.invalid",
        "GIT_AUTHOR_DATE": "2026-01-01T00:00:00Z",
        "GIT_COMMITTER_NAME": "Test",
        "GIT_COMMITTER_EMAIL": "test@example.invalid",
        "GIT_COMMITTER_DATE": "2026-01-01T00:00:00Z",
    }
```

A program given another repository's path removes the same variables and sets none.
