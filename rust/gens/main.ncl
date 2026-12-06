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
      hk = import "hk.pkl" as 'Text,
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
            dist = seeded dist_workspace.dist & { cargo-dist-version = rust.tools.cargo-dist },
          }
        else
          {},

      outputs = {
        "Cargo.toml" = {
          lints = rust.lints,
          package = rust.package,
          workspace.resolver = rust.resolver,
          profile.dist = rust.dist,
        },
        "rustfmt.toml" = rust.format,
        "clippy.toml" = rust.clippy,
        "deny.toml" = rust.deny,
        "release-plz.toml" | gens.Seed = import "release-plz.toml",
        "rust-toolchain.toml" = { toolchain = { channel = rust.tools.rust.version, components = rust.tools.rust.components } },
        "mise.toml" = { tools = rust.tools, tasks = rust.tasks },
        ".loqui/hk/rust.pkl" = rust.hk,
        ".loqui/rust/cliff.toml" = rust.changelog,
        ".github/workflows/release-plz.yml" = rust.workflows.release,
        "dist-workspace.toml" = rust.dist-workspace,
      },
    },

  license.spdx | String,

  hk.layers.rust | default = true,

  ci.setup.rust-cache | default = { uses = "Swatinem/rust-cache@d1527c8f67ef9af357290475d4af4b0fab8f12e0" },
}
