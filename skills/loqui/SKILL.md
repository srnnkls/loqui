---
name: loqui
description: |
  Access language-specific coding guidelines from loqui. Use when implementing code and needing patterns, style guidance, or best practices for Python, Go, Rust, Zig, Bash, or Emacs Lisp.
metadata:
  type: generic
henia:
  resources:
    package:
      gens/: gens/
      guides/: guides/
  provides:
    code.style.bash: {path: guides/bash/README.md}
    code.style.elisp: {path: guides/elisp/README.md}
    code.style.go: {path: guides/go/README.md}
    code.style.python: {path: guides/python/README.md}
    code.style.rust: {path: guides/rust/README.md}
    code.style.zig: {path: guides/zig/README.md}
    scope.bootstrap.bash: {path: gens/common/README.md}
    scope.bootstrap.elisp: {path: gens/common/README.md}
    scope.bootstrap.go: {path: gens/common/README.md}
    scope.bootstrap.python: {path: gens/common/README.md}
    scope.bootstrap.rust: {path: gens/rust/README.md}
    scope.bootstrap.zig: {path: gens/common/README.md}
    code.validation.go: {command: go vet ./... && go build ./...}
    code.validation.rust: {command: cargo clippy --workspace --all-targets -- -D warnings && cargo build --workspace}
  targets:
    codex:
      openai:
        interface:
          display_name: Loqui
          short_description: Apply the canonical loqui skill workflow
          default_prompt: Use $loqui for the requested task.
---

# Loqui

:::head

## The Four Rules

1. Model the domain in types and functions: a type for each concept, in the domain's own words, and code grouped by domain feature.
2. Make illegal states unrepresentable: a type for each state, with exactly the data that state has.
3. Parse, don't validate: input becomes a domain type once, at the boundary.
4. Functional core, imperative shell: a decision is a pure function; the shell reads input and the clock, calls it, and carries out the result.

Then read the language's page before you write its code: `henia show loqui/guides/python/README.md`, or `go`, `rust`, `zig`, `bash`, `elisp` in the place of `python`.

Set a project up with `henia show 'loqui/gens/common/README.md#start-a-project'`.

In every language:

- Build behavior from functions, values and small interfaces, not class hierarchies.
- Report expected failures in the language's own form, with their cause; swallow none.
- Give state that outlives a call one owner and pass it, not a module-level variable.

### Fix lint causes

Fix a finding at its cause. An exception names one rule at the smallest scope and the reason; only an adapter's file names its rules once, at the top.

### Hermetic tests

A test sees only what it sets up: its own directories, clock and environment, also for the tools it runs.

:::
