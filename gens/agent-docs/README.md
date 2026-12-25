# The agent-docs package

Use it for text only agents read: skills, guides, `CLAUDE.md`, package READMEs. Setup, updates, hooks and CI follow [common](../../gens/common/README.md).

```bash
gens init loqui.agent-docs
```

## Name the reading paths

A reading path is what one agent reads together, as a skill with its references. Name each in `gens.ncl`; a page in no path is not linted, so the package starts green in a project with old pages.

```nickel
& loqui.agent-docs
& {
  agent-docs = {
    reading-paths = {
      deploy = ["skills/deploy/**/*.md"],
      review = ["skills/review/**/*.md", "docs/review.md"],
      project = ["CLAUDE.md"],
    },
    exclude = ["skills/review/**", "skills/deploy/sources.md"],
  },
}
```

Put into `exclude` the pages not rewritten yet, and those for lookup only. satz leaves them alone; henia still checks them. Take a page off the list in the change that rewrites it.

| Step | Lints | Reports |
|---|---|---|
| `satz-<path>` | the pages of one path, without `exclude` | the form of a page: the [rules](agent-docs.md), bold and caps, text said twice |
| `henia` | the pages of every path | links and anchors that lead nowhere, broken `henia show` addresses, skill metadata, slots |
| `satz-rules` | `.satz/lint/` | an example its rule judges wrongly |

A step fails on any finding. One staged page has its whole path linted, since links and repeats cross pages. Text that two paths share does not count as repeated. For `unused-component`, which needs every page of the project, run `henia lint` by itself.

## Set a limit

A page holds at most 600 words of prose, code left out, and a paragraph 100. Give a longer page its own limit by a part of its path; the largest that matches holds:

```nickel
& {
  satz.lint.config.over-budget = {
    max-page."skills/deploy/SKILL.md" = 900,
    max-paragraph = 80,
  },
}
```

## Check web links

Name the pages whose web links [lychee](https://github.com/lycheeverse/lychee) checks each Monday; without any there is no workflow.

```nickel
& {
  agent-docs.web-links = { pages = ["**/*.md"], exclude = ["tests/**"] },
  lychee.exclude = ["^https://www\\.sciencedirect\\.com/"],
}
```

- Run it by hand with `mise run links`. Keep it out of the gate: a site that is down says nothing about a commit.
- Put a site that refuses the check into `lychee.exclude`, as a regex on its links.
- Set another time at `agent-docs.web-links.workflow.on.schedule = [{ cron = "17 5 * * 3" }]`.

## Change the rules

- Turn a rule off for one page in its frontmatter: `satz.lint.disable: [idle-lead]`.
- Turn one off for the project: `satz.lint.disable = ["idle-lead"]`, or for henia `henia.lint.disable = loqui.agent-docs.henia.lint.disable @ ["unprovided-slot"]`.
- Write rules of the project's own into `.satz/lint/` beside `agent-docs.md`, which gens writes whole.
- A word list set in `satz.toml`, as `satz.lint.config.recap-section.recap-titles`, replaces the rule's. Keep the words its examples use, or `satz-rules` fails.
