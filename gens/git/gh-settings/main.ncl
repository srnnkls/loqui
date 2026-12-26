{
  gh-settings = import "part.ncl",

  gh-settings.inputs.checks | default = github-actions.checks,

  github-actions.checks
    | doc "The CI checks a merge waits for, as GitHub names them; loqui.ci fills it"
    | Array String,
}
