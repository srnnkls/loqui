---
shell: .loqui/scrut/shell
---

# The cli package

`cli` holds `scrut`: the shell a scrut document names in its frontmatter, which starts each block
without the variables git exports to its hooks, so a suite run from a hook builds its fixture
repositories where it means to instead of in the repository running it.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ mkdir -p suites && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.cli\n' >suites/gens.ncl && gens_sync suites | outcomes && cmp suites/.loqui/scrut/shell "$registry/gens/cli/shell.sh" && echo same
   1 .loqui/scrut/shell created
same
```

gens writes the shell without the executable bit scrut needs to start it; the project sets the
bit once and commits it, and git keeps it.

```scrut
$ test -x suites/.loqui/scrut/shell || echo not executable
not executable
```

```scrut
$ chmod +x suites/.loqui/scrut/shell && gens_sync suites --check && echo clean
clean
```

## A suite run from a hook

Git points a hook at the repository it runs for, as `GIT_DIR`. A suite run there with the shell
creates its fixture repository in its own directory in every block.

```scrut
$ git init -q other && mkdir -p suites/tests && { printf -- '---\nshell: .loqui/scrut/shell\n---\n\n'; cat "$TESTDIR/fixtures/git-blocks.md.in"; } >suites/tests/opted-in.md && other="$PWD/other/.git" && (cd suites && GIT_DIR="$other" scrut test tests/opted-in.md >/dev/null) && run cat suites/tests/seen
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

## A shell of the project's own

gens keeps the bit when a sync rewrites the shell, as when a project sets its own at
`scrut.shell` in `gens.ncl`.

```scrut
$ printf '& { scrut.shell = "#!/bin/bash\\nexec /bin/bash \\"$@\\"\\n" }\n' >>suites/gens.ncl && gens_sync suites | outcomes && test -x suites/.loqui/scrut/shell && echo executable
   1 .loqui/scrut/shell replaced
executable
```
