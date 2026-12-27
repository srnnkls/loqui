let gens = import gens in
{
  clippy =
    gens.defaults (import "../clippy.toml")
    & { outputs = { "clippy.toml" = clippy } },

  hk.hooks =
    gens.defaults {
      pre-commit.steps.rust-clippy = {
        glob = ["**/*.rs", "**/Cargo.toml", "Cargo.lock"],
        check = "cargo clippy --workspace --all-targets -- -D warnings",
      },
    },
}
& (import "../toolchain/main.ncl")
& (import "../../git/hk/main.ncl")
