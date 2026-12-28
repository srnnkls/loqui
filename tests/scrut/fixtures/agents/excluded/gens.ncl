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
    reading-paths.deploy = ["skills/deploy/**/*.md"],
    exclude = ["skills/deploy/SKILL.md"],
  },
}
