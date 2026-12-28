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
  fas.managed = loqui.agents.fas.managed @ ["ty.toml"],
}
