let gens = import gens in
let pins = import "mise.toml" in
{
  zig-build =
    gens.defaults { check = import "check.zig" as 'Text }
    & { outputs = { ".loqui/zig/check.zig" = zig-build.check } },

  mise.tasks."test:zig" | default = pins.tasks."test:zig",

  hk.layers.zig =
    let zig_glob = ["**/*.zig", "build.zig.zon"] in
    gens.defaults {
      fast = {
        zig-fmt = { glob = zig_glob, check = "zig build fmt", fix = "zig fmt build.zig src" },
        zig-check = { glob = zig_glob, check = "zig build check" },
      },
    }
    & (
      if mise.tasks."test:zig" == {} then
        {}
      else
        gens.defaults { heavy.zig-test = { glob = zig_glob, check = "mise run test:zig" } }
    ),
}
