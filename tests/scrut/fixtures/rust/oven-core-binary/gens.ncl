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
    oven.core = true,
    oven-heat = {},
    oven-dial = {},
  },
}
