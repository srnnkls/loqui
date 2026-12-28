---
shell: tests/scrut/fixture
---

# The agents package: harnesses

`henia` writes the loqui skill and the fas hooks of each harness into the project's `henia.toml`,
and `fas` the rules fas evaluates in them, into `.fas/rules/loqui/`.

```scrut
$ source "$TESTDIR"/_setup.sh && edit() { jq --arg cwd "$PWD/demo" --arg file "$PWD/demo/$1" '.cwd = $cwd | .tool_input.file_path = $file' "$TESTDIR/fixtures/harnesses/edit.json" | fas eval --harness claude --config demo/.fas/rules --global-config "$PWD/no-global" | jq -c '.hookSpecificOutput | [.permissionDecision, (.additionalContext // "" | split("`")[1])]'; } && echo ready
ready
```

```scrut
$ load harnesses/both demo && gens_sync demo >/dev/null && ls demo/henia.toml demo/.fas/rules/loqui
demo/henia.toml

demo/.fas/rules/loqui:
loqui.cue
```

`henia.toml` depends on the loqui skill and wires `fas eval` into every hook event fas serves, for
Claude Code and Codex; `henia sync` merges them into `.claude/settings.json` and
`.codex/config.toml`, and hk runs it after each checkout and merge.

```scrut
$ yq -p toml -o json -I0 '.dependencies' demo/henia.toml && yq -p toml -o json -I0 '[.harness | to_entries[] | {"harness": .key, "artifacts": .value.artifacts, "events": (.value.config.hooks | keys | length), "commands": ([.value.config.hooks[][].hooks[].command] | unique)}]' demo/henia.toml && hooks demo | jq -c 'with_entries(select(.key | startswith("post-")))'
{"loqui":{"branch":"main","repo":"srnnkls/loqui","skills":["loqui"]}}
[{"harness":"claude","artifacts":["skills","config"],"events":10,"commands":["fas eval --harness claude"]},{"harness":"codex","artifacts":["skills","config"],"events":5,"commands":["fas eval --harness codex"]}]
{"post-checkout":{"steps":{"henia":{"check":"henia sync"}}},"post-merge":{"steps":{"henia":{"check":"henia sync"}}}}
```

The rules deny an edit to a file gens writes whole, and point an agent editing a language's files to
its loqui guide; each language package adds its guide.

```scrut
$ fas vet --config demo/.fas/rules --global-config "$PWD/no-global" 2>&1
ok: 2 rules loaded (global: 0, project: 2)
  project: loqui-gens-managed
  project: loqui-guide-python
```

```scrut
$ edit hk.pkl && edit .gens/state.ncl && edit src/app.py && edit src/main.rs && edit ty.toml
["deny",null]
["deny",null]
["allow","henia show loqui/guides/python/README.md"]
["allow",null]
["allow",null]
```

A project adds paths gens writes whole at `fas.managed`, and the gate's `fas-vet` step checks the
rules.

```scrut
$ load harnesses/managed-path demo && gens_sync demo >/dev/null && edit ty.toml && edit hk.pkl && hooks demo | jq -c '."pre-commit".steps."fas-vet"'
["deny",null]
["deny",null]
{"check":"fas vet --config .fas/rules","glob":[".fas/**"]}
```

A project names its harnesses. With reading paths beside them, `henia.toml` holds the lint too.

```scrut
$ load harnesses/claude demo && gens_sync demo >/dev/null && yq -p toml -o json -I0 '[.lint.disable, (.harness | keys)]' demo/henia.toml && pins demo 'satz|henia|fas'
[["duplicate-content","duplicate-heading"],["claude"]]
{"github:srnnkls/fas":"0.1.0-alpha.15","github:srnnkls/henia":"0.1.5","github:srnnkls/satz":"0.3.1"}
```

```scrut
$ load harnesses/unknown demo && gens_sync demo | head -n 1
error: missing field `cursor`
```
