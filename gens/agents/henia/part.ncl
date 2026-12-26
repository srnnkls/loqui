let gens = import gens in
let base = import "henia.toml" in
let { on_all, .. } = import "../pathspecs.ncl" in
{
  inputs
    | { pages, hooks }
    = {
      pages
        | doc "Globs of the pages whose links, addresses and metadata the gate checks; loqui.agents fills it from agents.reading-paths"
        | Array String,
      hooks
        | doc "The hooks henia installs beside the loqui skill, by harness; loqui.agents fills it with fas's"
        | { _ | { _ | Array Dyn } },
    },

  mise = gens.defaults (import "mise.toml"),

  dependencies = if inputs.hooks == {} then {} else gens.defaults base.dependencies,

  harness =
    gens.defaults (
      inputs.hooks
      |> std.record.map (fun _ hooks => { artifacts = ["skills", "config"], config = { include hooks } })
    ),

  lint = gens.defaults base.lint,

  hk.hooks =
    gens.defaults (
      (
        if inputs.pages == [] then
          {}
        else
          {
            pre-commit.steps.henia = {
              glob = inputs.pages @ ["henia.toml"],
              # A component is unused only by all of the project's pages, and the paths may be a part.
              check = on_all "henia lint --strict --disable unused-component" inputs.pages [],
            },
          }
      )
      & (
        if inputs.hooks == {} then
          {}
        else
          {
            post-checkout.steps.henia = { check = "henia sync" },
            post-merge.steps.henia = { check = "henia sync" },
          }
      )
    ),

  outputs =
    let freeze_hooks = fun harness =>
      let config = std.record.get_or "config" {} harness in
      if std.record.has_field "hooks" config then
        let hooks = config.hooks |> std.record.map (fun _event => gens.freeze) in
        std.record.update "config" (std.record.update "hooks" hooks config) harness
      else
        harness
    in
    let frozen = harness |> std.record.map (fun _name => freeze_hooks) in
    if inputs.pages == [] && inputs.hooks == {} then
      {}
    else
      {
        "mise.toml" = mise,
        "henia.toml" =
          { include dependencies, harness = frozen }
          & (if inputs.pages == [] then {} else { include lint }),
      },
}
