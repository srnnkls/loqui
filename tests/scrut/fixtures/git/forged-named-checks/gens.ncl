let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& loqui.git
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  github-actions.workflow.jobs.gate.strategy.matrix = {
    os = ["ubuntu-latest"],
    emacs = ["30.2", "31.1"],
    exclude = [{ os = "ubuntu-latest", emacs = "30.2" }],
  },
  github-actions.checks = ["gate (31.1, ubuntu-latest)"],
}
