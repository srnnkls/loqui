---
shell: tests/scrut/fixture
---

# Parts of a package

`hk`, `gh-settings`, `github-actions`, `satz`, `henia`, `fas` and `lychee` are parts:
a project takes one as a field, without the rest of its package, and its own settings still reach it.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

## github-actions

The workflow comes without `ci`, with the project's matrix and setup step in it.

```scrut
$ load parts/workflow workflow && gens_sync workflow >/dev/null && yq -o json -I0 '.jobs.gate | [.strategy.matrix.os, [.steps[].run | select(. == "echo*")]]' workflow/.github/workflows/ci.yml
[["ubuntu-latest"],["echo pdf"]]
```

## gh-settings

`inputs.checks` names the checks a merge waits for, here those of a project with a CI of its own.

```scrut
$ load parts/settings settings && gens_sync settings >/dev/null && yq -o json -I0 '.rulesets[0] | [.enforcement, [.rules[0].parameters.required_status_checks[].context]]' settings/.github/settings.yml && pins settings gh-settings
["evaluate",["test"]]
{"github:noirbizarre/gh-settings":"0.3.0"}
```

The part has no checks of its own: without the input the sync fails.

```scrut
$ load parts/settings-unfilled unfilled && gens_sync unfilled | head -n 1
error: missing definition for `checks`
```

An input the part does not have fails the sync too.

```scrut
$ load parts/settings-misspelt misspelt && gens_sync misspelt | grep 'extra field `'
       extra field `check`
```

`git` fills the input from `github-actions.checks`; without `ci`, the sync names the package that
sets it.

```scrut
$ load parts/settings-without-ci lonely && gens_sync lonely | grep -o 'loqui.ci fills it'
loqui.ci fills it
```

## hk

hk comes with its pin and its installation, and takes the project's steps.

```scrut
$ load parts/hk gate && gens_sync gate | outcomes
   1 hk.pkl created
   2 mise.toml created
```

```scrut
$ hooks gate | jq -c '."pre-commit", .check, .fix | .steps.mdbook'
{"check":"mdbook build","fix":"mdbook fix"}
{"check":"mdbook build","fix":"mdbook fix"}
{"fix":"mdbook fix"}
```

A project's own `release.yml` is linted like its other workflows.

```scrut
$ workflow_lint() { (cd gate && hk check --all --step workflows --step release-workflow 2>&1) | sed -nE 's/^\.github.*\[(.*)\]$/\1/p' | sort | uniq -c; return "${PIPESTATUS[0]}"; }
```

```scrut
$ load parts/hk-own-release gate && git init -q gate && git -C gate add . && workflow_lint
   1 artipacked
   1 cache-poisoning
   1 concurrency-limits
   2 excessive-permissions
   2 missing-timeout
   4 unpinned-uses
[1]
```

The one cargo-dist generates is left alone, whatever arbitre would find in it.

```scrut
$ load parts/hk-dist-release gate && git -C gate add . && workflow_lint && ! (cd gate && arbitre .github/workflows/release.yml >/dev/null 2>&1) && echo "left alone"
left alone
```

A language package brings hk along, so its steps run without `common`.

```scrut
$ load parts/python-alone python && gens_sync python >/dev/null && hooks python | jq -c '."pre-commit".steps | keys' && pins python '^hk$'
["gens","python-format","python-ruff","python-ty","release-workflow","tool-lock","workflows"]
{"hk":"2.14.0"}
```

## satz, henia, fas and lychee

`satz` lints `docs` and the reading paths the project names, with its own limit; it brings no henia and sets
up no harness.

```scrut
$ load parts/satz form && gens_sync form >/dev/null && ls form/henia.toml form/.fas 2>/dev/null; yq -p toml -o json -I0 '.lint.config."over-budget"' form/satz.toml && hooks form | jq -c '."pre-commit".steps | keys' && pins form 'satz|henia|fas'
{"max-page":{".md":600,"SKILL.md":900}}
["gens","release-workflow","satz-deploy","satz-docs","satz-rules","tool-lock","workflows"]
{"github:srnnkls/satz":"0.3.1"}
```

`henia` checks links and metadata, and installs nothing while its input names no hook.

```scrut
$ load parts/henia links && gens_sync links >/dev/null && yq -p toml -o json -I0 '.' links/henia.toml && hooks links | jq -c '[."pre-commit".steps | keys, has("post-checkout")]'
{"lint":{"disable":["duplicate-content","duplicate-heading","unprovided-slot"]}}
[["gens","henia","release-workflow","tool-lock","workflows"],false]
```

`fas` writes its rules for the harnesses its input names, with the project's own path in them.

```scrut
$ load parts/fas rules && gens_sync rules >/dev/null && jq --arg cwd "$PWD/rules" --arg file "$PWD/rules/ty.toml" '.cwd = $cwd | .tool_input.file_path = $file' "$TESTDIR/fixtures/harnesses/edit.json" | fas eval --harness claude --config rules/.fas/rules --global-config "$PWD/no-global" | jq -r '.hookSpecificOutput.permissionDecision' && pins rules 'satz|henia|fas'
deny
{"github:srnnkls/fas":"0.1.0-alpha.17"}
```

`lychee` checks the web links of the pages the project names, with its own links to skip.

```scrut
$ load parts/lychee web && gens_sync web >/dev/null && ls web/.github/workflows && yq -p toml -o json -I0 '.exclude' web/lychee.toml && yq -p toml '.tasks.links.run' web/mise.toml && pins web 'satz|henia|fas|lychee'
links.yml
["^https://example\\.com/"]
git ls-files -- ':(glob)**/*.md' | lychee --no-progress --files-from -
{"lychee":"0.24.2"}
```

## Other packages

ruff is no part: taken as a field it brings loqui's values, and the project's settings do not reach it.

```scrut {timeout: 20s}
$ load parts/ruff ruff && gens_sync ruff >/dev/null; yq -p toml '.line-length' ruff/ruff.toml
100
```
