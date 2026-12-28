# loqui

*Build with consequence*  
*Code with eloquence and style*

> *loquī* • present active infinitive of *loquor*; third conjugation
>
> Pronunciation: /ˈɫɔ.kʷiː/ (Classical), /ˈlɔː.kʷi/ (Ecclesiastical)
>
> to speak, to talk, to say

The root gives us *eloquence*, *colloquial*, *loquacious*, and *soliloquy*.

## About

Modern language guidelines for the age of AI. Opinionated style guides that help both humans and AI assistants write better code.

## Layout

| Path | Holds |
| --- | --- |
| `guides/<language>/` | the language guide, starting at `README.md`, and its reference snapshots in `reference/` |
| `gens/<language>/` | the language's [gens](https://github.com/srnnkls/gens) package: strict lint, format and gate configuration for projects |
| `gens/ruff/`, `gens/ty/` | the two tools of the python package, each a package of its own |
| `gens/common/` | the gate every project gets, and the [setup guide](gens/common/README.md) |
| `gens/ci/` | the CI packages: `github-actions` writes the workflow that runs the gate on GitHub Actions |
| `gens/cli/` | the command-line test packages: `scrut` starts each block of a scrut suite without git's hook environment, in a home of its own |
| `gens/git/` | the git packages: `hk` runs the gate, `gh-settings` holds the default branch to CI's gate checks |
| `gens/agents/` | the [agent packages](gens/agents/README.md): `henia` installs the loqui skill and the fas hooks into each harness, `fas` holds the rules they run, `satz` and `henia` lint the text agents read, and lychee checks web links once a week |
| `gens.ncl` | the gens registry's name and package directories, and loqui's own gate as a gens project |
| `skills/loqui/` | the agent skill serving the guides and packages |

A package keeps each setting under the tool it configures, by the tool's own name: `satz.reading-paths` and `henia.harnesses` of the `agents` package, `cargo-deny` of the `rust` package. A package holds a field of its own name only when it is itself one tool, as `ruff` or `hk`. [The packages suite](tests/scrut/packages.md#names) lists those.

## Resources

[Phora](https://github.com/srnnkls/phora) manages reference snapshots under `guides/<language>/reference/`, declared in `phora.toml` and pinned in `phora.lock`. [mise.toml](mise.toml) pins the Phora version. Git mirrors live in Phora's cache; URL sources are integrity-pinned by digest:

```sh
mise install github:srnnkls/phora
mise exec -- phora sync --frozen
```

Advance every source with `mise exec -- phora update`, or one source with `mise exec -- phora update <source>`.

The Rust collection in `guides/rust/reference/` includes API Guidelines, Rust Design Patterns, Idiomatic Rust, and these language and implementation references:

| Source | Local directory | Useful for studying |
| --- | --- | --- |
| [The Rust Book](https://github.com/rust-lang/book) | `rust-book/` | Ownership, lifetimes, traits, and language fundamentals |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | `ripgrep/` | CLI and library boundaries, ownership, builders, and streaming I/O |
| [redb](https://github.com/cberner/redb) | `redb/` | Transaction APIs, typed tables, storage, and durability |
| [Tokio](https://github.com/tokio-rs/tokio) | `tokio/` | Async tasks, synchronization, cancellation, and runtime design |
| [Pragmatic Rust Guidelines](https://github.com/microsoft/rust-guidelines) | `microsoft-rust-guidelines/` | Rules for libraries and services, with their reasons |
| [str0m](https://github.com/algesten/str0m), [h11](https://github.com/python-hyper/h11) | `str0m/`, `h11/` | Protocols that perform no I/O |
| [Serde](https://github.com/serde-rs/serde) | `serde/` | Trait contracts, borrowed deserialization, visitors, and derive macros |

[Sources of the Rust rules](guides/rust/references.md) names the source of every rule and where the sources differ from the guide.

Use these implementations as contextual examples when assessing the guides; their choices reflect different API and performance requirements. The manifest excludes upstream symlink aliases while retaining their target files. These snapshots are intended for source review; building upstream packages may require restoring those aliases.

`mise exec -- phora verify` checks deployed contents against the recorded digests. These trees are Git-ignored; commit manifest and lock changes to make additions reproducible.

## Web links

`mise run links` checks every web link and its anchor with [lychee](https://github.com/lycheeverse/lychee), as `.github/workflows/links.yml` does each Monday. It stays out of the gate: a site that is down blocks no commit.

## Languages

- *[Python](guides/python/)* — One type per state, input parsed once at the boundary, decisions in modules without I/O
- *[Go](guides/go/)* — One type per state, input parsed once at the boundary, decisions in packages without I/O
- *[Rust](guides/rust/)* — One type per state, parsers at the boundary, decisions in cores without I/O
- *[Zig](guides/zig/)* — One type per state, input parsed once at the boundary, decisions in modules without I/O
- *[Bash](guides/bash/)* — One variable per state, input parsed once at the boundary, decisions in functions that only print
- *[Emacs Lisp](guides/elisp/)* — One struct per state, input parsed once at the boundary, decisions in functions without editor effects

## Principles

These guides share common themes:

- *Clear naming and documentation* — Use precise names and document behavior, contracts, and non-obvious decisions
- *Composition over inheritance* — Even in languages that support inheritance
- *Feature-based organization* — Group by domain, not technical layer
- *Parse at boundaries* — Accept permissive input, convert to strict types immediately
- *Explicit over implicit* — Make intent clear through code structure
- *Fix lint causes* — An exception is specific, explained, and reports itself once stale
