let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.python
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  mise.tasks."test:pytest" = {},
}
