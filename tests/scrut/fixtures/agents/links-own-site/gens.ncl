let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.agents
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  henia.harnesses = [],
  lychee = {
    pages = ["**/*.md"],
    workflow.on.schedule = [{ cron = "17 5 * * 3" }],
    config.exclude = ["^https://example\\.com/"],
  },
}
