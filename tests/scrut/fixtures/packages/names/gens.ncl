let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",

  names = {
    named-after-themselves =
      loqui
      |> std.record.to_array
      |> std.array.filter (fun { field, value } => std.record.has_field field value)
      |> std.array.map (fun { field, .. } => field),

    outputs."names.json" = { include named-after-themselves },
  },
}
