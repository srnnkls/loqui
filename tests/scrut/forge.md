# The forge package

`forge` holds `github`: the repository ruleset that requires the workflow job `loqui-gate` on the
default branch, the task applying it, and the gate step holding the workflows to it.

```scrut
$ source "$TESTDIR"/_setup.sh && forge() { (cd forged && PATH="$OLDPWD/bin:$PATH" GH_RULESETS="$OLDPWD/rulesets.tsv" uv run --quiet --script .loqui/forge/github.py "$1" .github/rulesets/loqui-gate.json "${@:2}" 2>&1); } && echo ready
ready
```

```scrut
$ mkdir -p forged && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.forge\n& { license = { id = "Mit", holder = "Ada Vos", year = "2026" } }\n' >forged/gens.ncl && gens_sync forged | outcomes | grep -E 'rulesets|forge'
   6 .github/rulesets/loqui-gate.json created
   1 .loqui/forge/github.py created
   1 .loqui/hk/forge.pkl created
```

The ruleset is the request body of GitHub's ruleset API: one required check, from GitHub Actions,
on the default branch, with nobody to bypass it.

```scrut
$ yq -o json '{"bypass": .bypass_actors, "branch": .conditions.ref_name.include, "checks": .rules[0].parameters.required_status_checks}' forged/.github/rulesets/loqui-gate.json
{
  "bypass": [],
  "branch": [
    "~DEFAULT_BRANCH"
  ],
  "checks": [
    {
      "context": "loqui-gate",
      "integration_id": 15368
    }
  ]
}
```

## The gate job

Without a workflow job reporting `loqui-gate`, the required check never reports and every pull
request waits.

```scrut
$ forge check
gate-job: loqui-gate: 0 workflow jobs report it, not one
[1]
```

A gate job a failure could skip, that misses a job, or that ignores the results lets a red
workflow merge.

```scrut
$ mkdir -p forged/.github/workflows && printf 'on:\n  pull_request:\n    paths: [src/**]\njobs:\n  test:\n    runs-on: ubuntu-latest\n    steps:\n      - run: "true"\n  lint:\n    runs-on: ubuntu-latest\n    steps:\n      - run: "true"\n  loqui-gate:\n    needs: test\n    runs-on: ubuntu-latest\n    steps:\n      - run: echo done\n' >forged/.github/workflows/ci.yml && forge check
gate-job: .github/workflows/ci.yml: job 'loqui-gate': a paths filter on pull_request leaves the check unreported
gate-job: .github/workflows/ci.yml: job 'loqui-gate': it lacks `if: always()`, so a failed job skips it and the skip passes
gate-job: .github/workflows/ci.yml: job 'loqui-gate': it does not need lint
gate-job: .github/workflows/ci.yml: job 'loqui-gate': no step reads `needs.*.result`, so it passes whatever the jobs did
[1]
```

The rust package's seeded `ci.yml` carries a gate job that passes.

```scrut
$ cp "$registry/rust/gens/ci.yml" forged/.github/workflows/ci.yml && forge check && echo gated
gated
```

Two jobs reporting the check leave GitHub to pick one.

```scrut
$ cp forged/.github/workflows/ci.yml forged/.github/workflows/copy.yml && forge check; rm forged/.github/workflows/copy.yml
gate-job: loqui-gate: 2 workflow jobs report it, not one
```

## Applying the ruleset

`mise run loqui:protect` creates the ruleset, or updates the repository's one of the same name;
here a stand-in `gh` answers the lookups and `--dry-run` prints the request.

```scrut
$ mkdir -p bin && printf '#!/bin/sh\ncase "$1" in\n  repo) echo adavos/demo ;;\n  api) cat "$GH_RULESETS" ;;\nesac\n' >bin/gh && chmod +x bin/gh && : >rulesets.tsv && forge apply --dry-run
POST repos/adavos/demo/rulesets < .github/rulesets/loqui-gate.json
```

```scrut
$ printf '7\tother\n42\tloqui gate\n' >rulesets.tsv && forge apply --dry-run
PUT repos/adavos/demo/rulesets/42 < .github/rulesets/loqui-gate.json
```

```scrut
$ printf '42\tloqui gate\n43\tloqui gate\n' >rulesets.tsv && forge apply --dry-run
apply: adavos/demo has 2 rulesets named 'loqui gate'; remove all but one
[1]
```
