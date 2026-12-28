let loqui = import loqui in
{
  registries.loqui.git = "https://github.com/srnnkls/loqui",
}
& loqui.common
& loqui.ci
& {
  license.terms = 'Mit { holder = "Ada Vos", year = "2026" },
  hk.hooks = {
    post-checkout.steps.worktreeinclude = { check = "git worktreeinclude apply --quiet" },
    pre-push.steps.wip = { check = "scripts/no-wip" },
    pre-commit.stash = "git",
  },
  github-actions.workflow.jobs.gate.strategy.matrix.os = ["ubuntu-latest"],
}
