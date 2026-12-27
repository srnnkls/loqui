---
shell: tests/scrut/fixture
---

# The git package

`git` holds `gh-settings`: the repository settings gh-settings applies, whose ruleset `ci` requires the
checks of the CI workflow's gate job on the default branch, and the task applying them.

```scrut
$ source "$TESTDIR"/_setup.sh && echo ready
ready
```

```scrut
$ mkdir -p forged && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.git\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n' >forged/gens.ncl && gens_sync forged | outcomes | grep -E 'settings|forge'
  10 .github/settings.yml created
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

The checks follow the gate job's matrix, as `github-actions.checks`; GitHub names a check after the job
and its matrix values.

```scrut
$ printf '& { github-actions.workflow.jobs.gate.strategy.matrix = { os = ["ubuntu-latest"], emacs = ["30.2", "31.1"] } }\n' >>forged/gens.ncl && gens_sync forged >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' forged/.github/settings.yml
["gate (30.2, ubuntu-latest)","gate (31.1, ubuntu-latest)"]
```

An `include` or `exclude` changes the checks in ways loqui does not name: the project sets them.

```scrut
$ printf '& { github-actions.workflow.jobs.gate.strategy.matrix.exclude = [{ os = "ubuntu-latest", emacs = "30.2" }] }\n' >>forged/gens.ncl && gens_sync forged | grep -o 'github-actions.checks: .*' | head -1
github-actions.checks: a matrix include or exclude changes the checks; set them in gens.ncl
```

```scrut
$ printf '& { github-actions.checks = ["gate (31.1, ubuntu-latest)"] }\n' >>forged/gens.ncl && gens_sync forged >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' forged/.github/settings.yml
["gate (31.1, ubuntu-latest)"]
```

## Overriding the settings

A project overrides any value of the package's in `gens.ncl` at its path: a ruleset's fields, a list
whole, and the workflow token's settings.

```scrut
$ mkdir -p tuned && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.git\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" } }\n& { gh-settings.rulesets.ci.enforcement = "evaluate", gh-settings.rulesets.ci.conditions.ref_name.include = ["refs/heads/release"], gh-settings.actions.can_approve_pull_request_reviews = false }\n' >tuned/gens.ncl && gens_sync tuned >/dev/null && yq -o json -I0 '.rulesets[0] | [.enforcement, .conditions.ref_name]' tuned/.github/settings.yml && yq -o json -I0 '.actions' tuned/.github/settings.yml
["evaluate",{"exclude":[],"include":["refs/heads/release"]}]
{"can_approve_pull_request_reviews":false,"default_workflow_permissions":"read"}
```

A ruleset's rules are keyed by type: a project changes one of a rule's parameters and keeps the
rest, the checks among them, or adds a rule beside the package's.

```scrut
$ printf '& { gh-settings.rulesets.ci.rules.required_status_checks.parameters.strict_required_status_checks_policy = true, gh-settings.rulesets.ci.rules.required_linear_history = {} }\n' >>tuned/gens.ncl && gens_sync tuned >/dev/null && yq -o json -I0 '[.rulesets[0].rules[] | .type]' tuned/.github/settings.yml && yq -o json -I0 '.rulesets[0].rules[0].parameters | [.strict_required_status_checks_policy, .do_not_enforce_on_create, [.required_status_checks[].context]]' tuned/.github/settings.yml
["required_status_checks","required_linear_history"]
[true,false,["gate (ubuntu-latest)","gate (macos-latest)"]]
```

A project that requires a job of its own beside the gate adds it to the checks the gate's matrix
derives, restating none.

```scrut
$ printf '& { github-actions.checks = loqui.ci.github-actions.checks @ ["docs"] }\n' >>tuned/gens.ncl && gens_sync tuned >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' tuned/.github/settings.yml
["gate (ubuntu-latest)","gate (macos-latest)","docs"]
```

The required checks are a value like any other: set whole, they name checks of any app by its
`integration_id`.

```scrut
$ printf '& { gh-settings.rulesets.ci.rules.required_status_checks.parameters.required_status_checks = [{ context = "gate (ubuntu-latest)", integration_id = 15368 }, { context = "docs", integration_id = 15368 }] }\n' >>tuned/gens.ncl && gens_sync tuned >/dev/null && yq -o json -I0 '[.rulesets[0].rules[0].parameters.required_status_checks[].context]' tuned/.github/settings.yml
["gate (ubuntu-latest)","docs"]
```

A project adds rulesets of its own, keyed by name beside the package's `ci`, and settings of its own to the file, which gens keeps; `gh-settings validate` checks the file offline.

```scrut
$ printf '& { gh-settings.rulesets.signed = { target = "branch", enforcement = "active", conditions.ref_name = { include = ["~ALL"], exclude = [] }, rules = { required_signatures = {}, non_fast_forward = {} } } }\n' >>tuned/gens.ncl && gens_sync tuned >/dev/null && yq -i '.repository.has_wiki = false' tuned/.github/settings.yml && gens_sync tuned --check && yq -o json -I0 '[.rulesets[] | {"name": .name, "rules": [.rules[].type]}]' tuned/.github/settings.yml && gh-settings validate --strict --config tuned/.github/settings.yml | grep -c 'is valid'
[{"name":"ci","rules":["required_status_checks","required_linear_history"]},{"name":"signed","rules":["non_fast_forward","required_signatures"]}]
1
```

A ruleset's name is its key, quoted where it holds spaces; a `name` of its own fails the sync unless it is the same.

```scrut
$ mkdir -p renamed && sed '/^& { gh-settings/,$d' tuned/gens.ncl >renamed/gens.ncl && cp renamed/gens.ncl quoted.ncl && printf '& { gh-settings.rulesets.signed = { name = "Signed commits", target = "branch", enforcement = "active", rules.required_signatures = {} } }\n' >>renamed/gens.ncl && gens_sync renamed
error: .github/settings.yml#rulesets.signed: the table is declared as "signed", but its own field name holds another; leave the field out
[1]
```

```scrut
$ mv quoted.ncl renamed/gens.ncl && printf '& { gh-settings.rulesets."Signed commits" = { target = "branch", enforcement = "active", rules.required_signatures = {} } }\n' >>renamed/gens.ncl && gens_sync renamed >/dev/null && yq -o json -I0 '[.rulesets[].name]' renamed/.github/settings.yml
["Signed commits","ci"]
```

A ruleset without rules writes none, which gh-settings warns has no effect.

```scrut
$ printf '& { gh-settings.rulesets.tags = { target = "tag", enforcement = "disabled", conditions.ref_name = { include = ["~ALL"], exclude = [] } } }\n' >>tuned/gens.ncl && gens_sync tuned >/dev/null && yq -o json -I0 '.rulesets[2] | [.name, has("rules")]' tuned/.github/settings.yml && gh-settings validate --config tuned/.github/settings.yml 2>&1 | grep -o 'a ruleset without rules has no effect'
["tags",false]
a ruleset without rules has no effect
```

A rule or a ruleset added in the file stays the project's, through a change of the ruleset in `gens.ncl`.

```scrut
$ yq -i '.rulesets[0].rules += [{"type": "deletion"}] | .rulesets += [{"name": "by-hand", "target": "tag", "enforcement": "active", "rules": [{"type": "update"}]}]' tuned/.github/settings.yml && gens_sync tuned --check && printf '& { gh-settings.rulesets.ci.rules.required_deployments.parameters.required_deployment_environments = ["staging"] }\n' >>tuned/gens.ncl && gens_sync tuned && yq -o json -I0 '[.rulesets[] | {"name": .name, "rules": [.rules[].type]}] | (.[0], .[3])' tuned/.github/settings.yml
.github/settings.yml#rulesets[name="ci"].rules[type="required_deployments"]: created {"type": "required_deployments"}, set in gens.ncl:11
.github/settings.yml#rulesets[name="ci"].rules[type="required_deployments"].parameters: created {"required_deployment_environments": ["…, set in gens.ncl:11
{"name":"ci","rules":["required_status_checks","required_linear_history","deletion","required_deployments"]}
{"name":"by-hand","rules":["update"]}
```

A value gens wrote is a conflict once the file changes it, alone; the override belongs in `gens.ncl`.
A rule's `parameters` are one value.

```scrut
$ yq -i '.rulesets[0].enforcement = "disabled" | .rulesets[0].rules[0].parameters.required_status_checks += [{"context": "by-hand"}]' tuned/.github/settings.yml && (set -o pipefail; gens_sync tuned --check | grep -o '^[^ ]*: [a-z]*')
.github/settings.yml#rulesets[name="ci"].enforcement: conflict
.github/settings.yml#rulesets[name="ci"].rules[type="required_status_checks"].parameters: conflict
[1]
```

Rules listed the way GitHub's API takes them fail the sync, naming the ruleset.

```scrut
$ printf '& { gh-settings.rulesets.legacy = { target = "branch", enforcement = "active", rules = [{ type = "required_signatures" }] } }\n' >>tuned/gens.ncl && gens_sync tuned
error: .github/settings.yml#rulesets.legacy.rules: gens.Keyed "type" marks a record holding each table under its type; for a list as written, use gens.freeze
[1]
```

## Taking over a seeded workflow

A project whose `ci.yml` predates the `ci` package takes it over with `--replace`: its own jobs stay,
and a step gens replaces takes its pin comment along.

```scrut
$ crate seeded && mkdir -p seeded/.github/workflows && sed 's/mise-action@[0-9a-f]* # v5.4.0/mise-action@1111111111111111111111111111111111111111 # v5.3.0/' "$TESTDIR/fixtures/seeded-ci.yml" | yq '.jobs.docs = {"runs-on": "ubuntu-latest", "steps": [{"run": "mdbook build"}]}' >seeded/.github/workflows/ci.yml && printf 'let loqui = import loqui in\n{ registries.loqui.git = "https://github.com/srnnkls/loqui" }\n& loqui.common & loqui.ci & loqui.rust & loqui.git\n& { license.terms = \047Mit { holder = "Ada Vos", year = "2026" }, cargo.package.repository = "https://github.com/adavos/demo" }\n' >seeded/gens.ncl && gens_sync seeded | grep ci.yml
.github/workflows/ci.yml#jobs.gate.env.CARGO_INCREMENTAL: created "0", loqui default
.github/workflows/ci.yml#jobs.gate.env.MISE_LOCKED: created "1", loqui default
.github/workflows/ci.yml#jobs.gate.env.MISE_LOCKED_SCOPES: created "project", loqui default
.github/workflows/ci.yml#jobs.gate.steps: conflict, [{"uses": "actions/checkout@3d3c42e5aac… set outside gens; gens would write [{"uses": "actions/checkout@3d3c42e5aac…, loqui default; --replace replaces it
```

```scrut
$ gens_sync seeded --replace | grep ci.yml && yq -o json -I0 '.jobs | keys' seeded/.github/workflows/ci.yml && grep -o 'mise-action.*' seeded/.github/workflows/ci.yml && gens_sync seeded --check && echo clean
.github/workflows/ci.yml#jobs.gate.env.CARGO_INCREMENTAL: created "0", loqui default
.github/workflows/ci.yml#jobs.gate.env.MISE_LOCKED: created "1", loqui default
.github/workflows/ci.yml#jobs.gate.env.MISE_LOCKED_SCOPES: created "project", loqui default
.github/workflows/ci.yml#jobs.gate.steps: [{"uses": "actions/checkout@3d3c42e5aac… → [{"uses": "actions/checkout@3d3c42e5aac…, loqui default
["gate","docs"]
mise-action@3277a0f272901982804abc53abd93520db809be4 # v5.4.0
clean
```

## Applying the settings

`gh-settings sync` shows the changes to the repository and applies them once confirmed;
`gh-settings plan` shows them alone. Rulesets on a private repository need GitHub Pro or higher: on
a free account the API answers 403.
