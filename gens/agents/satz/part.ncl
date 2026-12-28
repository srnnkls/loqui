let gens = import gens in
let { on_all, .. } = import "../pathspecs.ncl" in
let named = std.record.filter (fun _name pages => pages != []) in
{
  reading-paths
    | doc m%"
      The pages one agent reads together, as globs by a name of the project's:
      `satz.reading-paths.git = ["skills/git/**/*.md"]`. Each is linted by itself, since
      text counts as repeated only within one; a page in none is not linted. `docs` holds the
      README and `docs/`, whose pages may have any length; `satz.reading-paths.docs = []` drops it
    "%
    | { _ | Array String }
    = {
      docs | default = ["README.md", "docs/**/*.md"],
    },

  exclude
    | doc m%"
      Globs of the pages whose form satz leaves alone: pages not rewritten yet, and pages for
      lookup. henia still checks their links and metadata
    "%
    | Array String
    | default
    = [],

  mise = gens.defaults (import "mise.toml"),

  rules
    | doc "The rules written into .satz/lint/agents.md, as Markdown"
    | default
    = import "agents.md" as 'Text,

  lint = gens.defaults (import "satz.toml").lint,

  hk.hooks =
    let excluded = exclude in
    if named reading-paths == {} then
      {}
    else
      gens.defaults {
        pre-commit.steps =
          {
            satz-rules = { glob = [".satz/lint/**/*.md", "satz.toml"], check = "satz lint test" },
          }
          & (
            named reading-paths
            |> std.record.to_array
            |> std.array.map (fun { field = name, value = pages } =>
              {
                field = "satz-%{name}",
                value = {
                  glob = pages @ ["satz.toml", ".satz/lint/**/*.md"],
                  exclude = excluded,
                  check = on_all (if name == "docs" then "satz lint --strict --disable over-budget" else "satz lint --strict") pages excluded,
                },
              }
            )
            |> std.record.from_array
          ),
      },

  outputs =
    if named reading-paths == {} then
      {}
    else
      {
        "mise.toml" = mise,
        "satz.toml" = { include lint },
        ".satz/lint/agents.md" = rules,
      },
}
