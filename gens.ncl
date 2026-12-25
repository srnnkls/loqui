let loqui = import loqui in
{
  name = "loqui",
  gens = "0.4.2",
  packages = {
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
& {
  hk.layers.agent-docs.fast =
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
    let reading_path = fun language =>
      {
        field = "satz-%{language}",
        value = {
          glob = [
            "skills/**/*.md",
            "guides/%{language}/**/*.md",
            "gens/common/README.md",
            "gens/%{language}/README.md",
          ],
          exclude = unmoved @ lookup,
          check = "satz lint --strict {{ files }}",
        },
      }
    in
    {
      henia = {
        glob = ["skills/**/*.md", "guides/**/*.md", "gens/*/README.md"],
        check = "henia lint --strict {{ files }}",
      },
      satz-rules = {
        glob = [".satz/lint/**/*.md", "satz.toml"],
        check = "satz lint test",
      },
    }
    & (
      ["bash", "elisp", "go", "python", "rust", "zig"]
      |> std.array.map reading_path
      |> std.record.from_array
    ),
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
