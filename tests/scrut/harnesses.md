---
shell: tests/scrut/fixture
---

# The agents package: harnesses

`henia` writes the loqui skill and the fas hooks of each harness into the project's `henia.toml`,
and `fas` the rules fas evaluates in them, into `.fas/rules/loqui/`.

```scrut
$ source "$TESTDIR"/_setup.sh && eval_edit() { printf '{"hook_event_name":"PreToolUse","tool_name":"Edit","tool_input":{"file_path":"%s","old_string":"a","new_string":"b"},"session_id":"s","cwd":"%s"}' "$PWD/agents/$1" "$PWD/agents" | fas eval --harness claude --config agents/.fas/rules --global-config "$PWD/no-global" | jq -c '.hookSpecificOutput | [.permissionDecision, (.additionalContext // "" | .[0:40])]'; } && echo ready
ready
```

```scrut
$ mkdir -p agents && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.python & loqui.agents\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >agents/gens.ncl && gens_sync agents | outcomes | grep -E 'henia|fas'
   1 .fas/rules/loqui/loqui.cue created
  22 henia.toml created
```

`henia.toml` depends on the loqui skill and wires `fas eval` into every hook event fas serves, for
Claude Code and Codex; `henia sync` merges them into `.claude/settings.json` and
`.codex/config.toml`, and hk runs it after each checkout and merge.

```scrut
$ yq -p toml -o json -I0 '.dependencies' agents/henia.toml && yq -p toml -o json -I0 '[.harness | to_entries[] | {"harness": .key, "artifacts": .value.artifacts, "events": (.value.config.hooks | keys | length), "commands": ([.value.config.hooks[][].hooks[].command] | unique)}]' agents/henia.toml && hooks agents | jq -c 'with_entries(select(.key | startswith("post-")))'
{"loqui":{"branch":"main","repo":"srnnkls/loqui","skills":["loqui"]}}
[{"harness":"claude","artifacts":["skills","config"],"events":10,"commands":["fas eval --harness claude"]},{"harness":"codex","artifacts":["skills","config"],"events":5,"commands":["fas eval --harness codex"]}]
{"post-checkout":{"steps":{"henia":{"check":"henia sync"}}},"post-merge":{"steps":{"henia":{"check":"henia sync"}}}}
```

The rules deny an edit to a file gens writes whole, and point an agent editing a language's files to
its loqui guide; each language package adds its guide.

```scrut
$ fas vet --config agents/.fas/rules --global-config "$PWD/no-global" 2>&1
ok: 2 rules loaded (global: 0, project: 2)
  project: loqui-gens-managed
  project: loqui-guide-python
```

```scrut
$ eval_edit hk.pkl && eval_edit .gens/state.ncl && eval_edit src/app.py && eval_edit src/main.rs
["deny",""]
["deny",""]
["allow","Python: follow the loqui guide, `henia s"]
["allow",""]
```

A project adds paths gens writes whole at `fas.managed`, and the gate's `fas-vet` step checks the
rules.

```scrut
$ printf '& { fas.managed = loqui.agents.fas.managed @ ["ty.toml"] }\n' >>agents/gens.ncl && gens_sync agents >/dev/null && eval_edit ty.toml && hooks agents | jq -c '."pre-commit".steps."fas-vet"'
["deny",""]
{"check":"fas vet --config .fas/rules","glob":[".fas/**"]}
```

A project names its harnesses. With reading paths beside them, `henia.toml` holds the lint too.

```scrut
$ printf '& { henia.harnesses = ["claude"], agents.reading-paths.project = ["CLAUDE.md"] }\n' >>agents/gens.ncl && gens_sync agents >/dev/null && yq -p toml -o json -I0 '[.lint.disable, (.harness | keys)]' agents/henia.toml && grep -E 'satz|henia|fas' agents/mise.toml
[["duplicate-content","duplicate-heading"],["claude"]]
"github:srnnkls/fas" = "0.1.0-alpha.15"
"github:srnnkls/henia" = "0.1.5"
"github:srnnkls/satz" = "0.3.1"
```

```scrut
$ sed -i.bak 's/harnesses = \["claude"\]/harnesses = ["cursor"]/' agents/gens.ncl && gens_sync agents | head -n 1
error: missing field `cursor`
```
