let gens = import gens in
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
    oven = {},
    oven-heat.core = true,
    oven-dial = {},
  },
  clippy.disallowed-types =
    gens.freeze [
      { path = "gix::Repository", reason = "opens the disk" },
      "core::cell::Cell",
    ],
  clippy.disallowed-macros
    | gens.Keyed "path"
    = { "std::println".reason = "prints" },
}
