let gens = import gens in
let pins = import "mise.toml" in
{
  mise.tasks."test:zig" | default = pins.tasks."test:zig",

  fas.guides.zig =
    gens.defaults { title = "Zig", path = "guides/zig/README.md", files = "\\.zig$" },

  hk.hooks =
    let zig_glob = ["**/*.zig", "**/*.zon"] in
    # zig-pkg holds the sources of dependencies.
    let everything = "--exclude zig-pkg ." in
    gens.defaults {
      pre-commit.steps.zig-fmt = { glob = zig_glob, check = "zig fmt --check %{everything}", fix = "zig fmt %{everything}" },
    }
    & (
      if mise.tasks."test:zig" == {} then
        {}
      else
        gens.defaults { check.steps.zig-test = { glob = zig_glob, check = "mise run test:zig" } }
    ),
}
& (import "../git/hk/main.ncl")
