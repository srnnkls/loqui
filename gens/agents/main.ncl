{
  agents = {
    reading-paths
      | doc m%"
        The pages one agent reads together, as globs by a name of the project's:
        `agents.reading-paths.git = ["skills/git/**/*.md"]`. Each is linted by itself, since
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
  },

  satz = import "satz/part.ncl",
  satz.inputs = {
    reading-paths | default = agents.reading-paths,
    exclude | default = agents.exclude,
  },

  henia = import "henia/part.ncl",
  henia = {
    harnesses
      | doc m%"
        The harnesses whose agents work on the project, `claude` and `codex`: henia installs the
        loqui skill and fas's hooks into each. With `[]` the package only lints
      "%
      | Array String
      | default
      = ["claude", "codex"],
  },
  henia.inputs = {
    pages
      | default
      =
        agents.reading-paths
        |> std.record.values
        |> std.array.flatten
        |> std.array.fold_left (fun seen page => if std.array.elem page seen then seen else seen @ [page]) [],
    hooks | default = fas.hooks,
  },

  fas = import "fas/part.ncl",
  fas.inputs.harnesses | default = henia.harnesses,

  hk.hooks = satz.hk.hooks & henia.hk.hooks & fas.hk.hooks,

  lychee = import "lychee/part.ncl",
}
& (import "../git/hk/main.ncl")
