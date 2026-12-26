let gens = import gens in
let { on_all, .. } = import "../pathspecs.ncl" in
{
  inputs
    | { reading-paths, exclude }
    = {
      reading-paths
        | doc "The pages one agent reads together, as globs by a name; loqui.agents fills it from agents.reading-paths"
        | { _ | Array String },
      exclude
        | doc "Globs of the pages satz leaves alone; loqui.agents fills it from agents.exclude"
        | Array String,
    },

  mise = gens.defaults (import "mise.toml"),

  rules
    | doc "The rules written into .satz/lint/agents.md, as Markdown"
    | default
    = import "agents.md" as 'Text,

  lint = gens.defaults (import "satz.toml").lint,

  hk.hooks =
    if inputs.reading-paths == {} then
      {}
    else
      gens.defaults {
        pre-commit.steps =
          {
            satz-rules = { glob = [".satz/lint/**/*.md", "satz.toml"], check = "satz lint test" },
          }
          & (
            inputs.reading-paths
            |> std.record.to_array
            |> std.array.map (fun { field = name, value = pages } =>
              {
                field = "satz-%{name}",
                value = {
                  glob = pages @ ["satz.toml", ".satz/lint/**/*.md"],
                  exclude = inputs.exclude,
                  check = on_all "satz lint --strict" pages inputs.exclude,
                },
              }
            )
            |> std.record.from_array
          ),
      },

  outputs =
    if inputs.reading-paths == {} then
      {}
    else
      {
        "mise.toml" = mise,
        "satz.toml" = { include lint },
        ".satz/lint/agents.md" = rules,
      },
}
