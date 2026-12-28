# The agents package

Use it in a project that coding agents work on. It sets up their harnesses, and lints the text they read: the README, `docs/`, skills, guides, `CLAUDE.md`. Setup, updates, hooks and CI follow [common](../../gens/common/README.md).

```bash
gens init loqui.agents
henia sync
```

It does three things, each set in `gens.ncl`:

| Value | Default | Does |
|---|---|---|
| `henia.harnesses` | `["claude", "codex"]` | sets up each harness; with `[]` the package only lints |
| `satz.reading-paths` | `docs`: `README.md` and `docs/**/*.md` | lints the pages named |
| `lychee.pages` | none | checks their web links once a week |

## Set up the harnesses

`henia.toml` depends on the loqui skill and holds the hooks that run `fas eval` on every event fas serves. gens writes it value by value and keeps the project's other settings. Commit `henia.lock`, which `henia sync` writes: it pins the skill's commit.

- `henia sync` installs the skill into `.claude/` and `.codex/`, and the hooks into `.claude/settings.json` and `.codex/config.toml`. hk runs it after each checkout and merge, offline once the lock is fetched.
- Add a hook at `henia.harness.claude.config.hooks`, by the harness's name for the event.

fas evaluates the rules in `.fas/rules/loqui/loqui.cue` beside the user's own; the gate's `fas-vet` step checks them.

| Rule | Does |
|---|---|
| `loqui-gens-managed` | denies an edit to a path gens writes whole: `hk.pkl`, `gens.lock` and `.gens/` |
| `loqui-guide-<language>` | points an agent editing the language's files to its loqui guide, once the project merges the language's package |

- Add a path with `fas.managed = loqui.agents.fas.managed @ ["ty.toml"]`.
- Change a guide at `fas.guides.<language>`.
- A project's other fas rules go into another directory of `.fas/rules/`.

## Name the reading paths

A reading path is what one agent reads together, as a skill with its references. The path `docs` holds the project's README and `docs/`; name the others in `gens.ncl`. A page in no path is not linted.

```nickel
& loqui.agents
& {
  satz = {
    reading-paths = {
      deploy = ["skills/deploy/**/*.md"],
      review = ["skills/review/**/*.md", "docs/review.md"],
      project = ["CLAUDE.md"],
    },
    exclude = ["skills/review/**", "skills/deploy/sources.md"],
  },
}
```

Replace the default pages at `reading-paths.docs`; `docs = []` drops the path.

Put into `exclude` the pages not rewritten yet, and those for lookup only. satz leaves them alone; henia still checks them. Take a page off the list in the change that rewrites it.

| Step | Lints | Reports |
|---|---|---|
| `satz-<path>` | the pages of one path, without `exclude` | the form of a page: the [rules](satz/agents.md), bold and caps, text said twice |
| `henia` | the pages of every path | links and anchors that lead nowhere, broken `henia show` addresses, skill metadata, slots |
| `satz-rules` | `.satz/lint/` | an example its rule judges wrongly |

A step fails on any finding. One staged page has its whole path linted, since links and repeats cross pages. Text that two paths share does not count as repeated. For `unused-component`, which needs every page of the project, run `henia lint` by itself.

## Set a limit

In a path the project names, a page holds at most 600 words of prose, code left out, and a paragraph 100: an agent loads the page whole. A page of `docs` may have any length. Give a longer page its own limit by a part of its path; the largest that matches holds:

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
  lychee = {
    pages = ["**/*.md"],
    exclude = ["tests/**"],
    config.exclude = ["^https://www\\.sciencedirect\\.com/"],
  },
}
```

- Run it by hand with `mise run links`. Keep it out of the gate: a site that is down says nothing about a commit.
- Put a site that refuses the check into `lychee.config.exclude`, as a regex on its links; `config` is `lychee.toml`.
- Set another time at `lychee.workflow.on.schedule = [{ cron = "17 5 * * 3" }]`.

## Change the rules

- Turn a rule off for one page in its frontmatter: `satz.lint.disable: [about-the-page]`.
- Turn one off for the project: `satz.lint.disable = ["about-the-page"]`, or for henia `henia.lint.disable = loqui.agents.henia.lint.disable @ ["unprovided-slot"]`.
- Write rules of the project's own into `.satz/lint/` beside `agents.md`, which gens writes whole.
- A word list set in `satz.toml`, as `satz.lint.config.recap-section.recap-titles`, replaces the rule's. Keep the words its examples use, or `satz-rules` fails.
