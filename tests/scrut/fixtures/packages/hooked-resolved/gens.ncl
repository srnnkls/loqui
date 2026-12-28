let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.bash
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  hk.mise.hooks.postinstall = "npm ci && hk install --mise",
}
