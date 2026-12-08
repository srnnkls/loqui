let gens = import gens in
{
  elisp =
    gens.defaults {
      tools = (import "mise.toml").tools,
      strict = import "strict.el" as 'Text,
    }
    & {
      tasks | default = (import "mise.toml").tasks,
      outputs = {
        ".loqui/elisp/strict.el" = elisp.strict,
        "mise.toml" = { tools = elisp.tools, tasks = elisp.tasks },
      },
    },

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
      heavy.elisp-test = { glob = elisp_glob, check = "mise run test:eask" },
    },
}
