let gens = import gens in
{
  rustfmt =
    gens.defaults (import "../rustfmt.toml")
    & { outputs = { "rustfmt.toml" = rustfmt } },

  hk.hooks =
    gens.defaults {
      pre-commit.steps.rust-fmt = {
        glob = ["**/*.rs", "**/Cargo.toml", "Cargo.lock"],
        check = "cargo fmt --all --check",
        fix = "cargo fmt --all",
      },
    },
}
& (import "../toolchain/main.ncl")
& (import "../../git/hk/main.ncl")
