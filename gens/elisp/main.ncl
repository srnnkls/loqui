let gens = import gens in
let pins = import "mise.toml" in
# Each file in an Emacs of its own: Eask, and a file compiled before, have libraries loaded that
# hide a missing `require`.
let compile_alone =
  let expression = (import "compile.el" as 'Text) |> std.string.replace "'" "'\\''" in
  "printf '%s\\0' {{ files }} | xargs -0 -n 1 -P 4 emacs -Q --batch --eval '%{expression}' -f batch-byte-compile"
in
{
  mise =
    gens.defaults { tools = pins.tools }
    & {
      tasks."compile:eask" | default = pins.tasks."compile:eask",
      tasks."test:eask" | default = pins.tasks."test:eask",
    },

  fas.guides.elisp =
    gens.defaults { title = "Emacs Lisp", path = "guides/elisp/README.md", files = "\\.el$" },

  hk.hooks =
    let elisp_glob = ["**/*.el", "Eask"] in
    let test_glob = ["**/*-test.el", "**/*-tests.el", "test/**/*.el", "tests/**/*.el"] in
    let lint = fun linters files =>
      linters
      |> std.array.map (fun linter => "eask lint %{linter} --strict%{files}")
      |> std.string.join " && "
    in
    gens.defaults {
      pre-commit.steps = {
        elisp-lint = {
          glob = elisp_glob,
          check = lint ["checkdoc", "declare", "indent", "regexps", "keywords", "package"] "",
        },
        elisp-test-lint = { glob = test_glob, check = lint ["declare", "regexps"] " {{ files }}" },
        elisp-compile-alone = { glob = ["**/*.el"], exclude = ["**/.dir-locals.el"], check = compile_alone },
      },
    }
    & (
      if mise.tasks."compile:eask" == {} then
        {}
      else
        gens.defaults {
          pre-commit.steps.elisp-compile = {
            glob = elisp_glob,
            # Eask's compile loops on an error that the other reports.
            depends = "elisp-compile-alone",
            check = "mise run compile:eask",
          },
        }
    )
    & (
      if mise.tasks."test:eask" == {} then
        {}
      else
        gens.defaults { check.steps.elisp-test = { glob = elisp_glob, check = "mise run test:eask" } }
    ),
}
& (import "../git/hk/main.ncl")
