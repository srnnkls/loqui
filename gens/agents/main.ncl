{
  satz = import "satz/part.ncl",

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
        satz.reading-paths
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
