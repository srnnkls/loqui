let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.clippy
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  clippy.allow-dbg-in-tests = false,
}
