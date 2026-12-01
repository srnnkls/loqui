# loqui in CUE

Status: Decided 2026-12-01. D1–D5 as recommended.

## Summary

loqui's configuration stays in Pkl and verbatim managed files. CUE generates or checks nothing here that loqui lacks today: the hk gate reads only Pkl, the lint files repeat no fact, the one rule a CUE policy would add (actions pinned by commit) is already jactionlint's default `unpinned-uses` error, and the facts that are duplicated across the bound repositories are fixed by binding the layers they skip. Generating CI from a CUE declaration becomes worth reopening when the remote platform gate is adopted and loqui is to own each repository's CI. Every file loqui writes stays tracked; there is no tracked/untracked mode.

## Question

Should loqui's configuration, policy and generated artifacts be expressed in CUE: CI workflows, mise config, lint configs, repository settings, the gate's step set, the remote gate's platform list, replacing the Pkl templates and most of the Python runner?

Goals, each with its metric:

| # | Goal | Metric |
|---|---|---|
| G1 | One source per fact | places a fact is written |
| G2 | Policy cannot be loosened silently | ways a bound project can weaken a loqui rule without a reasoned exception |
| G3 | Distributed by loqui, not per repository | hand-written files and lines per repository |
| G4 | The effective configuration is readable in the repository | settings only in runner code or remote state |
| G5 | Protection cannot be switched off from inside; no new standing credentials | new admin-capable actors or paths |
| G6 | Few tools, fast gate, little runner code | tools added; seconds added; runner lines |
| G7 | Repositories migrate one at a time | steps per repository; coexistence |

## Prior art

- cue-lang's repositories write their workflows in CUE against `cue.dev/x/githubactions`, render them with `cue cmd gen`, commit the YAML, and fail CI when regenerating leaves the tree dirty. The shared base is a CUE module pinned per repository; five of seven repositories still pin an old base. The schema's path is "currently temporary".
- Apple's Pkl team generates the workflows of 23 repositories from a shared `pkl.impl.ghactions` package, pins actions through a lockfile, checks a clean tree, and fans out updates with scripts that open pull requests.
- projen commits generated files and marks them `linguist-generated` in a generated `.gitattributes`.
- Dagger dropped CUE: "the number one complaint from our early users was having to learn CUE", then upstream bugs including "crippling memory leaks". cue-lang's own workflow files comment out the full schema constraint because it "blows out evaluation time"; an exponential case is open against v0.18.
- CUE guarantees "an instance may never violate the constraints of its parent". Pkl's `amends` overrides a value unless the property is `fixed`.
- Repository settings: an in-repository settings file "inherently escalates anyone with push permissions to the admin role" (repository-settings/app); github/safe-settings keeps them in a central admin repository but needs an organization; OpenTofu keeps state and a second list of check names.

## Where loqui stands

- Blueprints per layer, 1,385 lines: Pkl hk fragments, TOML and YAML lint and tool configs, deployed verbatim and hash-verified by phora; scaffolds copied once. `bin/loqui` is 523 lines: about 140 transform data (writing Pkl and TOML for tools that read only those), about 135 run git, phora, mise and cargo, 170 are CLI plumbing.
- hk 2.14 reads only Pkl ("JSON configuration was removed in hk v2"), through its built-in evaluator; it needs no `pkl` binary.
- Across the 16 bound repositories: each hand-writes its gate workflow (23–67 lines); `actions/checkout` is pinned at three versions in gate workflows; gestalt and phora carry 11 unpinned `actions/checkout@v6` in cargo-dist-generated release workflows that their jactionlint config skips; 15 of 16 `hk.pkl` are hand-edited; five repositories bind only the common layer and restate language steps; dios, gestalt and phora restate the rust layer's fmt and clippy.
- jactionlint 2.7.0, run by the gate's `workflows` step, fails unpinned actions by default (`unpinned-uses`, error).
- A project loosens the gate today through `hk.pkl` edits, `hk.local.pkl`, `HK_SKIP_STEPS` in `mise.toml` `[env]` or a workflow, git config, and workflow edits.

## Design

No change of language. The duplicated facts are fixed where they are:

1. Bind the `rust-release` layer in gestalt and phora, whose release workflow pins `actions/checkout` by commit; their hand-written release workflows go.
2. Bind the language layer in each repository that restates its steps, after listing each difference from the layer (globs, flags, versions) for the owner.
3. Re-pin `actions/checkout` in the gate workflows to one version with `jactionlint update --pin-only --freeze --apply`.
4. Track every file loqui writes. Document the ignore lines for `phora.local.toml` and `phora.local.lock`, which `loqui init --local` writes on a developer's machine.

