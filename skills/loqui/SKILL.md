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
    code.validation.rust: {command: cargo clippy --all-targets -- -D warnings && cargo build}
  targets:
    codex:
      openai:
        interface:
          display_name: Loqui
          short_description: Apply the canonical loqui skill workflow
          default_prompt: Use $loqui for the requested task.
---

# Loqui

Language guidelines for writing code with eloquence and style.

---

:::head

## The Four Rules

Code written under these guides must follow all four. They outrank the rest of the guides, the style of existing code, and convenience; a change that breaks one is not done. When a rule cannot hold, stop and ask before writing the code.

1. Functional core, imperative shell. Every decision is a pure function that takes values and returns the decision. Domain code performs no I/O, reads no clock, and takes no interface that stands in for either; the shell reads, calls the decision, and acts on the result. Details: [explicit side effects](#explicit-side-effects).
2. Illegal states cannot be built. Each state is its own type and carries only the data that state has. No flag beside optional fields, no combination of values that means nothing. Details: [model the domain in types](#model-the-domain-in-types).
3. Parse, don't validate. Input becomes a domain type once, at the boundary, or it is rejected there. No `is_valid` check whose result is thrown away, no second check inside. Details: [parse at boundaries](#parse-at-boundaries).
4. Write the language itself. No other language's idioms in its syntax: Rust is not C or C++ with a borrow checker. Details: the language's README.

Before writing Rust, read [its four rules](guides/rust/README.md#the-four-rules) and [domain modeling](guides/rust/domain.md). Before writing another language, read its README.

:::

## Location

Read the guidelines with `henia show`:

```bash
henia show loqui/guides/{language}/README.md
```

Read the relevant language README first, then follow its topic links with the same address prefix.

---

## Languages

| Language | Read |
|----------|------|
| Python | `henia show loqui/guides/python/README.md` |
| Go | `henia show loqui/guides/go/README.md` |
| Rust | `henia show loqui/guides/rust/README.md` |
| Zig | `henia show loqui/guides/zig/README.md` |
| Bash | `henia show loqui/guides/bash/README.md` |
| Emacs Lisp | `henia show loqui/guides/elisp/README.md` |

---

## Structure

Each language has a guide and a gens package:

```
guides/{language}/
├── README.md            # Overview, core principles, anti-patterns checklist
├── quality.md           # Naming, comments, documentation conventions
├── composition.md       # Structuring behavior (classes/functions/modules)
├── modules.md           # Package structure, organization, public APIs
├── errors.md            # Error handling patterns
└── ...                  # Additional language-specific resources
gens/{language}/         # The gens package projects merge for strict lint and gate configuration
```

`gens/common/README.md` covers setting a project up with the packages.

Start with the README for the working model, priorities, invariants, and topic map. For Zig async/I/O,
read `henia show loqui/guides/zig/async-io.md` and verify APIs against the consuming project's
pinned compiler; do not substitute remembered APIs from another Zig release.

---

## Principles

Shared across all languages. Each language guide works a principle out in its own idiom; the links lead there.

### Naming over comments

Spend 5x more time on names than on comments; a comment records only what no name can carry.

Python [5x rule](guides/python/quality.md#the-5x-rule-naming-over-comments) · Rust [naming](guides/rust/quality.md#naming) · Go [naming](guides/go/quality.md#naming-and-organization) · Zig [naming](guides/zig/quality.md#naming-and-layout) · Emacs Lisp [comments](guides/elisp/quality.md#keep-comments-sparse-and-structural)

### Composition over inheritance

Build behavior from functions, values and small interfaces; never share behavior through class hierarchies or the constructs that imitate them.

Python [no behavioral inheritance](guides/python/composition.md#no-behavioral-inheritance-except-exceptions) · Rust [`Deref` is not inheritance](guides/rust/traits.md#conversions-and-extension-traits) · Go [embedding is not inheritance](guides/go/composition.md#interfaces-and-constructors) · Zig [tagged unions and direct calls](guides/zig/design.md#compose-around-the-domain) · Emacs Lisp [EIEIO only for domain dispatch](guides/elisp/domain-types.md#choose-structs-eieio-or-maps-by-semantics)

### Feature-based organization

Group code by domain feature, not technical layer; within a feature, dependencies point toward its pure core, and adapters depend on the feature.

Python [features](guides/python/modules.md#feature-based-organization-not-layer-based), [dependency flow](guides/python/modules.md#dependencies-flow-inward-within-a-feature) · Rust [modules and crates](guides/rust/modules.md#modules-and-crates), [crate split](guides/rust/domain.md#split-the-crates) · Go [layout and names](guides/go/modules.md#layout-and-names), [visibility and dependencies](guides/go/modules.md#visibility-and-dependencies) · Zig [organize by feature](guides/zig/design.md#compose-around-the-domain) · Emacs Lisp [files and features](guides/elisp/modules.md#align-files-features-and-dependency-direction), [toward the domain](guides/elisp/composition.md#organize-dependencies-toward-the-domain)

### Model the domain in types

Make illegal states unrepresentable: distinct states are distinct types, and a value of the type is proof of its validity.

Python [illegal states](guides/python/domain-types.md#make-illegal-states-unrepresentable), [DDD through types](guides/python/domain-types.md#domain-driven-design-through-types) · Rust [one type per state](guides/rust/domain.md#give-each-state-its-own-type), [exhaustive matches](guides/rust/domain.md#match-exhaustively), [newtypes](guides/rust/types.md#newtypes-and-representation) · Go [domain types](guides/go/composition.md#domain-types-and-boundaries) · Zig [encode the domain](guides/zig/invariants.md#encode-the-domain) · Emacs Lisp [variants](guides/elisp/domain-types.md#model-variants-explicitly), [DDD](guides/elisp/domain-types.md#domain-driven-design-in-elisp)

### Parse at boundaries

Accept permissive input at the edge and convert it to strict types once; inside, trust the type instead of re-checking it.

Python [parse, don't validate](guides/python/domain-types.md#parse-dont-validate) · Go [parse at the boundary](guides/go/composition.md#domain-types-and-boundaries) · Rust [parse at the boundary](guides/rust/domain.md#parse-at-the-boundary), [wire shapes](guides/rust/domain.md#keep-wire-shapes-in-the-adapter), [validate once](guides/rust/errors.md#validate-once-preserve-the-invariant) · Zig [parse at the boundary](guides/zig/invariants.md#parse-at-the-boundary), [external bytes](guides/zig/memory.md#bytes-at-external-boundaries) · Emacs Lisp [parse at the boundary](guides/elisp/domain-types.md#parse-at-the-boundary)

### Explicit errors

Expected failure is part of the contract, in the language's idiom: typed exceptions in Python, error values in Rust, Go and Zig, conditions in Emacs Lisp. Failures carry their cause and are never silently swallowed.

Python [exceptions](guides/python/errors.md#exceptions-are-the-default) · Rust [expected failures](guides/rust/errors.md#expected-failures-and-context), [error types](guides/rust/errors.md#choose-error-types-by-caller-needs) · Go [wrapping](guides/go/errors.md#identity-and-wrapping), [panics](guides/go/errors.md#panics-and-recovery) · Zig [failure semantics](guides/zig/invariants.md#define-failure-semantics) · Emacs Lisp [conditions](guides/elisp/errors.md#define-a-package-condition-hierarchy), [optional work](guides/elisp/errors.md#reserve-ignore-errors-for-truly-optional-work) · Bash [error handling](guides/bash/reference/scripts.md#error-handling)

### Explicit side effects

Keep a functional core of value-in, value-out code; I/O, clocks, randomness and environment access live at named edges.

Python [pure domain, adapters](guides/python/composition.md#rendereradapter-pattern), [async boundaries](guides/python/async-io.md#keep-async-boundaries-explicit) · Rust [decide, then act](guides/rust/domain.md#decide-first-then-act), [no I/O in the domain](guides/rust/domain.md#keep-io-out-of-the-domain) · Go [effects at the edges](guides/go/composition.md#package-state-and-effects), [initialization](guides/go/composition.md#optional-values-and-initialization) · Zig [policy apart from effects](guides/zig/design.md#compose-around-the-domain), [effects outside comptime](guides/zig/comptime.md#generate-bounded-data-keep-effects-outside) · Emacs Lisp [functional core](guides/elisp/composition.md#build-a-functional-core-inside-the-runtime), [effects as data](guides/elisp/composition.md#return-effects-as-data-when-coordination-grows), [UI effects](guides/elisp/state-effects.md#keep-ui-effects-at-commands)

### No global mutable state

State that outlives a call has one owner and is passed explicitly; no module-level mutable values or hidden singletons.

Python [classes for state](guides/python/composition.md#only-create-classes-for-mutable-and-encapsulated-state), [module constants](guides/python/modules.md#module-level-constants) · Rust [owned state](guides/rust/README.md#keep-mutable-state-owned) · Go [package state](guides/go/composition.md#package-state-and-effects), [mutable data](guides/go/composition.md#ownership-of-mutable-data) · Zig [state ownership](guides/zig/memory.md#state-ownership-in-the-api), [state transitions](guides/zig/design.md#centralize-state-transitions) · Emacs Lisp [runtime state](guides/elisp/modules.md#separate-options-from-mutable-runtime-state)

### Explicit over implicit

Dependencies, conversions and contracts are named where they are used; nothing important happens by convention alone.

Python [public APIs](guides/python/modules.md#explicit-public-apis) · Rust [ownership contract](guides/rust/README.md#express-the-ownership-contract) · Go [main defaults](guides/go/README.md) · Zig [core rules](guides/zig/README.md#core-rules) · Emacs Lisp [lexical binding](guides/elisp/modernization.md#lexical-binding-is-still-explicit)

### Hermetic tests

A test sees only what it sets up: its own temporary directories, clock and environment. A tool a test runs, such as git, runs in that environment too, apart from whatever invoked the suite: the variables a calling git exports (`git rev-parse --local-env-vars`) removed, user and system configuration off, a fixed identity. A run from a git hook, a rebase or another machine is then the same run.

Rust [fixtures](guides/rust/test.md#run-external-tools-apart-from-the-caller) · Python [subprocesses](guides/python/test.md#run-external-tools-apart-from-the-caller) · Go [subprocesses](guides/go/test.md#run-external-tools-apart-from-the-caller) · Zig [child processes](guides/zig/test.md#run-external-tools-apart-from-the-caller) · Emacs Lisp [processes](guides/elisp/test.md#run-external-tools-apart-from-the-caller)

### Fix lint causes

A finding is fixed at its cause. An exception is the last resort: it names one rule at the smallest scope, states why the code is right as written, and reports itself once stale. An exception for a tool's own defect names the tool, the rule and the upstream issue. A rule wrong for the whole project is turned off once in the project's lint configuration, with its reason; blanket and file-wide suppressions are never used.

Rust [lint policy](guides/rust/quality.md#lint-policy) · Python [lint exceptions](guides/python/quality.md#lint-exceptions) · Go [lint exceptions](guides/go/quality.md#lint-exceptions) · Emacs Lisp [byte-compiler warnings](guides/elisp/quality.md#make-byte-compiler-warnings-fail) · Bash [ShellCheck exceptions](guides/bash/reference/scripts.md#shellcheck-exceptions)

---

## Related

- `implement` - Generic implementation methodology
- `test` - TDD workflow
- `code` - Code domain (references loqui for compliance review)
