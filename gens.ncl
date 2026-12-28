let loqui = import loqui in
{
  name = "loqui",
  gens = "0.5.0",
  packages = {
    agents = "gens/agents",
    common = "gens/common",
    ci = "gens/ci",
    cli = "gens/cli",
    bash = "gens/bash",
    elisp = "gens/elisp",
    git = "gens/git",
    hk = "gens/git/hk",
    gh-settings = "gens/git/gh-settings",
    go = "gens/go",
    python = "gens/python",
    ruff = "gens/ruff",
    ty = "gens/ty",
    rust = "gens/rust",
    clippy = "gens/rust/clippy",
    rustfmt = "gens/rust/rustfmt",
    zig = "gens/zig",
  },
}
& loqui.common
& {
  license.terms = 'Mit { holder = "Sören Nikolaus", year = "2025" },
  hk.hooks.pre-commit.steps.nickel-format = {
    glob = ["**/*.ncl"],
    exclude = [".gens/**"],
    check = "nickel format --check {{ files }}",
    fix = "nickel format {{ files }}",
  },
}
& loqui.agents
& {
  # Its skill and rules are for other projects; here the package only lints.
  henia.harnesses = [],
  agents = {
    reading-paths = {
      # Without gens/agents/README.md: henia takes a page in a directory `agents` for an agent.
      packages = ["gens/common/README.md", "gens/git/README.md"],
      bash = ["skills/**/*.md", "guides/bash/**/*.md", "gens/bash/README.md"],
      elisp = ["skills/**/*.md", "guides/elisp/**/*.md", "gens/elisp/README.md"],
      go = ["skills/**/*.md", "guides/go/**/*.md", "gens/go/README.md"],
      python = ["skills/**/*.md", "guides/python/**/*.md", "gens/python/README.md"],
      rust = ["skills/**/*.md", "guides/rust/**/*.md", "gens/rust/README.md"],
      zig = ["skills/**/*.md", "guides/zig/**/*.md", "gens/zig/README.md"],
    },
    # Sources, for lookup only.
    exclude = ["guides/*/references.md"],
  },
  lychee = {
    pages = ["**/*.md"],
    exclude = ["tests/**"],
    # gnu.org refuses most requests of a run, however slow, and each refusal stretches the wait.
    # Stack Exchange answers a program with 403.
    config.exclude = ["^https://www\\.gnu\\.org/", "^https://unix\\.stackexchange\\.com/"],
  },
  satz.lint.config.over-budget.max-page = {
    "README.md" = 1800,
    "guides/rust/README.md" = 2500,
    "guides/rust/domain.md" = 1200,
    "gens/common/README.md" = 2700,
  },
}
& loqui.ci
& {
  github-actions.workflow.jobs.gate = { strategy.matrix.os = ["ubuntu-latest"], timeout-minutes = 15 },
}
& loqui.cli
& loqui.python
& {
  mise.tasks."test:pytest" = {},
  # The guides carry Python examples.
  hk.hooks.pre-commit.steps =
    let steps = loqui.python.hk.hooks.pre-commit.steps in
    {
      python-ruff.glob = steps.python-ruff.glob @ ["**/*.md"],
      python-format.glob = steps.python-format.glob @ ["**/*.md"],
    },
}
