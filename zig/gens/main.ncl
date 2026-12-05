let gens = import gens in
{
  zig =
    gens.defaults {
      check = import "check.zig" as 'Text,
      hk = import "hk.pkl" as 'Text,
    }
    & {
      tasks | default = (import "mise.toml").tasks,
      outputs = {
        ".loqui/hk/zig.pkl" = zig.hk,
        ".loqui/zig/check.zig" = zig.check,
        "mise.toml" = { tasks = zig.tasks },
      },
    },

  hk.layers.zig | default = true,
}
