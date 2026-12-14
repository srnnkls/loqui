# The forge package

`forge` holds `github`: the repository settings, for gh-settings, whose ruleset `ci` requires the
checks of the CI workflow's gate job on the default branch, and the task applying them.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ mkdir -p forged && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.forge\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >forged/gens.ncl && gens_sync forged | outcomes | grep -E 'settings|forge'
   4 .github/settings.yml created
```

The ruleset requires the check of each gate job in the matrix, from GitHub Actions, on the default
branch, with nobody to bypass it; the workflow token reads by default and may open and approve pull
requests, which release-plz and release-please need.

```scrut
$ yq -o json -I0 '.actions' forged/.github/settings.yml && yq -o json '.rulesets[0] | {"name": .name, "bypass": .bypass_actors, "branch": .conditions.ref_name.include, "checks": [.rules[0].parameters.required_status_checks[] | [.context, .integration_id]]}' forged/.github/settings.yml
{"can_approve_pull_request_reviews":true,"default_workflow_permissions":"read"}
{
  "name": "ci",
  "bypass": [],
  "branch": [
    "~DEFAULT_BRANCH"
  ],
  "checks": [
    [
      "gate (ubuntu-latest)",
      15368
    ],
    [
      "gate (macos-latest)",
      15368
    ]
  ]
}
```

The checks follow the gate job's matrix, as `ci.github.checks`; GitHub names a check after the job
and its matrix values.

```scrut
$ printf '& { ci.github.workflow.jobs.gate.strategy.matrix = { os = ["ubuntu-latest"], emacs = ["30.2", "31.1"] } }\n' >>forged/gens.ncl && gens_sync forged >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' forged/.github/settings.yml
["gate (30.2, ubuntu-latest)","gate (31.1, ubuntu-latest)"]
```

An `include` or `exclude` changes the checks in ways loqui does not name: the project sets them.

```scrut
$ printf '& { ci.github.workflow.jobs.gate.strategy.matrix.exclude = [{ os = "ubuntu-latest", emacs = "30.2" }] }\n' >>forged/gens.ncl && gens_sync forged | grep -o 'ci.github.checks: .*' | head -1
ci.github.checks: a matrix include or exclude changes the checks; set them in gens.ncl
```

```scrut
$ printf '& { ci.github.checks = ["gate (31.1, ubuntu-latest)"] }\n' >>forged/gens.ncl && gens_sync forged >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' forged/.github/settings.yml
["gate (31.1, ubuntu-latest)"]
```

A project adds rulesets of its own in `gens.ncl`, keyed by name beside forge's `ci`, and settings
of its own to the file, which gens keeps; `gh-settings validate` checks the file offline.

```scrut
$ printf '& { github.rulesets.signed = { name = "signed", target = "branch", enforcement = "active", conditions.ref_name = { include = ["~ALL"], exclude = [] }, rules = [{ type = "required_signatures" }] } }\n' >>forged/gens.ncl && gens_sync forged >/dev/null && yq -i '.repository.has_wiki = false' forged/.github/settings.yml && gens_sync forged --check && yq -o json -I0 '[.rulesets[].name]' forged/.github/settings.yml && gh-settings validate --strict --config forged/.github/settings.yml | grep -c 'is valid'
["ci","signed"]
1
```

## Taking over a seeded workflow

A project whose `ci.yml` predates the `ci` package takes it over with `--adopt`: its own jobs stay,
and a step gens replaces takes its pin comment along.

```scrut
$ crate seeded && mkdir -p seeded/.github/workflows && sed 's/mise-action@[0-9a-f]* # v5.4.0/mise-action@1111111111111111111111111111111111111111 # v5.3.0/' "$TESTDIR/fixtures/seeded-ci.yml" | yq '.jobs.docs = {"runs-on": "ubuntu-latest", "steps": [{"run": "mdbook build"}]}' >seeded/.github/workflows/ci.yml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.rust & loqui.forge\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, cargo.package.repository = "https://github.com/adavos/demo" }\n' >seeded/gens.ncl && gens_sync seeded | grep ci.yml | sed 's/ ← .*//'
.github/workflows/ci.yml#jobs.gate.steps: conflict, set outside gens; --adopt takes it over
```

```scrut
$ gens_sync seeded --adopt | grep ci.yml | sed 's/ ← .*//' && yq -o json -I0 '.jobs | keys' seeded/.github/workflows/ci.yml && grep -o 'mise-action.*' seeded/.github/workflows/ci.yml && gens_sync seeded --check && echo clean
.github/workflows/ci.yml#jobs.gate.steps: replaced
["gate","docs"]
mise-action@3277a0f272901982804abc53abd93520db809be4 # v5.4.0
clean
```

## Applying the settings

`mise run loqui:protect` runs `gh-settings sync`, which shows the changes to the repository and
applies them once confirmed; `gh-settings plan` shows them alone. Rulesets on a private repository
need GitHub Pro or higher: on a free account the API answers 403.
