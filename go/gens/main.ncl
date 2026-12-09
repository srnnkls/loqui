let gens = import gens in
# Lists of tables have no identity gens could edit by; a seeded file is written once as it stands.
let frozen = fun file => file |> std.record.map (fun _ value => if std.is_array value then gens.freeze value else value) in
let Release = {
  version
    | doc "The version of the latest `v*` tag, or 0.1.0 before the first, which seeds .release-please-manifest.json"
    | String,
}
in
{
  go =
    gens.defaults {
      tools = (import "mise.toml").tools,
      release-please = import "release-please-config.json",
      goreleaser = import "goreleaser.yaml",
      workflows = {
        release = import "release-please.yml" as 'Text,
        release-outputs = import "release-outputs.yml" as 'Text,
        goreleaser = import "release-goreleaser.yml" as 'Template,
        gh-extension = import "release-gh-extension.yml" as 'Text,
      },
    }
    & {
      tasks | default = (import "mise.toml").tasks,
      module | doc "The Go module path, as go.mod declares it" | String | default = gens.facts.go.module,
      release
        | doc "What a release builds beside its tag, and the version it counts from; 'Off writes no release workflow"
        | [| 'Off, 'Library Release, 'Cli Release, 'GhExtension Release |]
        | gens.Init
        | default
        = 'Library { version = "0.1.0" },

      released
        | doc "The release's files by path, none under 'Off"
        | default
        =
          let files = fun version binaries =>
            {
              "release-please-config.json" | gens.Seed = frozen go.release-please,
              ".release-please-manifest.json" | gens.Seed = { "." = version },
              ".github/workflows/release-please.yml" = go.workflows.release ++ binaries,
            }
          in
          go.release
          |> match {
            'Off => {},
            'Library { version } => files version "",
            'Cli { version } =>
              files version (go.workflows.release-outputs ++ go.workflows.goreleaser { goreleaser = go.tools.goreleaser })
              & { ".goreleaser.yaml" | gens.Seed = frozen go.goreleaser },
            'GhExtension { version } => files version (go.workflows.release-outputs ++ go.workflows.gh-extension),
          },

      outputs =
        {
          ".golangci.yml" = (import "golangci.yml" as 'Template) { module = go.module },
          "mise.toml" = { tools = go.tools, tasks = go.tasks },
        }
        & go.released,
    },

  hk.layers.go =
    let go_glob = ["**/*.go", "**/go.mod", "**/go.sum", ".golangci.yml"] in
    gens.defaults {
      fast = {
        go-fmt = { glob = go_glob, check = "golangci-lint fmt --diff", fix = "golangci-lint fmt" },
        go-mod-tidy = { glob = go_glob, check = "go mod tidy -diff", fix = "go mod tidy" },
        go-lint = { glob = go_glob, check = "golangci-lint run" },
        go-release = { glob = [".goreleaser.yaml"], check = "goreleaser check" },
      },
      heavy = {
        go-build = { glob = go_glob, check = "go build ./..." },
        go-test = { glob = go_glob, check = "mise run test:go" },
      },
      fixers.go-fix = { glob = go_glob, fix = "go fix ./..." },
    },
}
