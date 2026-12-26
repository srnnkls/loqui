let gens = import gens in
let pins = import "mise.toml" in
let ai_pins = import "../ai/mise.toml" in
let pathspecs = fun pages exclude =>
  (pages |> std.array.map (fun page => "':(glob)%{page}'"))
  @ (exclude |> std.array.map (fun page => "':(exclude,glob)%{page}'"))
  |> std.string.join " "
in
# Links and repeats cross pages, so one staged page has its whole set linted. Without `-r`, GNU
# xargs runs the lint on no page, which reads the whole directory.
let on_all = fun lint pages exclude => "git ls-files -z -- %{pathspecs pages exclude} | xargs -0 -r %{lint}" in
{
  agent-docs = {
    reading-paths
      | doc m%"
        The pages one agent reads together, as globs by a name of the project's:
        `agent-docs.reading-paths.git = ["skills/git/**/*.md"]`. Each is linted by itself, since
        text counts as repeated only within one; a page in none is not linted
      "%
      | { _ | Array String }
      | default
      = {},
    exclude
      | doc m%"
        Globs of the pages whose form satz leaves alone: pages not rewritten yet, and pages for
        lookup. henia still checks their links and metadata
      "%
      | Array String
      | default
      = [],
    rules
      | doc "The satz rules written into .satz/lint/agent-docs.md, as Markdown"
      | default
      = import "agent-docs.md" as 'Text,
    web-links =
      gens.defaults { workflow = import "links.yml" }
      & {
        pages
          | doc m%"
            Globs of the pages whose web links a workflow checks each Monday, as
            `agent-docs.web-links.pages = ["**/*.md"]`; with none there is no workflow
          "%
          | Array String
          | default
          = [],
        exclude
          | doc "Globs of the pages to leave out, as fixtures with made-up links"
          | Array String
          | default
          = [],
      },
    outputs =
      { ".satz/lint/agent-docs.md" = agent-docs.rules }
      & (
        if agent-docs.web-links.pages == [] then
          {}
        else
          let workflow = agent-docs.web-links.workflow in
          let job = workflow.jobs.links in
          {
            ".github/workflows/links.yml" = {
              name = workflow.name,
              on = gens.freeze workflow.on,
              permissions = workflow.permissions,
              concurrency = workflow.concurrency,
              jobs.links = {
                runs-on = job.runs-on,
                timeout-minutes = job.timeout-minutes,
                env = job.env,
                steps = gens.freeze job.steps,
              },
            },
          }
      ),
  },

  lychee =
    gens.defaults (import "lychee.toml")
    & {
      outputs
        | not_exported
        = if agent-docs.web-links.pages == [] then {} else { "lychee.toml" = lychee },
    },

  satz =
    gens.defaults (import "satz.toml")
    & { outputs | not_exported = { "satz.toml" = satz } },

  henia =
    gens.defaults (import "henia.toml")
    & { outputs | not_exported = { "henia.toml" = { lint = henia.lint } } },

  mise =
    let satz = "github:srnnkls/satz" in
    let henia = "github:srnnkls/henia" in
    let { pages, exclude = excluded, .. } = agent-docs.web-links in
    gens.defaults (
      { tools = { "%{satz}" = pins.tools."%{satz}", "%{henia}" = ai_pins.tools."%{henia}" } }
      & (
        if pages == [] then
          {}
        else
          {
            tools.lychee = pins.tools.lychee,
            tasks.links = {
              description = "Check the web links of the project's pages",
              run = "git ls-files -- %{pathspecs pages excluded} | lychee --no-progress --files-from -",
            },
          }
      )
    ),

  hk.hooks.pre-commit.steps =
    let { reading-paths, exclude = excluded, .. } = agent-docs in
    let pages =
      std.record.values reading-paths
      |> std.array.flatten
      |> std.array.fold_left (fun seen page => if std.array.elem page seen then seen else seen @ [page]) []
    in
    gens.defaults (
      {
        satz-rules = { glob = [".satz/lint/**/*.md", "satz.toml"], check = "satz lint test" },
      }
      & (
        if pages == [] then
          {}
        else
          {
            henia = {
              glob = pages @ ["henia.toml"],
              # A component is unused only by all of the project's pages, and the paths may be a part.
              check = on_all "henia lint --strict --disable unused-component" pages [],
            },
          }
      )
      & (
        reading-paths
        |> std.record.to_array
        |> std.array.map (fun { field = name, value = path } =>
          {
            field = "satz-%{name}",
            value = {
              glob = path @ ["satz.toml", ".satz/lint/**/*.md"],
              exclude = excluded,
              check = on_all "satz lint --strict" path excluded,
            },
          }
        )
        |> std.record.from_array
      )
    ),
}
& (import "../git/hk/main.ncl")
