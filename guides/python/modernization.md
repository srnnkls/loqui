---
paths: "**/pyproject.toml, **/*.py"
---

# Python: versions

`requires-python` decides what the code may use; ty and ruff report what is newer. Raise it only when asked.

| Since | Use | Instead of |
|---|---|---|
| 3.13 | `asyncio.Queue.shutdown` | a sentinel for each worker |
| 3.13 | `warnings.deprecated` | a warning written by hand |
| 3.13 | `strict=True` for `itertools.batched(items, n)` | a check of the last batch |
| 3.14 | annotations that name later classes | quotes around the name, or `from __future__ import annotations`, which breaks `get_type_hints` for local classes |
| 3.14 | `Path.copy`, `Path.move` | `shutil` |
| 3.14 | `uuid.uuid7()` for ids that sort by time | a timestamp in the id |
| 3.14 | `compression.zstd` | a dependency |
| 3.14 | `Executor.map(…, buffersize=n)` | submitting everything at once |
| 3.15 | `frozendict` in a frozen dataclass | a dict typed as `Mapping` |
| 3.15 | `sentinel("MISSING")`, compared with `is`, for a value left out beside `None` | `object()` |
| 3.15 | `TaskGroup.cancel()` | an exception that ends the group |
| 3.15 | `lazy import x` | an import inside a function |

ruff formats `except (A, B):` for 3.14 as `except A, B:`. That is valid from 3.14 on and catches both.
