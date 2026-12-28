let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.agents
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  henia.harnesses = [],
  satz = {
    reading-paths.review = ["skills/review/**/*.md"],
    lint.config.over-budget.max-page.".md" = 5,
  },
}
