let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.cli
& {
  scrut = {
    dir = "spec",
    environment.GREETING = "hello from $PWD",
    fixtures.seed = "[ -f seeded ] || echo built >>seeded",
  },
}
