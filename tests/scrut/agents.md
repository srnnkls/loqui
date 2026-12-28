---
shell: tests/scrut/fixture
---

# The agents package: lint

`agents` lints the pages agents read, with satz and henia, on the reading paths a project names. These projects name no harness, so it does nothing else.

```scrut
$ source "$TESTDIR"/_setup.sh && lint() { (cd docs && bash -c "$(hooks . | jq -r --arg step "$1" '."pre-commit".steps[$step].check') --format json" 2>/dev/null) | jq -r '.[] | "\(.path):\(.line) \(.rule)"'; [ "${PIPESTATUS[0]}" = 0 ]; } && echo ready
ready
```

A project with a skill in an old form: it repeats itself, and links to a page that is gone.

```scrut
$ load agents/docs docs && git init -q docs && git -C docs add skills tests && git -C docs ls-files
skills/deploy/SKILL.md
skills/review/SKILL.md
tests/links.md
```

It names no reading path, so the package brings neither tool and no step.

```scrut
$ load agents/no-path docs && gens_sync docs >/dev/null && ls docs/satz.toml docs/henia.toml docs/.satz 2>/dev/null; hooks docs | jq -c '."pre-commit".steps | keys' && pins docs 'satz|henia|fas'
["gens","tool-lock","workflows"]
{}
```

A named path gets a satz step, and henia reads the pages of every path.

```scrut
$ load agents/two-paths docs && gens_sync docs >/dev/null && ls docs/satz.toml docs/henia.toml docs/.satz/lint/agents.md && hooks docs | jq -c '."pre-commit".steps | keys, .henia.glob, ."satz-deploy".glob'
docs/.satz/lint/agents.md
docs/henia.toml
docs/satz.toml
["gens","henia","satz-deploy","satz-review","satz-rules","tool-lock","workflows"]
["skills/deploy/**/*.md","skills/review/**/*.md","henia.toml"]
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
$ load agents/excluded docs && gens_sync docs >/dev/null && lint satz-deploy && echo clean && lint henia
clean
skills/deploy/SKILL.md:14 broken-link
skills/deploy/SKILL.md:14 relative-skill-link
[1]
```

A path whose globs match no page passes; the lint does not fall back to the whole directory.

```scrut
$ load agents/missing-pages docs && gens_sync docs >/dev/null && lint satz-gone && lint henia && echo clean
clean
```

A page's own limit joins the package's in `satz.toml`, and every other page keeps the 600 words.

```scrut
$ load agents/own-limit docs && gens_sync docs >/dev/null && yq -p toml -o json -I0 '.lint.config.over-budget' docs/satz.toml && (cd docs && satz lint test >/dev/null) && echo tested
{"max-paragraph":80,"max-page":{".md":600,"skills/deploy/SKILL.md":900}}
tested
```

## Web links

A project that names no page for the link check gets no workflow, task or lychee.

```scrut
$ link_check() { ls docs/lychee.toml docs/.github/workflows/links.yml 2>/dev/null; yq -p toml -o json docs/mise.toml | jq -c '[(.tasks // {} | has("links")), (.tools | has("lychee"))]'; } && load agents/no-path docs && gens_sync docs >/dev/null && link_check
[false,false]
```

Named pages get all three; the task reads those pages, without the excluded ones.

```scrut
$ load agents/links docs && gens_sync docs >/dev/null && link_check && (cd docs && lychee() { cat; } && export -f lychee && bash -c "$(yq -p toml '.tasks.links.run' mise.toml)")
docs/.github/workflows/links.yml
docs/lychee.toml
[true,true]
skills/deploy/SKILL.md
skills/review/SKILL.md
```

The project sets the sites to skip and the time.

```scrut
$ load agents/links-own-site docs && gens_sync docs >/dev/null && yq -p toml -o json -I0 '.exclude' docs/lychee.toml && yq -o json -I0 '.on' docs/.github/workflows/links.yml
["^https://example\\.com/"]
{"schedule":[{"cron":"17 5 * * 3"}],"workflow_dispatch":null}
```

Without pages again, the next sync removes them.

```scrut
$ load agents/no-path docs && gens_sync docs >/dev/null && link_check
[false,false]
```
