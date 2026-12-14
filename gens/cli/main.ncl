let gens = import gens in
{
  scrut =
    gens.defaults { shell = import "shell.sh" as 'Text }
    & { outputs = { ".loqui/scrut/shell" = scrut.shell } },
}
