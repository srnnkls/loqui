let gens = import gens in
{
  zig =
    gens.defaults {
      check = import "check.zig" as 'Text,
      hk = import "hk.pkl" as 'Text,
    }
    & {
      outputs = {
        ".loqui/hk/zig.pkl" = zig.hk,
        ".loqui/zig/check.zig" = zig.check,
      },
    },

  hk.layers.zig | default = true,
}
