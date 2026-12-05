let gens = import gens in
{
  elisp =
    gens.defaults {
      tools = (import "mise.toml").tools,
      strict = import "strict.el" as 'Text,
      hk = import "hk.pkl" as 'Text,
    }
    & {
      outputs = {
        ".loqui/hk/elisp.pkl" = elisp.hk,
        ".loqui/elisp/strict.el" = elisp.strict,
        ".config/mise/conf.d/loqui-elisp.toml" = { tools = elisp.tools },
      },
    },
}
