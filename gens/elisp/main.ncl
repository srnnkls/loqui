let gens = import gens in
let pins = import "mise.toml" in
{
  mise =
    gens.defaults { tools = pins.tools }
    & { tasks."test:eask" | default = pins.tasks."test:eask" },

  fas.guides.elisp =
    gens.defaults { title = "Emacs Lisp", path = "guides/elisp/README.md", files = "\\.el$" },

  hk.hooks =
    let elisp_glob = ["**/*.el", "Eask"] in
    gens.defaults {
      pre-commit.steps = {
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
        gens.defaults { check.steps.elisp-test = { glob = elisp_glob, check = "mise run test:eask" } }
    ),
}
& (import "../git/hk/main.ncl")
