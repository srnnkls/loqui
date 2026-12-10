let gens = import gens in
{
  bash =
    gens.defaults {
      tools = (import "mise.toml").tools,
      shellcheck = import "shellcheckrc" as 'Text,
    }
    & {
      outputs = {
        ".shellcheckrc" = bash.shellcheck,
        "mise.toml" = { tools = bash.tools },
      },
    },

  hk.layers.bash =
    let shell_glob = ["**/*.sh", "**/*.bash"] in
    let shfmt = "shfmt --indent 2 --case-indent --binary-next-line --simplify" in
    gens.defaults {
      fast = {
        bash-shellcheck = { glob = shell_glob, check = "shellcheck {{ files }}" },
        bash-fmt = { glob = shell_glob, check = "%{shfmt} --diff {{ files }}", fix = "%{shfmt} --write {{ files }}" },
      },
    },
}
