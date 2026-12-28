let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.rust
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  cargo.package.repository = "https://github.com/adavos/demo",
  cargo.crates = {
    kiln.dependencies.kiln-ash = {},
    kiln-fire.dev-dependencies.kiln-ash = {},
    kiln-glaze = {},
  },
}
