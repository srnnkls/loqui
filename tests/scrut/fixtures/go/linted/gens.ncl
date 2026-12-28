let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.go
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  release-please.release = 'Off,
  golangci-lint.config.linters.settings.gosec.excludes =
    loqui.go.golangci-lint.config.linters.settings.gosec.excludes @ ["G404"],
}
