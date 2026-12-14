let gens = import gens in
let pins = import "mise.toml" in
{
  eask =
    gens.defaults { strict = import "strict.el" as 'Text }
    & { outputs = { ".loqui/elisp/strict.el" = eask.strict } },

  mise =
    gens.defaults { tools = pins.tools }
    & { tasks."test:eask" | default = pins.tasks."test:eask" },

  hk.layers.elisp =
    let elisp_glob = ["**/*.el", "Eask"] in
    gens.defaults {
      fast = {
        elisp-lint = {
          glob = elisp_glob,
          check =
            ["checkdoc", "declare", "indent", "regexps", "keywords", "package"]
            |> std.array.map (fun linter => "eask lint %{linter} --strict")
            |> std.string.join " && ",
        },
        elisp-compile = { glob = elisp_glob, check = "eask compile --clean --strict" },
      },
    }
    & (
      if mise.tasks."test:eask" == {} then
        {}
      else
        gens.defaults { heavy.elisp-test = { glob = elisp_glob, check = "mise run test:eask" } }
    ),
}
