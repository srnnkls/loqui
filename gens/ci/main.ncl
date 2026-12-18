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
        },
    },
}
