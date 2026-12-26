---
shell: tests/scrut/fixture
---

# The loqui skill as a project reads it

A project depending on loqui reads the guides and package docs through `henia show`, and its
slots point at them. The package here is a committed copy of this checkout.

```scrut
$ source "$TESTDIR"/_setup.sh && loqui_package && echo ready
ready
```

The skill itself renders.

```scrut
$ henia_show loqui | head -n 1
# Loqui
```

It renders in a project that has a `head` component of its own too.

```scrut
$ mkdir -p "$consumer/.henia/components" && printf -- '---\nform: container\nbody:\n  kind: markdown\n---\n::body\n' > "$consumer/.henia/components/head.md" && henia_show loqui | head -n 1
# Loqui
```

Every language guide resolves under `guides/<language>/`.

```scrut
$ for language in bash elisp go python rust zig; do henia_show "loqui/guides/$language/README.md" | head -n 1; done
# Bash Guide
# Emacs Lisp Style Guide
# Go Style Guide
# Python Style Guide
# Rust Style Guide
# Zig Style Guide
```

The package docs resolve under `gens/<package>/`.

```scrut
$ henia_show loqui/gens/common/README.md | head -n 1 && henia_show loqui/gens/rust/README.md | head -n 1
# loqui packages
# The rust package
```

A guide's topic files resolve beside its README.

```scrut
$ henia_show loqui/guides/rust/domain.md | head -n 1 && henia_show loqui/guides/bash/platforms.md | head -n 1
# A Core That Waits (Sans-I/O)
# Bash Versions and Platforms
```

Every path the skill offers a slot resolves.

```scrut
$ sed -n 's/^    \([a-z.]*\): {path: \(.*\)}$/\1 \2/p' "$loqui_pkg/skills/loqui/SKILL.md" | while read -r slot path; do printf '%s %s\n' "$slot" "$(henia_show "loqui/$path" | head -n 1)"; done
code.style.bash # Bash Guide
code.style.elisp # Emacs Lisp Style Guide
code.style.go # Go Style Guide
code.style.python # Python Style Guide
code.style.rust # Rust Style Guide
code.style.zig # Zig Style Guide
scope.bootstrap.bash # loqui packages
scope.bootstrap.elisp # loqui packages
scope.bootstrap.go # loqui packages
scope.bootstrap.python # loqui packages
scope.bootstrap.rust # The rust package
scope.bootstrap.zig # loqui packages
```
