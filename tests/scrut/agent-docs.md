---
shell: tests/scrut/fixture
---

# The agent-docs package

`agent-docs` lints the pages agents read, with satz and henia, on the reading paths a project names.

```scrut
$ source "$TESTDIR"/_setup.sh && step() { (cd docs && bash -c "$(hooks . | jq -r --arg step "$1" '."pre-commit".steps[$step].check')" 2>&1) | grep -oE '^[^:]+:[0-9]+:[0-9]+: [a-z]+ \[[a-z-]+\]' | sort -u; [ "${PIPESTATUS[0]}" = 0 ]; } && declare_docs() { printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.agent-docs %s\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n& {\n%s\n}\n' "${2:-}" "$1" >docs/gens.ncl; } && echo ready
ready
```

A project with a skill in an old form: it repeats itself, and links to a page that is gone.

```scrut
$ git init -q docs && mkdir -p docs/skills/deploy docs/skills/review && printf -- '---\nname: deploy\ndescription: Deploy a service. Use when releasing.\n---\n\n# Deploy\n\nRun the release task from the main branch.\n\n## Summary\n\n- Run the release task from the main branch.\n\nRead [the runbook](runbook.md) first.\n' >docs/skills/deploy/SKILL.md && printf -- '---\nname: review\ndescription: Review a change. Use before merging.\n---\n\n# Review\n\nRun the release task from the main branch.\n' >docs/skills/review/SKILL.md && git -C docs add skills && echo written
written
```

It names no reading path, so the gate lints none of its pages and is green.

```scrut
$ declare_docs '' && gens_sync docs | outcomes | grep -E 'satz|henia' && hooks docs | jq -c '."pre-commit".steps | keys' && step satz-rules
   1 .satz/lint/agent-docs.md created
   2 henia.toml created
   5 satz.toml created
["gens","satz-rules","tool-lock","workflows"]
```

A named path gets a satz step, and henia reads the pages of every path.

```scrut
$ declare_docs 'agent-docs.reading-paths = { deploy = ["skills/deploy/**/*.md"], review = ["skills/review/**/*.md"] }' && gens_sync docs >/dev/null && hooks docs | jq -c '."pre-commit".steps | keys' && hooks docs | jq -c '."pre-commit".steps | .henia.glob, ."satz-deploy".glob'
["gens","henia","satz-deploy","satz-review","satz-rules","tool-lock","workflows"]
["skills/deploy/**/*.md","skills/review/**/*.md","henia.toml"]
["skills/deploy/**/*.md","satz.toml",".satz/lint/**/*.md"]
```

```scrut
$ step satz-deploy
skills/deploy/SKILL.md:10:1: warning [recap-section]
skills/deploy/SKILL.md:12:3: warning [duplicate-content]
skills/deploy/SKILL.md:12:3: warning [restated]
[1]
```

Both skills hold one sentence, and neither repeats it within its own path.

```scrut
$ step satz-review && echo clean
clean
```

```scrut
$ step henia
skills/deploy/SKILL.md:14:7: warning [broken-link]
skills/deploy/SKILL.md:14:7: warning [relative-skill-link]
[1]
```

satz leaves an excluded page alone; henia still reads it.

```scrut
$ declare_docs 'agent-docs = { reading-paths.deploy = ["skills/deploy/**/*.md"], exclude = ["skills/deploy/SKILL.md"] }' && gens_sync docs >/dev/null && step satz-deploy && echo clean && step henia
clean
skills/deploy/SKILL.md:14:7: warning [broken-link]
skills/deploy/SKILL.md:14:7: warning [relative-skill-link]
[1]
```

A path whose globs match no page passes; the lint does not fall back to the whole directory.

```scrut
$ declare_docs 'agent-docs.reading-paths.gone = ["skills/gone/**/*.md"]' && gens_sync docs >/dev/null && step satz-gone && step henia && echo clean
clean
```

A page's own limit joins the package's in `satz.toml`, and every other page keeps the 600 words.

```scrut
$ declare_docs 'satz.lint.config.over-budget = { max-page."skills/deploy/SKILL.md" = 900, max-paragraph = 80 }' && gens_sync docs >/dev/null && yq -p toml -o json -I0 '.lint.config.over-budget' docs/satz.toml && step satz-rules
{"max-paragraph":80,"max-page":{".md":600,"skills/deploy/SKILL.md":900}}
```

`ai` writes the same `henia.toml`; merged with it, the file holds both packages' values.

```scrut
$ declare_docs '' '& loqui.ai' && gens_sync docs >/dev/null && yq -p toml -o json -I0 '[.lint.disable, (.harness | keys)]' docs/henia.toml && grep -E 'henia|satz' docs/mise.toml
[["duplicate-content","duplicate-heading"],["claude","codex"]]
"github:srnnkls/henia" = "0.1.5"
"github:srnnkls/satz" = "0.3.1"
```

## Web links

A project that names no page for the link check gets no workflow, task or lychee.

```scrut
$ declare_docs '' && gens_sync docs >/dev/null && ls -d docs/.github docs/lychee.toml 2>/dev/null; grep -E 'lychee|tasks.links' docs/mise.toml || echo none
none
```

Named pages get all three; the task reads those pages, without the excluded ones.

```scrut
$ mkdir -p docs/tests && printf '[gone](https://example.com/gone)\n' >docs/tests/links.md && git -C docs add tests && declare_docs 'agent-docs.web-links = { pages = ["**/*.md"], exclude = ["tests/**"] }' && gens_sync docs | outcomes | grep -E 'links|lychee' && bash -c "cd docs && $(yq -p toml '.tasks.links.run' docs/mise.toml | sed 's/|.*//')"
   9 .github/workflows/links.yml created
   4 lychee.toml created
skills/deploy/SKILL.md
skills/review/SKILL.md
```

The project sets the sites to skip and the time.

```scrut
$ declare_docs 'agent-docs.web-links = { pages = ["**/*.md"], workflow.on.schedule = [{ cron = "17 5 * * 3" }] }, lychee.exclude = ["^https://example\\.com/"]' && gens_sync docs >/dev/null && yq -p toml -o json -I0 '.exclude' docs/lychee.toml && yq -o json -I0 '.on' docs/.github/workflows/links.yml
["^https://example\\.com/"]
{"schedule":[{"cron":"17 5 * * 3"}],"workflow_dispatch":null}
```

Without pages again, the next sync removes them.

```scrut
$ declare_docs '' && gens_sync docs >/dev/null && ls -d docs/.github docs/lychee.toml 2>/dev/null; grep -E 'lychee|tasks.links' docs/mise.toml || echo none
none
```
