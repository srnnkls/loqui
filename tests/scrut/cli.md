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
$ load cli/suites suites && gens_sync suites | outcomes && tail -n 1 suites/tests/scrut/fixture
   1 tests/scrut/fixture created
   1 tests/scrut/fixture.md created
exec "${SCRUT_DEFAULT_SHELL:-/bin/bash}" "$@"
```

gens writes the shell executable, as scrut needs to start it.

```scrut
$ test -x suites/tests/scrut/fixture && gens_sync suites --check && echo executable
executable
```

`fixture.md` is the project's first document, written once: it names the shell and plants the
variables a hook exports before starting it.

```scrut
$ (cd suites && scrut test tests/scrut/fixture.md | tail -n 1)
Result: 1 document(s) with 2 testcase(s): 2 succeeded, 0 failed and 0 skipped
```

The shell starts the bash scrut would, `SCRUT_DEFAULT_SHELL` when set.

```scrut
$ bash="$TESTDIR/fixtures/cli/other-bash" && SCRUT_DEFAULT_SHELL="$bash" suites/tests/scrut/fixture -c 'echo block' | sed "s|$bash|<other-bash>|"
started by <other-bash>
block
```

## A home of the block's own

The shell starts every block with `HOME` and the XDG directories in `$TMPDIR/env`, one per document.

```scrut
$ suites/tests/scrut/fixture -c 'echo "$HOME"; echo "$XDG_CONFIG_HOME"'
*/env (glob)
*/env/.config (glob)
```

A block never reads the user's git configuration.

```scrut
$ GIT_CONFIG_GLOBAL="$TESTDIR/fixtures/cli/user.gitconfig" suites/tests/scrut/fixture -c 'git config user.name'
scrut
```

It commits on `main`.

```scrut
$ suites/tests/scrut/fixture -c 'git init -q home-repo && git -C home-repo branch --show-current'
main
```

## A suite run from a hook

Git points a hook at the repository it runs for, as `GIT_DIR`. A suite run there with the shell
creates its fixture repository in its own directory in every block.

```scrut
$ load cli/suites-hook suites && git init -q other && other="$PWD/other/.git" && (cd suites && GIT_DIR="$other" scrut test --match-markdown '*.md.in' tests/scrut/opted-in.md.in >/dev/null) && run cat suites/tests/scrut/seen
.git
.git
```

Without it, scrut starts each block from its own environment: an `unset` holds for one block,
and the second writes into the hook's repository.

```scrut
$ load cli/bare bare && (cd bare && GIT_DIR="$other" scrut test --match-markdown '*.md.in' tests/inherited.md.in >/dev/null) && run cat bare/tests/seen
.git
<ROOT>/other/.git
```

## The suite's environment and fixtures

The shell exports `scrut.environment` and runs `scrut.fixtures` before every block, so a value
holds in each block and a fixture that checks for itself is built once.

```scrut
$ load cli/suites-environment suites && gens_sync suites >/dev/null && (cd suites && scrut test --match-markdown '*.md.in' tests/scrut/environment.md.in | tail -n 1)
Result: 1 document(s) with 2 testcase(s): 2 succeeded, 0 failed and 0 skipped
```

## A suite of the project's own place

The shell joins the suites at `scrut.dir`.

```scrut
$ load cli/suites-elsewhere suites && gens_sync suites | outcomes && test -x suites/spec/fixture && echo executable
   1 spec/fixture created
   1 spec/fixture.md created
   1 tests/scrut/fixture removed
   1 tests/scrut/fixture.md removed
executable
```
