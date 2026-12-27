let gens = import gens in
let pins = import "mise.toml" in
# Lists of tables have no identity gens could edit by; a seeded file is written once as it stands.
let frozen = fun file =>
  file |> std.record.map (fun _ value => if std.is_array value then gens.freeze value else value)
in
let Release = {
  version
    | doc "The version of the latest `v*` tag, or 0.1.0 before the first, which seeds .release-please-manifest.json"
    | String,
}
in
let go_mod = std.record.get_or "go.mod" "" gens.files in
# The Go version go.mod asks for: its `toolchain` directive, else its `go` directive, as mise
# pins it.
let go_version =
  let toolchain = std.string.find "(?m)^toolchain\\s+go(\\d+\\.\\d+(?:\\.\\d+)?)\\s*$" go_mod in
  let directive = std.string.find "(?m)^go\\s+(\\d+\\.\\d+(?:\\.\\d+)?)\\s*$" go_mod in
  let found = if std.array.length toolchain.groups > 0 then toolchain else directive in
  if std.array.length found.groups == 0 then
    std.fail_with "mise.tools.go: the project has no go.mod with a go or toolchain directive; set mise.tools.go in gens.ncl"
  else
    let version = std.array.first found.groups in
    if std.array.length (std.string.split "." version) == 2 then "%{version}.0" else version
in
let Package = {
  core
    | doc "Whether the package is pure: held to `golangci-lint.core`, its tests aside"
    | Bool
    | default
    = false,
}
in
# The directories of the packages marked as cores, once each holds Go files and builds no binary.
let cores_of = fun packages =>
  let cores = std.record.fields packages |> std.array.filter (fun dir => packages."%{dir}".core) in
  let directory_of = fun path =>
    let names = std.string.split "/" path in
    if std.array.length names == 1 then "." else names |> std.array.drop_last |> std.string.join "/"
  in
  let sources_of = fun dir =>
    gens.glob."**/*.go"
    |> std.record.to_array
    |> std.array.filter (fun { field, .. } => directory_of field == dir && !(std.string.is_match "_test\\.go$" field))
  in
  let strangers = cores |> std.array.filter (fun dir => sources_of dir == []) in
  let built =
    cores
    |> std.array.filter (fun dir =>
      sources_of dir |> std.array.any (fun { value, .. } => std.string.is_match "(?m)^package\\s+main\\b" value)
    )
  in
  if strangers != [] then
    std.fail_with "golangci-lint.packages: no Go package in %{std.string.join ", " strangers}; name one by its directory from go.mod, as internal/parcel"
  else if built != [] then
    std.fail_with "golangci-lint.packages: the core %{std.array.first built} builds a binary"
  else
    cores
in
# `held` with every value of `added`: a list grows by what it lacks, any other value is replaced.
let rec append = fun held added =>
  if std.is_record held && std.is_record added then
    added
    |> std.record.to_array
    |> std.array.fold_left
      (fun all { field, value } =>
        std.record.update field (if std.record.has_field field all then append all."%{field}" value else value) all
      )
      held
  else if std.is_array held then
    held @ (added |> std.array.filter (fun value => !(std.array.elem value held)))
  else
    added
in
# The project's settings with those of `core`, which hold in the cores' files only.
let with_cores = fun module core cores config =>
  let within = fun dir => if dir == "." then "" else "%{dir}/" in
  let runs = fun linter =>
    std.record.get_or "default" "standard" config.linters == "all"
    || std.array.elem linter (std.record.get_or "enable" [] config.linters)
  in
  let added = core.linters.enable |> std.array.filter (fun linter => !(runs linter)) in
  let bound =
    (if added == [] then [] else [{ linters = added }])
    # The project's own patterns hold everywhere; a core's name themselves in their message.
    @ (if runs "forbidigo" then [{ linters = ["forbidigo"], text = "in a core: " }] else [])
  in
  let directories = cores |> std.array.map (fun dir => "\\Q%{within dir}\\E") |> std.string.join "|" in
  append
    config
    (
      append
        core
        {
          linters = {
            settings.depguard.rules.core = {
              files = (cores |> std.array.map (fun dir => "${base-path}/%{within dir}*.go")) @ ["!$test"],
              allow = cores |> std.array.map (fun dir => if dir == "." then "%{module}$" else "%{module}/%{dir}$"),
            },
            exclusions.rules =
              (bound |> std.array.map (fun rule => rule & { path-except = "^(%{directories})[^/]+\\.go$" }))
              @ (bound |> std.array.map (fun rule => rule & { path = "_test\\.go$" })),
          },
        }
    )
