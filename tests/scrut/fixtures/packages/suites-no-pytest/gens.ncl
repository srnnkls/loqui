let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.go
& loqui.python
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  golangci-lint.module = "example.com/suites",
  mise.tools.go = "1.27.0",
  release-please.release = 'Off,
  mise.tasks."test:pytest" = {},
}
