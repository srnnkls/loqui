let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  satz = loqui.agents.satz,
  satz = {
    reading-paths.deploy = ["skills/deploy/**/*.md"],
    lint.config.over-budget.max-page."SKILL.md" = 900,
  },
  hk = loqui.git.hk & { hooks = satz.hk.hooks },
}
