let gens = import gens in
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
      package.rust-version | gens.Seed | default = "1.100",
      package.license | default = license.spdx,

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
        ".config/mise/conf.d/loqui-rust.toml" = { tools = rust.tools },
        ".loqui/hk/rust.pkl" = rust.hk,
        ".loqui/rust/cliff.toml" = rust.changelog,
        ".github/workflows/release-plz.yml" = rust.workflows.release,
        ".github/workflows/ci.yml" | gens.Seed = import "ci.yml" as 'Text,
      },
    },

  license.spdx | String,
}
