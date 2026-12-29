---
shell: tests/scrut/fixture
---

# The agents package: lint

`agents` lints the pages agents read, with satz and henia, on the reading paths a project names beside its README and `docs/`. These projects name no harness, so it does nothing else.

```scrut
$ source "$TESTDIR"/_setup.sh && lint() { (cd parcel && bash -c "$(hooks . | jq -r --arg step "$1" '."pre-commit".steps[$step].check') --format json" 2>/dev/null) | jq -r '.[] | "\(.path):\(.line) \(.rule)"'; [ "${PIPESTATUS[0]}" = 0 ]; } && echo ready
ready
```

A project with pages in an old form: the README opens by naming itself, pages repeat themselves, and a skill links to a page that is gone.

```scrut
$ load agents/pages parcel && git init -q parcel && git -C parcel add README.md docs skills tests && git -C parcel ls-files
README.md
docs/releasing.md
skills/deploy/SKILL.md
skills/review/SKILL.md
tests/links.md
```

A project that names no reading path has its README and `docs/` linted, as the path `docs`.

```scrut
$ load agents/default parcel && gens_sync parcel >/dev/null && hooks parcel | jq -c '."pre-commit".steps | keys, ."satz-docs".glob, .henia.glob' && pins parcel 'satz|henia|fas'
["gens","henia","release-workflow","satz-docs","satz-rules","tool-lock","workflows"]
["README.md","docs/**/*.md","satz.toml",".satz/lint/**/*.md"]
["README.md","docs/**/*.md","henia.toml"]
{"github:srnnkls/henia":"0.1.5","github:srnnkls/satz":"0.3.1"}
```

```scrut
$ lint satz-docs
README.md:3 idle-lead
docs/releasing.md:5 recap-section
docs/releasing.md:7 duplicate-content
docs/releasing.md:7 restated
[1]
```

```scrut
$ lint henia && echo clean
clean
```

A project without either page passes.

```scrut
$ load agents/default bare && git init -q bare && gens_sync bare >/dev/null && (cd bare && hk check --all --step satz-docs --step henia >/dev/null 2>&1) && echo passed
passed
```

`docs = []` drops the path, and a package with none brings neither tool and no step.

```scrut
$ load agents/no-docs parcel && gens_sync parcel >/dev/null && ls parcel/satz.toml parcel/henia.toml parcel/.satz 2>/dev/null; hooks parcel | jq -c '."pre-commit".steps | keys' && pins parcel 'satz|henia|fas'
["gens","release-workflow","tool-lock","workflows"]
{}
```

A named path joins `docs` with a satz step of its own, and henia reads the pages of every path.

```scrut
$ load agents/two-paths parcel && gens_sync parcel >/dev/null && ls parcel/satz.toml parcel/henia.toml parcel/.satz/lint/agents.md && hooks parcel | jq -c '."pre-commit".steps | keys, .henia.glob, ."satz-deploy".glob'
parcel/.satz/lint/agents.md
parcel/henia.toml
parcel/satz.toml
["gens","henia","release-workflow","satz-deploy","satz-docs","satz-review","satz-rules","tool-lock","workflows"]
["skills/deploy/**/*.md","README.md","docs/**/*.md","skills/review/**/*.md","henia.toml"]
["skills/deploy/**/*.md","satz.toml",".satz/lint/**/*.md"]
```

```scrut
$ lint satz-deploy
skills/deploy/SKILL.md:10 recap-section
skills/deploy/SKILL.md:12 duplicate-content
skills/deploy/SKILL.md:12 restated
[1]
```

Both skills hold one sentence, and neither repeats it within its own path.

```scrut
$ lint satz-review && echo clean
clean
```

```scrut
$ lint henia
skills/deploy/SKILL.md:14 broken-link
skills/deploy/SKILL.md:14 relative-skill-link
[1]
```

satz leaves an excluded page alone; henia still reads it.

```scrut
$ load agents/excluded parcel && gens_sync parcel >/dev/null && lint satz-deploy && echo clean && lint henia
clean
skills/deploy/SKILL.md:14 broken-link
skills/deploy/SKILL.md:14 relative-skill-link
[1]
```

A path whose globs match no page passes; the lint does not fall back to the whole directory.

```scrut
$ load agents/missing-pages parcel && gens_sync parcel >/dev/null && lint satz-gone && lint henia && echo clean
clean
```

A page's own limit joins the package's in `satz.toml`, and every other page keeps the 600 words.

```scrut
$ load agents/own-limit parcel && gens_sync parcel >/dev/null && yq -p toml -o json -I0 '.lint.config.over-budget' parcel/satz.toml && (cd parcel && satz lint test >/dev/null) && echo tested
{"max-paragraph":80,"max-page":{".md":600,"skills/deploy/SKILL.md":900}}
tested
```

A page of `docs` may have any length, where a page of a named path has its limit.

```scrut
$ load agents/short-pages parcel && gens_sync parcel >/dev/null && lint satz-docs; lint satz-review
README.md:3 idle-lead
docs/releasing.md:5 recap-section
docs/releasing.md:7 duplicate-content
docs/releasing.md:7 restated
skills/review/SKILL.md:1 over-budget
[1]
```

## Web links

A project that names no page for the link check gets no workflow, task or lychee.

```scrut
$ link_check() { ls parcel/lychee.toml parcel/.github/workflows/links.yml 2>/dev/null; yq -p toml -o json parcel/mise.toml | jq -c '[(.tasks // {} | has("links")), (.tools | has("lychee"))]'; } && load agents/default parcel && gens_sync parcel >/dev/null && link_check
[false,false]
```

Named pages get all three; the task reads those pages, without the excluded ones.

```scrut
$ load agents/links parcel && gens_sync parcel >/dev/null && link_check && (cd parcel && lychee() { cat; } && export -f lychee && bash -c "$(yq -p toml '.tasks.links.run' mise.toml)")
parcel/.github/workflows/links.yml
parcel/lychee.toml
[true,true]
README.md
docs/releasing.md
skills/deploy/SKILL.md
skills/review/SKILL.md
```

The project sets the sites to skip and the time.

```scrut
$ load agents/links-own-site parcel && gens_sync parcel >/dev/null && yq -p toml -o json -I0 '.exclude' parcel/lychee.toml && yq -o json -I0 '.on' parcel/.github/workflows/links.yml
["^https://example\\.com/"]
{"schedule":[{"cron":"17 5 * * 3"}],"workflow_dispatch":null}
```

Without pages again, the next sync removes them.

```scrut
$ load agents/default parcel && gens_sync parcel >/dev/null && link_check
[false,false]
```
