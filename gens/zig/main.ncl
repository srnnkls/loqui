let gens = import gens in
{
  zig =
    gens.defaults {
      check = import "check.zig" as 'Text,
    }
    & {
      tasks | default = (import "mise.toml").tasks,
      outputs = {
        ".loqui/zig/check.zig" = zig.check,
        "mise.toml" = { tasks = zig.tasks },
      },
    },

  hk.layers.zig =
    let zig_glob = ["**/*.zig", "build.zig.zon"] in
    gens.defaults {
      fast = {
        zig-fmt = { glob = zig_glob, check = "zig build fmt", fix = "zig fmt build.zig src" },
        zig-check = { glob = zig_glob, check = "zig build check" },
      },
      heavy.zig-test = { glob = zig_glob, check = "mise run test:zig" },
    },
}
