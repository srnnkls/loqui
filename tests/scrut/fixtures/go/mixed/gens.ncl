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
  golangci-lint = {
    packages.".".core = true,
    core.linters.settings.depguard.rules.core.allow =
      loqui.go.golangci-lint.core.linters.settings.depguard.rules.core.allow @ ["github.com/shopspring/decimal$"],
    config.linters = {
      enable = loqui.go.golangci-lint.config.linters.enable @ ["forbidigo"],
      settings.forbidigo.forbid = [{ pattern = "^os\\.Exit$" }],
    },
  },
}
