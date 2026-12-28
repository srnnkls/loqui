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
    oven.dependencies.oven-heat = {},
    oven-heat = {
      core = true,
      dependencies.oven-dial = {},
    },
    oven-dial.core = true,
  },
}
