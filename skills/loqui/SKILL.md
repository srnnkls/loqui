---
name: loqui
description: |
  Access language-specific coding guidelines from loqui. Use when implementing code and needing patterns, style guidance, or best practices for Python, Go, Rust, Zig, Bash, or Emacs Lisp.
metadata:
  type: generic
henia:
  resources:
    package:
      bash/: bash/
      common/: common/
      elisp/: elisp/
      go/: go/
      python/: python/
      rust/: rust/
      zig/: zig/
      scripts/: bin/
  provides:
    code.style.bash: {path: bash/guides/README.md}
    code.style.elisp: {path: elisp/guides/README.md}
    code.style.go: {path: go/guides/README.md}
    code.style.python: {path: python/guides/README.md}
    code.style.rust: {path: rust/guides/README.md}
    code.style.zig: {path: zig/guides/README.md}
    scope.bootstrap.bash: {path: common/gens/README.md}
    scope.bootstrap.elisp: {path: common/gens/README.md}
    scope.bootstrap.go: {path: common/gens/README.md}
    scope.bootstrap.python: {path: common/gens/README.md}
    scope.bootstrap.rust: {path: rust/gens/README.md}
    scope.bootstrap.zig: {path: common/gens/README.md}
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

## Location

Read the guidelines with `henia show`:

```bash
henia show loqui/{language}/guides/README.md
```

Read the relevant language README first, then follow its topic links with the same address prefix.

---

## Languages

| Language | Read |
|----------|------|
| Python | `henia show loqui/python/guides/README.md` |
| Go | `henia show loqui/go/guides/README.md` |
| Rust | `henia show loqui/rust/guides/README.md` |
| Zig | `henia show loqui/zig/guides/README.md` |
| Bash | `henia show loqui/bash/guides/README.md` |
| Emacs Lisp | `henia show loqui/elisp/guides/README.md` |

---

## Structure

Each language directory follows this structure:

```
{language}/
├── guides/
│   ├── README.md        # Overview, core principles, anti-patterns checklist
│   ├── quality.md       # Naming, comments, documentation conventions
│   ├── composition.md   # Structuring behavior (classes/functions/modules)
│   ├── modules.md       # Package structure, organization, public APIs
│   ├── errors.md        # Error handling patterns
│   └── ...              # Additional language-specific resources
└── gens/                # The gens package projects merge for strict lint and gate configuration
```

`common/gens/README.md` covers setting a project up with the packages.

Start with the README for the working model, priorities, invariants, and topic map. For Zig async/I/O,
read `henia show loqui/zig/guides/async-io.md` and verify APIs against the consuming project's
pinned compiler; do not substitute remembered APIs from another Zig release.

---

## Principles

Shared across all languages. Each language guide works a principle out in its own idiom; the links lead there.

### Naming over comments

Spend 5x more time on names than on comments; a comment records only what no name can carry.

