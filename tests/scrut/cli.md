---
shell: tests/scrut/fixture
---

# The cli package

`cli` holds `scrut`: the shell a scrut document names in its frontmatter, which starts each block
without the variables git exports to its hooks, then exports the suite's environment and builds
its fixtures, so a suite run from a hook builds its fixture repositories where it means to.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ mkdir -p suites && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.cli\n' >suites/gens.ncl && gens_sync suites | outcomes && tail -n 1 suites/tests/scrut/fixture
   1 tests/scrut/fixture created
   1 tests/scrut/fixture.md created
exec /bin/bash "$@"
```

gens writes the shell without the executable bit scrut needs to start it; the project sets the
bit once and commits it, and git keeps it.

```scrut
$ test -x suites/tests/scrut/fixture || echo not executable
not executable
```

```scrut
$ chmod +x suites/tests/scrut/fixture && gens_sync suites --check && echo clean
clean
```

`fixture.md` is the project's first document, written once: it names the shell and plants the
variables a hook exports before starting it.

```scrut
$ (cd suites && scrut test tests/scrut/fixture.md | tail -n 1)
Result: 1 document(s) with 1 testcase(s): 1 succeeded, 0 failed and 0 skipped
```

## A suite run from a hook

Git points a hook at the repository it runs for, as `GIT_DIR`. A suite run there with the shell
creates its fixture repository in its own directory in every block.

```scrut
$ git init -q other && { printf -- '---\nshell: tests/scrut/fixture\n---\n\n'; cat "$TESTDIR/fixtures/git-blocks.md.in"; } >suites/tests/scrut/opted-in.md && other="$PWD/other/.git" && (cd suites && GIT_DIR="$other" scrut test tests/scrut/opted-in.md >/dev/null) && run cat suites/tests/scrut/seen
.git
.git
```

Without it, scrut starts each block from its own environment: an `unset` holds for one block,
and the second writes into the hook's repository.

```scrut
$ mkdir -p bare/tests && cp "$TESTDIR/fixtures/git-blocks.md.in" bare/tests/inherited.md && (cd bare && GIT_DIR="$other" scrut test tests/inherited.md >/dev/null) && run cat bare/tests/seen
.git
<ROOT>/other/.git
```

## The suite's environment and fixtures

The shell exports `scrut.environment` and runs `scrut.fixtures` before every block, so a value
holds in each block and a fixture that checks for itself is built once.

```scrut
$ printf '& { scrut.environment.GREETING = "hello from $PWD", scrut.fixtures.seed = "[ -f seeded ] || echo built >>seeded" }\n' >>suites/gens.ncl && gens_sync suites >/dev/null && printf -- '---\nshell: tests/scrut/fixture\n---\n\n```scrut\n$ echo "$GREETING" | sed "s|$PWD|<dir>|"\nhello from <dir>\n```\n\n```scrut\n$ cat seeded\nbuilt\n```\n' >suites/tests/scrut/environment.md && (cd suites && scrut test tests/scrut/environment.md | tail -n 1)
Result: 1 document(s) with 2 testcase(s): 2 succeeded, 0 failed and 0 skipped
```

## A suite of the project's own place

The shell joins the suites at `scrut.dir`; gens keeps the bit when a sync rewrites it.

```scrut
$ test -x suites/tests/scrut/fixture && echo executable
executable
```

```scrut
$ printf '& { scrut.dir = "spec" }\n' >>suites/gens.ncl && gens_sync suites | outcomes
   1 spec/fixture created
   1 spec/fixture.md created
   1 tests/scrut/fixture removed
   1 tests/scrut/fixture.md released
```
