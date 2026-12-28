let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.go
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  release-please.release = 'Cli { version = "0.1.0" },
  mise.tools.goreleaser = "2.20.4",
}