## Gains

- Checkout pins converge on one version in gate workflows and on loqui's release blueprint for releases.
- Step definitions return to the layers; five repositories gain the lints they skip.
- No tool, schema or bridge is added.

## Costs

- Per repository, binding a layer may surface lint failures to fix before it lands.
- Platforms and required check names stay in each workflow, read by hand for the ruleset convention.
- The gate's loosening paths stay open.

## Positioning

Generating CI from a typed declaration with a clean-tree check is established practice (cue-lang, Apple, projen). What a CUE declaration would add for loqui, deriving the required checks and the remote gate's platforms from the declaration that generates CI, was not found in the prior art surveyed, and its value rests on the remote gate.

## Decisions

| # | Decision | Goals | Recommendation | Rejected |
|---|---|---|---|---|
| D1 | Do not move loqui's configuration to CUE now | G1, G2, G6 | Keep Pkl for hk and verbatim managed files | All CUE: hk reads only Pkl, and a bridge over CUE-exported JSON is ignored by hk's config cache when the JSON changes; lint files would lose their comments, including the reason for each ignore. A CUE workflow policy gate: its one new rule, pinning by commit, is jactionlint's default. |
| D2 | Fix duplicated facts by binding layers and re-pinning | G1, G3 | Bind `rust-release` in gestalt and phora; list each restated layer's differences per repository for the owner; re-pin checkout in gate workflows | Re-pinning cargo-dist output by hand, which the next `dist generate` overwrites |
| D3 | Generated artifacts are tracked; no mode | G4, G7 | Track all; document the two `phora.local.*` ignore lines | An untracked mode: GitHub reads workflows only from the repository, editors and mise read lint and tool configs before loqui runs, and a loqui update should show each changed rule in its pull request |
| D4 | Repository settings by convention | G5 | Keep PR #13's convention; no tool applies settings | An applying tool now: in-repository settings escalate push to admin, safe-settings needs an organization |
| D5 | Reopen CI generation from CUE with the remote gate | G1, G3 | Revisit when the remote platform gate is adopted, together with whether loqui owns each repository's CI | Generating now: the declaration covers 7 of 16 workflows, and its main gain feeds an unbuilt gate |

## Pain points

| Pain point | Answer |
|---|---|
| "is there something to bootstrap ci better (jactionlint maybe?)" | jactionlint pins actions (`update --pin-only --freeze`) and fails unpinned ones; the layers carry the rest (D2). Generated CI waits for D5. |
| "a central place for repo settings that loqui then applies, not a command" | Convention for now (D4); an applying tool holds admin rights. |
| "probably this is dangerous..." | D4. |
| "I think loqui should be all cue" | Not now (D1); hk bounds it to Pkl. |
| tracked or untracked generated files | Tracked, no mode (D3). |

## Open questions

- Loosening paths of the gate (`hk.pkl` edits, `hk.local.pkl`, `HK_SKIP_STEPS`, git config): which loqui can close, in any language.
- hk does not reload files a config `read()`s; worth reporting upstream before any data-driven step set.
- Deriving required check names from a workflow, including `include`/`exclude` as GitHub expands them, if the ruleset convention becomes a tool.
- A CUE declaration's shape if D5 reopens: project data must not add steps (a project file in the fragments' package can), and generated YAML must be a fixed point of `jactionlint --fix` (`persist-credentials`, version comments).

## Sources

- cue-lang workflows: https://github.com/cue-lang/cue-py (internal/ci/github/workflows.cue); GitHub Actions schema guide: https://cue.dev/docs/getting-started-with-github-actions-cue/; CUE issue #4540: https://github.com/cue-lang/cue/issues/4540
- Pkl: https://pkl-lang.org/blog/how-we-manage-github-actions.html; hk configuration: https://hk.jdx.dev/configuration.html; hk v2 migration: https://hk.jdx.dev/migration-v2
- projen generated attributes: https://github.com/projen/projen/blob/main/.gitattributes; generated files: https://brianschiller.com/blog/2025/10/14/read-only-and-generated-files/
- Dagger on CUE: https://news.ycombinator.com/item?id=46265956, https://dagger.io/blog/ending-cue-support
- Repository settings: https://github.com/repository-settings/app, https://github.com/github/safe-settings, https://github.com/integrations/terraform-provider-github/issues/2317
