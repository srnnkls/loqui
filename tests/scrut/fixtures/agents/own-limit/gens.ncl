let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.agents
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  henia.harnesses = [],
  satz.reading-paths.review = ["skills/review/**/*.md"],
  satz.lint.config.over-budget = {
    max-page."skills/deploy/SKILL.md" = 900,
    max-paragraph = 80,
  },
}
