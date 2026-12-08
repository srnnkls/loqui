let gens = import gens in
{
  go =
    gens.defaults {
      tools = (import "mise.toml").tools,
    }
    & {
      tasks | default = (import "mise.toml").tasks,
      module | doc "The Go module path, as go.mod declares it" | String | default = gens.facts.go.module,
      outputs = {
        ".golangci.yml" = (import "golangci.yml" as 'Template) { module = go.module },
        "mise.toml" = { tools = go.tools, tasks = go.tasks },
      },
    },

  hk.layers.go =
    let go_glob = ["**/*.go", "**/go.mod", "**/go.sum", ".golangci.yml"] in
    gens.defaults {
      fast = {
        go-fmt = { glob = go_glob, check = "golangci-lint fmt --diff", fix = "golangci-lint fmt" },
        go-mod-tidy = { glob = go_glob, check = "go mod tidy -diff", fix = "go mod tidy" },
        go-lint = { glob = go_glob, check = "golangci-lint run" },
      },
      heavy = {
        go-build = { glob = go_glob, check = "go build ./..." },
        go-test = { glob = go_glob, check = "mise run test:go" },
      },
      fixers.go-fix = { glob = go_glob, fix = "go fix ./..." },
    },
}
