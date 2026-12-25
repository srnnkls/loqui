let loqui = import loqui in
{
  name = "loqui",
  gens = "0.4.2",
  packages = {
    agent-docs = "gens/agent-docs",
    common = "gens/common",
    ci = "gens/ci",
    cli = "gens/cli",
    ai = "gens/ai",
    bash = "gens/bash",
    elisp = "gens/elisp",
    git = "gens/git",
    go = "gens/go",
    python = "gens/python",
    rust = "gens/rust",
    zig = "gens/zig",
  },
}
& loqui.common
& {
  license.terms = 'Mit { holder = "Sören Nikolaus", year = "2025" },
  hk.layers.nickel.fast.nickel-format = {
    glob = ["**/*.ncl"],
    exclude = [".gens/**"],
    check = "nickel format --check {{ files }}",
    fix = "nickel format {{ files }}",
  },
}
& loqui.agent-docs
& {
  agent-docs =
    # Pages in an older form; the change that rewrites one takes it off this list.
    let unmoved = [
      "gens/common/README.md",
      "guides/bash/**",
      "guides/elisp/**",
      "guides/go/**",
      "guides/python/**",
      "guides/zig/**",
      "skills/loqui/SKILL.md",
    ]
    in
    # Sources are for lookup, so the form of a guide's page does not hold for them.
    let lookup = ["guides/*/references.md"] in
    let guide = fun language =>
      {
        field = language,
        value = [
          "skills/**/*.md",
          "guides/%{language}/**/*.md",
          "gens/common/README.md",
          "gens/%{language}/README.md",
        ],
      }
    in
    {
      reading-paths =
        (
          ["bash", "elisp", "go", "python", "rust", "zig"]
          |> std.array.map guide
          |> std.record.from_array
        )
        & { agent-docs = ["gens/common/README.md", "gens/agent-docs/README.md"] },
      exclude = unmoved @ lookup,
    },
  satz.lint.config.over-budget.max-page = {
    "README.md" = 1800,
    "guides/rust/README.md" = 2500,
    "guides/rust/domain.md" = 1200,
  },
  # The rules' source, which the gens step writes into .satz/lint/ first.
  hk.layers.agent-docs.fast.satz-rules = {
    glob = loqui.agent-docs.hk.layers.agent-docs.fast.satz-rules.glob @ ["gens/agent-docs/agent-docs.md"],
    depends = "gens",
  },
  # All its findings are links of SKILL.md; the change that gives them `henia show` addresses drops this line.
  henia.lint.disable = loqui.agent-docs.henia.lint.disable @ ["relative-skill-link"],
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
  hk.layers.python.fast =
    let fast = loqui.python.hk.layers.python.fast in
    {
      python-ruff.glob = fast.python-ruff.glob @ ["**/*.md"],
      python-format.glob = fast.python-format.glob @ ["**/*.md"],
    },
}
