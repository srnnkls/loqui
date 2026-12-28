let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.hk
& {
  hk.hooks.pre-commit.steps.mdbook = { check = "mdbook build" },
}
