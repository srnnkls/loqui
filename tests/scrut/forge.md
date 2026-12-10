# The forge package

`forge` holds `github`: the repository settings, for gh-settings, whose ruleset requires the
workflow job `loqui-gate` on the default branch, that job in the CI workflow, the task applying the
settings, and the gate step holding the workflows to it.

```scrut
$ source "$TESTDIR"/_setup.sh && forge() { (cd forged && uv run --quiet --script .loqui/forge/github.py "$1" .github/settings.yml "${@:2}" 2>&1); } && echo ready
ready
```

```scrut
$ mkdir -p forged && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.forge\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >forged/gens.ncl && gens_sync forged | outcomes | grep -E 'settings|forge'
   4 .github/settings.yml created
   1 .loqui/forge/github.py created
   3 .loqui/hk/layers/forge.json created
```

The ruleset requires one check, from GitHub Actions, on the default branch, with nobody to bypass
it; the workflow token reads by default and may open and approve pull requests, which release-plz
and release-please need.

```scrut
$ yq -o json -I0 '.actions' forged/.github/settings.yml && yq -o json '.rulesets[0] | {"bypass": .bypass_actors, "branch": .conditions.ref_name.include, "checks": .rules[0].parameters.required_status_checks}' forged/.github/settings.yml
{"can_approve_pull_request_reviews":true,"default_workflow_permissions":"read"}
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

A project adds rulesets of its own in `gens.ncl`, keyed by name beside forge's `loqui-gate`, and
settings of its own to the file, which gens keeps; `gh-settings validate` checks the file offline.

```scrut
$ printf '& { github.rulesets.signed = { name = "signed", target = "branch", enforcement = "active", conditions.ref_name = { include = ["~ALL"], exclude = [] }, rules = [{ type = "required_signatures" }] } }\n' >>forged/gens.ncl && gens_sync forged >/dev/null && yq -i '.repository.has_wiki = false' forged/.github/settings.yml && gens_sync forged --check && yq -o json -I0 '[.rulesets[].name]' forged/.github/settings.yml && gh-settings validate --strict --config forged/.github/settings.yml | grep -c 'is valid'
["loqui gate","signed"]
1
```

## The gate job

forge writes `loqui-gate` into the workflow common's `ci` package writes, needing every other job.

```scrut
$ yq -o json -I0 '.jobs.loqui-gate.needs' forged/.github/workflows/ci.yml && forge check && echo gated
["gate"]
gated
```

A job the project adds joins `needs` at the next sync; until then the gate's `gens` step fails.

```scrut
$ yq -i '.jobs.docs = {"runs-on": "ubuntu-latest", "steps": [{"run": "mdbook build"}]}' forged/.github/workflows/ci.yml && gens_sync forged --check | sed 's/ ← .*//'
.github/workflows/ci.yml#jobs.loqui-gate.needs: replaced
```

```scrut
$ gens_sync forged >/dev/null && yq -o json -I0 '.jobs.loqui-gate.needs' forged/.github/workflows/ci.yml && gens_sync forged --check && echo clean
["docs","gate"]
clean
```

Without a workflow job reporting `loqui-gate`, the required check never reports and every pull
request waits; with two, GitHub picks one.

```scrut
$ mv forged/.github/workflows/ci.yml aside.yml && forge check; mv aside.yml forged/.github/workflows/ci.yml
gate-job: loqui-gate: 0 workflow jobs report it, not one
```

```scrut
$ cp forged/.github/workflows/ci.yml forged/.github/workflows/copy.yml && forge check; rm forged/.github/workflows/copy.yml
gate-job: loqui-gate: 2 workflow jobs report it, not one
```

A gate job a failure could skip, that misses a job, or that ignores the results lets a red
workflow merge.

```scrut
$ printf 'on:\n  pull_request:\n    paths: [src/**]\njobs:\n  test:\n    runs-on: ubuntu-latest\n    steps:\n      - run: "true"\n  lint:\n    runs-on: ubuntu-latest\n    steps:\n      - run: "true"\n  loqui-gate:\n    needs: test\n    runs-on: ubuntu-latest\n    steps:\n      - run: echo done\n' >forged/.github/workflows/ci.yml && forge check
gate-job: .github/workflows/ci.yml: job 'loqui-gate': a paths filter on pull_request leaves the check unreported
gate-job: .github/workflows/ci.yml: job 'loqui-gate': it lacks `if: always()`, so a failed job skips it and the skip passes
gate-job: .github/workflows/ci.yml: job 'loqui-gate': it does not need lint
gate-job: .github/workflows/ci.yml: job 'loqui-gate': no step reads `needs.*.result`, so it passes whatever the jobs did
[1]
```

## Taking over a seeded workflow

A project whose `ci.yml` predates the `ci` package takes it over with `--adopt`: its own jobs stay,
`needs` gains them, and a step gens replaces takes its pin comment along.

```scrut
$ crate seeded && mkdir -p seeded/.github/workflows && sed 's/mise-action@[0-9a-f]* # v5.4.0/mise-action@1111111111111111111111111111111111111111 # v5.3.0/' "$TESTDIR/fixtures/seeded-ci.yml" | yq '.jobs.docs = {"runs-on": "ubuntu-latest", "steps": [{"run": "mdbook build"}]}' >seeded/.github/workflows/ci.yml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.rust & loqui.forge\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, cargo.package.repository = "https://github.com/adavos/demo" }\n' >seeded/gens.ncl && gens_sync seeded | grep ci.yml | sed 's/ ← .*//'
.github/workflows/ci.yml#jobs.gate.steps: conflict, set outside gens; --adopt takes it over
.github/workflows/ci.yml#jobs.loqui-gate.needs: conflict, set outside gens; --adopt takes it over
```

```scrut
$ gens_sync seeded --adopt | grep ci.yml | sed 's/ ← .*//' && yq -o json -I0 '.jobs.loqui-gate.needs' seeded/.github/workflows/ci.yml && grep -o 'mise-action.*' seeded/.github/workflows/ci.yml && gens_sync seeded --check && echo clean
.github/workflows/ci.yml#jobs.gate.steps: replaced
.github/workflows/ci.yml#jobs.loqui-gate.needs: replaced
["docs","gate"]
mise-action@3277a0f272901982804abc53abd93520db809be4 # v5.4.0
clean
```

## Applying the settings

`mise run loqui:protect` runs `gh-settings sync`, which shows the changes to the repository and
applies them once confirmed; `gh-settings plan` shows them alone. Rulesets on a private repository
need GitHub Pro or higher: on a free account the API answers 403.
