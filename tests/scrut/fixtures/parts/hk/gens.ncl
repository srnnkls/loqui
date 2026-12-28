let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& {
  hk = loqui.git.hk,
  hk.hooks.pre-commit.steps.mdbook = {
    check = "mdbook build",
    fix = "mdbook fix",
  },
}
