let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  hk.layers.docs.fast.mdbook = { check = "mdbook build" },
}
