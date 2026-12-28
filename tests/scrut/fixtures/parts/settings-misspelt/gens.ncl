let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  gh-settings = loqui.git.gh-settings & { inputs.check = ["test"] },
}
