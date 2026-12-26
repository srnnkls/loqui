let gens = import gens in
let { pathspecs, .. } = import "../pathspecs.ncl" in
{
  pages
    | doc m%"
      Globs of the pages whose web links a workflow checks each Monday, as
      `lychee.pages = ["**/*.md"]`; with none there is no workflow
    "%
    | Array String
    | default
    = [],

  exclude
    | doc "Globs of the pages to leave out, as fixtures with made-up links"
    | Array String
    | default
    = [],

  config
    | doc "lychee.toml; `config.exclude` holds regexes of the links to skip"
    = gens.defaults (import "lychee.toml"),

  workflow = gens.defaults (import "links.yml"),

  mise =
    gens.defaults (
      (import "mise.toml")
      & {
        tasks.links = {
          description = "Check the web links of the project's pages",
          run = "git ls-files -- %{pathspecs pages exclude} | lychee --no-progress --files-from -",
        },
      }
    ),

  outputs =
    if pages == [] then
      {}
    else
      let job = workflow.jobs.links in
      {
        "mise.toml" = mise,
        "lychee.toml" = config,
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
      },
}
