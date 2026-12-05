let gens = import gens in
{
  bash =
    gens.defaults {
      tools = (import "mise.toml").tools,
      shellcheck = import "shellcheckrc" as 'Text,
      hk = import "hk.pkl" as 'Text,
    }
    & {
      outputs = {
        ".loqui/hk/bash.pkl" = bash.hk,
        ".shellcheckrc" = bash.shellcheck,
        "mise.toml" = { tools = bash.tools },
      },
    },

  hk.layers.bash | default = true,
}
