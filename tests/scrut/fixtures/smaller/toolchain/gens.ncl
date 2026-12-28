let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.clippy
& loqui.rustfmt
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  mise.tools.rust.version = "1.99.0",
}
