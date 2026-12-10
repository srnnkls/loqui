let gens = import gens in
let seeded = fun record =>
  record
  |> std.record.to_array
  |> std.array.fold_left (fun marked { field, value } => marked & { "%{field}" | gens.Seed = value }) {}
in
let dist_workspace = import "dist/dist-workspace.toml" in
{
  rust =
    gens.defaults {
      lints = import "lints.toml",
      format = import "rustfmt.toml",
      clippy = import "clippy.toml",
      deny = import "deny.toml",
      tools = (import "mise.toml").tools,
      package.edition = "2024",
      resolver = "3",
      dist = { inherits = "release", lto = "thin" },
      changelog = import "cliff.toml" as 'Text,
      workflows.release = import "release-plz.yml" as 'Text,
    }
    & {
      tasks | default = (import "mise.toml").tasks,
      package.rust-version | default =
        rust.tools.rust.version |> std.string.split "." |> std.array.slice 0 2 |> std.string.join ".",
      package.repository
        | doc "The repository's https URL, which cargo-dist and crates.io link to"
        | String
        | gens.Init
        | default
        = gens.host.git.repository,
      package.license | default = license.spdx,
      dist-workspace | default =
        if gens.facts.cargo.binaries != [] then
          {
            workspace = seeded dist_workspace.workspace,
            dist =
              seeded dist_workspace.dist
              & { cargo-dist-version = rust.tools.cargo-dist }
              # cargo-dist builds a package Cargo keeps unpublished only when told to.
              & (if std.record.get_or "publish" true rust.outputs."Cargo.toml".package == false then { dist = true } else {}),
          }
        else
          {},

      outputs = {
        "Cargo.toml" =
          {
            lints = rust.lints,
            package = rust.package,
            workspace.resolver = rust.resolver,
            profile.dist = rust.dist,
          }
          # A license granting none keeps the crates off every registry, unless the project names one.
          & (if license.private then { package.publish | default = false } else {}),
        "rustfmt.toml" = rust.format,
        "clippy.toml" = rust.clippy,
        "deny.toml" = rust.deny,
        "release-plz.toml" | gens.Seed = import "release-plz.toml",
        "rust-toolchain.toml" = { toolchain = { channel = rust.tools.rust.version, components = rust.tools.rust.components } },
        "mise.toml" = { tools = rust.tools, tasks = rust.tasks },
        ".loqui/rust/cliff.toml" = rust.changelog,
        ".github/workflows/release-plz.yml" = rust.workflows.release,
        "dist-workspace.toml" = rust.dist-workspace,
      },
    },

  license.spdx | String,
  license.private | Bool,

  hk.layers.rust =
    let rust_glob = ["**/*.rs", "**/Cargo.toml", "Cargo.lock"] in
    gens.defaults {
      fast = {
        rust-fmt = { glob = rust_glob, check = "cargo fmt --all --check", fix = "cargo fmt --all" },
        rust-clippy = { glob = rust_glob, check = "cargo clippy --workspace --all-targets -- -D warnings" },
        # A workspace without a binary has no dist-workspace.toml and no cargo-dist.
        rust-dist = {
          glob = ["dist-workspace.toml", "**/Cargo.toml", ".github/workflows/release.yml", "mise.toml"],
          depends = "gens",
          check = "test ! -f dist-workspace.toml || dist generate --check",
          fix = "test ! -f dist-workspace.toml || dist generate",
        },
      },
      heavy = {
        rust-test = { glob = rust_glob, check = "mise run test:cargo" },
        rust-deny = { glob = ["**/Cargo.toml", "Cargo.lock", "deny.toml"], check = "cargo deny --all-features check" },
      },
    },

  ci.setup.rust-cache | default = { uses = "Swatinem/rust-cache@d1527c8f67ef9af357290475d4af4b0fab8f12e0" },
}
