let gens = import gens in
let seeded = fun record =>
  record
  |> std.record.to_array
  |> std.array.fold_left
    (fun marked { field, value } => marked & { "%{field}" | gens.Seed = value })
    {}
in
let dist_workspace = import "dist/dist-workspace.toml" in
# Every package tags `v{{ version }}`, so a workspace shipping a binary releases only its binaries;
# a library member releasing beside them would take the tag first.
let libraries =
  let layout = gens.facts.cargo in
  if layout.binaries == [] then
    []
  else
    layout.members
    |> std.array.filter (fun manifest => !(std.array.elem manifest layout.binaries))
    |> std.array.map (fun manifest =>
      {
        name = (std.deserialize 'Toml gens.glob."**/Cargo.toml"."%{manifest}").package.name,
        release = false,
      }
    )
in
let pins = import "mise.toml" in
{
  cargo =
    gens.defaults {
      lints = import "lints.toml",
      package.edition = "2024",
      workspace.resolver = "3",
      profile.dist = { inherits = "release", lto = "thin" },
    }
    & {
      package.rust-version | default =
        mise.tools.rust.version
        |> std.string.split "."
        |> std.array.slice 0 2
        |> std.string.join ".",
      package.repository
        | doc "The repository's https URL, which cargo-dist and crates.io link to"
        | String
        | optional
        | gens.Init
        | default
        = gens.host.git.repository,
      package.license | default = license.spdx,
      outputs = {
        "Cargo.toml" =
          {
            lints = cargo.lints,
            package = cargo.package,
            workspace = cargo.workspace,
            profile = cargo.profile,
          }
          # A license granting none keeps the crates off every registry, unless the project
          # names one.
          & (if license.private then { package.publish | default = false } else {}),
        "rust-toolchain.toml" = {
          toolchain = {
            channel = mise.tools.rust.version,
            components = mise.tools.rust.components,
          },
        },
      },
    },

  rustfmt =
    gens.defaults (import "rustfmt.toml")
    & { outputs | not_exported = { "rustfmt.toml" = rustfmt } },

  clippy =
    gens.defaults (import "clippy.toml")
    & { outputs | not_exported = { "clippy.toml" = clippy } },

  cargo-deny =
    gens.defaults (import "deny.toml")
    & { outputs | not_exported = { "deny.toml" = cargo-deny } },

  release-plz =
    gens.defaults {
      changelog = import "cliff.toml" as 'Text,
      workflow = import "release-plz.yml" as 'Text,
    }
    & {
      outputs = {
        "release-plz.toml"
          | gens.Seed
          =
            (import "release-plz.toml")
            & (if libraries == [] then {} else { package = gens.freeze libraries }),
        "cliff.toml" = release-plz.changelog,
        ".github/workflows/release-plz.yml" = release-plz.workflow,
      },
    },

  cargo-dist =
    (
      if gens.facts.cargo.binaries != [] then
        {
          workspace | default = seeded dist_workspace.workspace,
          dist
            | default
            =
              seeded dist_workspace.dist
              & { cargo-dist-version = mise.tools.cargo-dist }
              # cargo-dist builds a package Cargo keeps unpublished only when told to.
              & (
                let publish = std.record.get_or "publish" true cargo.outputs."Cargo.toml".package in
                if publish == false then { dist = true } else {}
              ),
        }
      else
        {}
    )
    & { outputs | not_exported = { "dist-workspace.toml" = cargo-dist } },

  mise =
    gens.defaults { tools = pins.tools }
    & { tasks."test:cargo" | default = pins.tasks."test:cargo" },

  license.spdx | String,
  license.private | Bool,

  hk.layers.rust =
    let rust_glob = ["**/*.rs", "**/Cargo.toml", "Cargo.lock"] in
    gens.defaults {
      fast = {
        rust-fmt = { glob = rust_glob, check = "cargo fmt --all --check", fix = "cargo fmt --all" },
        rust-clippy = {
          glob = rust_glob,
          check = "cargo clippy --workspace --all-targets -- -D warnings",
        },
        # A workspace without a binary has no dist-workspace.toml and no cargo-dist.
        rust-dist = {
          glob = [
            "dist-workspace.toml",
            "**/Cargo.toml",
            ".github/workflows/release.yml",
            "mise.toml",
          ],
          depends = "gens",
          check = "test ! -f dist-workspace.toml || dist generate --check",
          fix = "test ! -f dist-workspace.toml || dist generate",
        },
      },
      heavy.rust-deny = {
        glob = ["**/Cargo.toml", "Cargo.lock", "deny.toml"],
        check = "cargo deny --all-features check",
      },
    }
    & (
      if mise.tasks."test:cargo" == {} then
        {}
      else
        gens.defaults { heavy.rust-test = { glob = rust_glob, check = "mise run test:cargo" } }
    ),

  # Incremental artifacts only pile up where a build runs once and target/ is kept.
  github-actions.workflow.jobs.gate.env.CARGO_INCREMENTAL | default = "0",

  github-actions.setup.rust-cache
    | default
    = {
      uses = "Swatinem/rust-cache@d1527c8f67ef9af357290475d4af4b0fab8f12e0",
      "if" = "runner.environment == 'github-hosted'",
    },
}
