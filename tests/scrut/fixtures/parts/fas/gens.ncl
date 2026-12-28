let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  fas = loqui.agents.fas & { inputs.harnesses = ["claude"] },
  fas.managed = loqui.agents.fas.managed @ ["ty.toml"],
}
