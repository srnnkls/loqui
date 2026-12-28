let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.python
& loqui.agents
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  henia.harnesses = ["claude"],
  satz.reading-paths.project = ["CLAUDE.md"],
}
