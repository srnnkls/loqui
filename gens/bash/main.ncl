let gens = import gens in
{
  shellcheck =
    gens.defaults { config = import "shellcheckrc" as 'Text }
    & { outputs = { ".shellcheckrc" = shellcheck.config } },

  mise = gens.defaults { tools = (import "mise.toml").tools },

  fas.guides.bash =
    gens.defaults { title = "Bash", path = "guides/bash/README.md", files = "\\.(sh|bash)$" },

  hk.hooks =
    let shell_glob = ["**/*.sh", "**/*.bash"] in
    let shfmt = "shfmt --indent 2 --case-indent --binary-next-line --simplify" in
    gens.defaults {
      pre-commit.steps = {
        bash-shellcheck = { glob = shell_glob, check = "shellcheck {{ files }}" },
        bash-fmt = {
          glob = shell_glob,
          check = "%{shfmt} --diff {{ files }}",
          fix = "%{shfmt} --write {{ files }}",
        },
      },
    },
}
& (import "../git/hk/main.ncl")