Python [5x rule](python/guides/quality.md#the-5x-rule-naming-over-comments) · Rust [naming](rust/guides/quality.md#naming) · Go [naming](go/guides/quality.md#naming-and-organization) · Zig [naming](zig/guides/quality.md#naming-and-layout) · Emacs Lisp [comments](elisp/guides/quality.md#keep-comments-sparse-and-structural)

### Composition over inheritance

Build behavior from functions, values and small interfaces; never share behavior through class hierarchies or the constructs that imitate them.

Python [no behavioral inheritance](python/guides/composition.md#no-behavioral-inheritance-except-exceptions) · Rust [`Deref` is not inheritance](rust/guides/traits.md#conversions-and-extension-traits) · Go [embedding is not inheritance](go/guides/composition.md#interfaces-and-constructors) · Zig [tagged unions and direct calls](zig/guides/design.md#compose-around-the-domain) · Emacs Lisp [EIEIO only for domain dispatch](elisp/guides/domain-types.md#choose-structs-eieio-or-maps-by-semantics)

### Feature-based organization

Group code by domain feature, not technical layer; dependencies point toward the domain core.

Python [features](python/guides/modules.md#feature-based-organization-not-layer-based), [dependency flow](python/guides/modules.md#dependencies-flow-toward-domain-core) · Rust [modules and crates](rust/guides/modules.md#modules-and-crates) · Go [layout and names](go/guides/modules.md#layout-and-names), [visibility and dependencies](go/guides/modules.md#visibility-and-dependencies) · Zig [organize by feature](zig/guides/design.md#compose-around-the-domain) · Emacs Lisp [files and features](elisp/guides/modules.md#align-files-features-and-dependency-direction), [toward the domain](elisp/guides/composition.md#organize-dependencies-toward-the-domain)

### Model the domain in types

Make illegal states unrepresentable: distinct states are distinct types, and a value of the type is proof of its validity.

Python [illegal states](python/guides/domain-types.md#make-illegal-states-unrepresentable), [DDD through types](python/guides/domain-types.md#domain-driven-design-through-types) · Rust [distinct states](rust/guides/types.md#model-distinct-states), [newtypes](rust/guides/types.md#newtypes-and-representation) · Go [domain types](go/guides/composition.md#domain-types-and-boundaries) · Zig [encode the domain](zig/guides/invariants.md#encode-the-domain) · Emacs Lisp [variants](elisp/guides/domain-types.md#model-variants-explicitly), [DDD](elisp/guides/domain-types.md#domain-driven-design-in-elisp)

### Parse at boundaries

Accept permissive input at the edge and convert it to strict types once; inside, trust the type instead of re-checking it.

Python [parse, don't validate](python/guides/domain-types.md#parse-dont-validate) · Go [parse at the boundary](go/guides/composition.md#domain-types-and-boundaries) · Rust [invariants at boundaries](rust/guides/types.md#preserve-invariants-at-boundaries), [validate once](rust/guides/errors.md#validate-once-preserve-the-invariant) · Zig [parse at the boundary](zig/guides/invariants.md#parse-at-the-boundary), [external bytes](zig/guides/memory.md#bytes-at-external-boundaries) · Emacs Lisp [parse at the boundary](elisp/guides/domain-types.md#parse-at-the-boundary)

### Explicit errors

Expected failure is part of the contract, in the language's idiom: typed exceptions in Python, error values in Rust, Go and Zig, conditions in Emacs Lisp. Failures carry their cause and are never silently swallowed.

Python [exceptions](python/guides/errors.md#exceptions-are-the-default) · Rust [expected failures](rust/guides/errors.md#expected-failures-and-context), [error types](rust/guides/errors.md#choose-error-types-by-caller-needs) · Go [wrapping](go/guides/errors.md#identity-and-wrapping), [panics](go/guides/errors.md#panics-and-recovery) · Zig [failure semantics](zig/guides/invariants.md#define-failure-semantics) · Emacs Lisp [conditions](elisp/guides/errors.md#define-a-package-condition-hierarchy), [optional work](elisp/guides/errors.md#reserve-ignore-errors-for-truly-optional-work) · Bash [error handling](bash/guides/reference/scripts.md#error-handling)

### Explicit side effects

Keep a functional core of value-in, value-out code; I/O, clocks, randomness and environment access live at named edges.

Python [pure domain, adapters](python/guides/composition.md#rendereradapter-pattern), [async boundaries](python/guides/async-io.md#keep-async-boundaries-explicit) · Rust [effects at the edges](rust/guides/README.md#keep-effects-at-the-edges) · Go [effects at the edges](go/guides/composition.md#package-state-and-effects), [initialization](go/guides/composition.md#optional-values-and-initialization) · Zig [policy apart from effects](zig/guides/design.md#compose-around-the-domain), [effects outside comptime](zig/guides/comptime.md#generate-bounded-data-keep-effects-outside) · Emacs Lisp [functional core](elisp/guides/composition.md#build-a-functional-core-inside-the-runtime), [effects as data](elisp/guides/composition.md#return-effects-as-data-when-coordination-grows), [UI effects](elisp/guides/state-effects.md#keep-ui-effects-at-commands)

### No global mutable state

State that outlives a call has one owner and is passed explicitly; no module-level mutable values or hidden singletons.

Python [classes for state](python/guides/composition.md#only-create-classes-for-mutable-and-encapsulated-state), [module constants](python/guides/modules.md#module-level-constants) · Rust [owned state](rust/guides/README.md#keep-mutable-state-owned) · Go [package state](go/guides/composition.md#package-state-and-effects), [mutable data](go/guides/composition.md#ownership-of-mutable-data) · Zig [state ownership](zig/guides/memory.md#state-ownership-in-the-api), [state transitions](zig/guides/design.md#centralize-state-transitions) · Emacs Lisp [runtime state](elisp/guides/modules.md#separate-options-from-mutable-runtime-state)

### Explicit over implicit

Dependencies, conversions and contracts are named where they are used; nothing important happens by convention alone.

Python [public APIs](python/guides/modules.md#explicit-public-apis) · Rust [ownership contract](rust/guides/README.md#express-the-ownership-contract) · Go [main defaults](go/guides/README.md) · Zig [core rules](zig/guides/README.md#core-rules) · Emacs Lisp [lexical binding](elisp/guides/modernization.md#lexical-binding-is-still-explicit)

### Hermetic tests

A test sees only what it sets up: its own temporary directories, clock and environment. A tool a test runs, such as git, runs in that environment too, apart from whatever invoked the suite: the variables a calling git exports (`git rev-parse --local-env-vars`) removed, user and system configuration off, a fixed identity. A run from a git hook, a rebase or another machine is then the same run.

Rust [fixtures](rust/guides/test.md#run-external-tools-apart-from-the-caller) · Python [subprocesses](python/guides/test.md#run-external-tools-apart-from-the-caller) · Go [subprocesses](go/guides/test.md#run-external-tools-apart-from-the-caller) · Zig [child processes](zig/guides/test.md#run-external-tools-apart-from-the-caller) · Emacs Lisp [processes](elisp/guides/test.md#run-external-tools-apart-from-the-caller)

### Fix lint causes

A finding is fixed at its cause. An exception is the last resort: it names one rule at the smallest scope, states why the code is right as written, and reports itself once stale. An exception for a tool's own defect names the tool, the rule and the upstream issue. A rule wrong for the whole project is turned off once in the project's lint configuration, with its reason; blanket and file-wide suppressions are never used.

Rust [lint policy](rust/guides/quality.md#lint-policy) · Python [lint exceptions](python/guides/quality.md#lint-exceptions) · Go [lint exceptions](go/guides/quality.md#lint-exceptions) · Emacs Lisp [byte-compiler warnings](elisp/guides/quality.md#make-byte-compiler-warnings-fail) · Bash [ShellCheck exceptions](bash/guides/reference/scripts.md#shellcheck-exceptions)

---

## Related

- `implement` - Generic implementation methodology
- `test` - TDD workflow
- `code` - Code domain (references loqui for compliance review)
