let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  henia =
    loqui.agents.henia
    & {
      inputs = {
        pages = ["skills/**/*.md"],
        hooks = {},
      },
    },
  henia.lint.disable = loqui.agents.henia.lint.disable @ ["unprovided-slot"],
  hk = loqui.git.hk & { hooks = henia.hk.hooks },
}
