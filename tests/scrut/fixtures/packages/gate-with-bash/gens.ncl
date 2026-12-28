let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.bash
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  hk.hooks.pre-commit.steps.mdbook = {
    glob = ["docs/**"],
    check = "mdbook build",
  },
}
