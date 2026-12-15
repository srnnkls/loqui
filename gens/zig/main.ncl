let gens = import gens in
let pins = import "mise.toml" in
{
  mise.tasks."test:zig" | default = pins.tasks."test:zig",

  hk.layers.zig =
    let zig_glob = ["**/*.zig", "build.zig.zon"] in
    gens.defaults {
      fast.zig-fmt = { glob = zig_glob, check = "zig fmt --check build.zig src", fix = "zig fmt build.zig src" },
    }
    & (
      if mise.tasks."test:zig" == {} then
        {}
      else
        gens.defaults { heavy.zig-test = { glob = zig_glob, check = "mise run test:zig" } }
    ),
}