in
{
  mise =
    gens.defaults { tools = pins.tools }
    & {
      tasks."test:go" | default = pins.tasks."test:go",
      tools.go
        | doc "The Go version mise installs, from go.mod's toolchain or go directive"
        | String
        | default
        = go_version,
    },

  golangci-lint = {
    module
      | doc "The Go module path, as go.mod declares it"
      | String
      | default
      =
        if std.string.is_match "(?m)^module\\s" go_mod then
          gens.facts.go.module
        else
          std.fail_with "golangci-lint.module: the project has no go.mod declaring a module; set golangci-lint.module in gens.ncl",
    config =
      gens.defaults (import "golangci.yml")
      & {
        formatters.settings.goimports.local-prefixes | default = [golangci-lint.module],
        linters.settings.wrapcheck.ignore-package-globs | default = ["%{golangci-lint.module}/*"],
      },
    packages
      | doc "The module's packages by their directory from go.mod, `.` for the one beside it, with `core = true` for a pure one"
      | { _ | Package }
      | default
      = {},
    core = gens.defaults (import "core/golangci.yml"),
    outputs =
      let cores = cores_of golangci-lint.packages in
      {
        ".golangci.yml" =
          std.serialize
            'Yaml
            (
              if cores == [] then
                golangci-lint.config
              else
                with_cores golangci-lint.module golangci-lint.core cores golangci-lint.config
            ),
      },
  },

  goreleaser =
    gens.defaults {
      config = import "goreleaser.yaml",
      workflow = import "release-goreleaser.yml" as 'Template,
    },

  release-please =
    gens.defaults {
      config = import "release-please-config.json",
      workflows = {
        release = import "release-please.yml" as 'Text,
        release-outputs = import "release-outputs.yml" as 'Text,
        gh-extension = import "release-gh-extension.yml" as 'Text,
      },
    }
    & {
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
          let workflows = release-please.workflows in
          let files = fun version binaries =>
            {
              "release-please-config.json" | gens.Seed = frozen release-please.config,
              ".release-please-manifest.json" | gens.Seed = { "." = version },
              ".github/workflows/release-please.yml" = workflows.release ++ binaries,
            }
          in
          release-please.release
          |> match {
            'Off => {},
            'Library { version } => files version "",
            'Cli { version } =>
              let workflow = goreleaser.workflow { goreleaser = mise.tools.goreleaser } in
              files version (workflows.release-outputs ++ workflow)
              & { ".goreleaser.yaml" | gens.Seed = frozen goreleaser.config },
            'GhExtension { version } =>
              files version (workflows.release-outputs ++ workflows.gh-extension),
          },

      outputs = release-please.released,
    },

  fas.guides.go =
    gens.defaults { title = "Go", path = "guides/go/README.md", files = "\\.go$" },

  hk.hooks =
    let go_glob = ["**/*.go", "**/go.mod", "**/go.sum", ".golangci.yml"] in
    gens.defaults {
      pre-commit.steps = {
        go-fmt = { glob = go_glob, check = "golangci-lint fmt --diff", fix = "golangci-lint fmt" },
        go-mod-tidy = { glob = go_glob, check = "go mod tidy -diff", fix = "go mod tidy" },
        go-lint = { glob = go_glob, check = "golangci-lint run" },
        go-release = { glob = [".goreleaser.yaml"], check = "goreleaser check" },
      },
      check.steps.go-build = { glob = go_glob, check = "go build ./..." },
      fix.steps.go-fix = { glob = go_glob, fix = "go fix ./..." },
    }
    & (
      if mise.tasks."test:go" == {} then
        {}
      else
        gens.defaults { check.steps.go-test = { glob = go_glob, check = "mise run test:go" } }
    ),
}
& (import "../git/hk/main.ncl")
