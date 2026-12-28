let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.rust
& {
  license.terms = 'Proprietary { holder = "Okafor Instruments GmbH", year = "2026" },
  cargo.package.repository = "https://github.com/okafor/closed",
  cargo.package.publish = ["okafor"],
}
