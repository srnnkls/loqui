let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  github-actions = loqui.ci.github-actions,
  github-actions.workflow.jobs.gate.strategy.matrix.os = ["ubuntu-latest"],
  github-actions.setup.pdf = { run = "echo pdf" },
}
