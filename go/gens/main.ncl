let gens = import gens in
{
  go =
    gens.defaults {
      tools = (import "mise.toml").tools,
      hk = import "hk.pkl" as 'Text,
    }
    & {
      tasks | default = (import "mise.toml").tasks,
      module | doc "The Go module path, as go.mod declares it" | String | default = gens.facts.go.module,
      outputs = {
        ".loqui/hk/go.pkl" = go.hk,
        ".golangci.yml" = (import "golangci.yml" as 'Template) { module = go.module },
        "mise.toml" = { tools = go.tools, tasks = go.tasks },
      },
    },

  hk.layers.go | default = true,
}
