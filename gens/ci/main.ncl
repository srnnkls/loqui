let gens = import gens in
let product = fun combos values =>
  combos |> std.array.flat_map (fun combo => values |> std.array.map (fun value => combo @ [value]))
in
{
  github-actions =
    gens.defaults {
      workflow = import "ci.yml",
    }
    & {
      runners
        | doc m%"
            The runner of each leg of the gate, which sets its matrix `os`: 'Hosted is GitHub's
            (linux ubuntu-latest, macos macos-latest), 'Mini the self-hosted runner labelled mini
            (macos only), which jactionlint then accepts, and 'Off drops the leg
          "%
        = {
          linux | [| 'Hosted, 'Mini, 'Off |] | default = 'Hosted,
          macos | [| 'Hosted, 'Mini, 'Off |] | default = 'Hosted,
        },
      labels
        | doc "The runs-on label of each leg runners does not turn off, by leg"
        | default
        =
          let available = {
            linux = { Hosted = "ubuntu-latest" },
            macos = { Hosted = "macos-latest", Mini = "mini" },
          }
          in
          runners
          |> std.record.filter (fun _leg runner => runner != 'Off)
          |> std.record.map (fun leg runner =>
            let tag = std.to_string runner in
            if std.record.has_field tag available."%{leg}" then
              available."%{leg}"."%{tag}"
            else
              std.fail_with "github-actions.runners.%{leg}: no %{tag} runner serves %{leg}"
          ),
      workflow.jobs.gate.strategy.matrix.os
        | default
        =
          let os = std.record.values labels in
          if os == [] then
            std.fail_with "github-actions.runners: every leg is 'Off, so the gate runs nowhere"
          else
            os,
      setup
        | doc m%"
            Steps packages add to the gate job by name;
            they run in name order between installing mise and the gate
          "%
        | default
        = {},
      setup.gens | default = { run = "MISE_LOCKED=0 mise use -g github:srnnkls/gens@%{gens.min_version}" },
      checks
        | doc m%"
            The checks the gate job reports, one per matrix combination, as GitHub names them:
            `gate (ubuntu-latest)`; a matrix with `include` or `exclude` sets them in `gens.ncl`
          "%
        | Array String
        | default
        =
          let gate = github-actions.workflow.jobs.gate in
          let name = std.record.get_or "name" "gate" gate in
          let matrix = std.record.get_or "matrix" {} (std.record.get_or "strategy" {} gate) in
          if std.record.has_field "include" matrix || std.record.has_field "exclude" matrix then
            std.fail_with "github-actions.checks: a matrix include or exclude changes the checks; set them in gens.ncl"
          else
            let combinations =
              std.record.fields matrix
              |> std.array.map (fun axis => std.array.map std.to_string matrix."%{axis}")
              |> std.array.fold_left product [[]]
            in
            if std.record.is_empty matrix then
              [name]
            else
              combinations
              |> std.array.map (fun values => "%{name} (%{std.string.join ", " values})"),
      outputs =
        let workflow = github-actions.workflow in
        let gate_steps = workflow.jobs.gate.steps in
        let setup_steps = std.record.values github-actions.setup in
        let steps_with_setup =
          std.array.drop_last gate_steps @ setup_steps @ [std.array.last gate_steps]
        in
        {
          ".github/workflows/ci.yml" = {
            name = workflow.name,
            on = gens.freeze workflow.on,
            permissions = workflow.permissions,
            concurrency = workflow.concurrency,
            jobs.gate = {
              runs-on = workflow.jobs.gate.runs-on,
              timeout-minutes = workflow.jobs.gate.timeout-minutes,
              env = workflow.jobs.gate.env,
              strategy = gens.freeze workflow.jobs.gate.strategy,
              steps = gens.freeze steps_with_setup,
            },
          },
        }
        & (
          let self_hosted =
            github-actions.runners
            |> std.record.filter (fun _leg runner => runner == 'Mini)
            |> std.record.fields
            |> std.array.map (fun leg => github-actions.labels."%{leg}")
          in
          if self_hosted == [] then
            {}
          else
            { ".github/jactionlint.yaml".self-hosted-runner.labels = self_hosted }
        ),
    },
}
